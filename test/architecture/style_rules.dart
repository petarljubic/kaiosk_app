import 'dart:io';

import 'layer_rules.dart';

final class StyleRule {
  const StyleRule(this.name, this.message, this.appliesTo, this.pattern, {this.readsStrings = false});

  final String name;
  final String message;
  final bool Function(String path) appliesTo;
  final RegExp pattern;
  final bool readsStrings;
}

bool _inLib(String path) => path.startsWith('lib/') && !path.contains('/generated/');

bool _inFeatures(String path) => path.startsWith('lib/features/');

bool _inScreens(String path) => RegExp(r'^lib/features/[^/]+/view/(pages|widgets)/').hasMatch(path);

bool _inDomainOrView(String path) => RegExp(r'^lib/features/[^/]+/(domain|view)/').hasMatch(path);

bool _inLibOrTest(String path) => _inLib(path) || path.startsWith('test/');

final styleRules = [
  StyleRule(
    'no null assertion',
    'do not use `!`; handle null with a pattern, `??` or a non-nullable type',
    _inLib,
    RegExp(r'[\w)\]>](?<!\bis)!(?!=)'),
  ),
  StyleRule(
    'no throwing parse',
    'use tryParse and handle null; parse throws on bad input',
    _inLib,
    RegExp(r'\b(int|double|num|BigInt|DateTime|Uri)\.parse\('),
  ),
  StyleRule(
    'no hand-written equality',
    'extend Equatable instead of writing operator == and hashCode',
    _inFeatures,
    RegExp(r'operator\s*=='),
  ),
  StyleRule(
    'copies are named copyWith',
    'name a copy method copyWith, not _copy',
    _inLib,
    RegExp(r'\b_copy\w*\s*\('),
  ),
  StyleRule(
    'no collection for',
    'build lists with .map(...).toList() instead of a collection for',
    _inLibOrTest,
    RegExp(r'[\[,]\s*for\s*\('),
  ),
  StyleRule(
    'no rates outside data',
    'rates and limits come from a repository in data/, not from literals in domain or view',
    _inDomainOrView,
    RegExp(r'Money\.cents\(\s*[1-9]'),
  ),
  StyleRule(
    'no text style tweaks in screens',
    'take text styles from the theme or a ThemeExtension in lib/core/theme/, not copyWith or TextStyle in a widget',
    _inScreens,
    RegExp(r'\.copyWith\(|\bTextStyle\(|\bfontSize\s*:|\bfontWeight\s*:'),
  ),
  StyleRule(
    'no spacing literals in screens',
    'take spacing from context.spacing (the Spacing ThemeExtension), not a number',
    _inScreens,
    RegExp(r'EdgeInsets\.\w+\([^)]*\d|SizedBox\(\s*(width|height)\s*:\s*\d|\b(spacing|runSpacing)\s*:\s*\d'),
  ),
  StyleRule(
    'no user-facing literals in screens',
    'put user-facing text in the .arb files in lib/core/l10n/ and read it through context.wording',
    _inScreens,
    RegExp(r'''(\bText\(|\b(labelText|hintText|helperText|errorText|suffixText|prefixText|tooltip)\s*:)\s*(const\s+)?['"][^'"$]*[A-Za-z]'''),
    readsStrings: true,
  ),
];

final _expectCall = RegExp(r'\bexpect(Later)?\(');

final _reasonArgument = RegExp(r'\breason\s*:');

List<Violation> checkStyle(String path, String source) {
  final code = blankStringsAndComments(source);
  final withStrings = blankStringsAndComments(source, keepStrings: true);
  final ruleViolations = styleRules
      .where((rule) => rule.appliesTo(path))
      .expand((rule) => rule.pattern
          .allMatches(rule.readsStrings ? withStrings : code)
          .map((match) => Violation('$path:${lineOf(code, match.start)}', '${rule.name}: ${rule.message}')));
  return [
    ...ruleViolations,
    if (path.startsWith('test/')) ...expectsWithoutReason(path, code),
    if (path.startsWith('test/')) ...helperOutsideUtils(path),
  ];
}

Iterable<Violation> expectsWithoutReason(String path, String code) => _expectCall
    .allMatches(code)
    .where((match) => !_argumentsAfter(code, match.end).contains(_reasonArgument))
    .map((match) => Violation('$path:${lineOf(code, match.start)}', 'every expect needs a reason: so a failure says what was expected'));

List<Violation> helperOutsideUtils(String path) {
  final isHelper = !path.endsWith('_test.dart') && !path.startsWith('test/architecture/');
  if (!isHelper || path.contains('/utils/')) return const [];
  return [Violation(path, 'test helpers live in a utils/ folder so that several tests share them')];
}

String _argumentsAfter(String code, int start) {
  var depth = 1;
  var index = start;
  while (index < code.length && depth > 0) {
    depth += switch (code[index]) { '(' => 1, ')' => -1, _ => 0 };
    index++;
  }
  return code.substring(start, index);
}

int lineOf(String text, int offset) => '\n'.allMatches(text.substring(0, offset)).length + 1;

final _stringStart = RegExp(r"""r?('''|"""
    r'"""'
    r"""|'|")""");

String blankStringsAndComments(String source, {bool keepStrings = false}) =>
    _Blanker(source, keepStrings: keepStrings).run();

final class _Blanker {
  _Blanker(this.source, {required this.keepStrings});

  final String source;
  final bool keepStrings;
  final _out = StringBuffer();
  final _openQuotes = <String>[];
  final _braceDepths = <int>[];
  var _index = 0;
  var _braces = 0;

  String run() {
    while (_index < source.length) {
      _step();
    }
    return _out.toString();
  }

  void _step() {
    if (source.startsWith('//', _index)) return _blankUntil(_endOf('\n', from: _index));
    if (source.startsWith('/*', _index)) return _blankUntil(_endOf('*/', from: _index + 2, inclusive: true));
    final opening = _stringStart.matchAsPrefix(source, _index);
    if (opening != null) return _string(opening.group(0) ?? '', opening.group(1) ?? '');
    final char = source[_index];
    if (char == '{') _braces++;
    if (char == '}') {
      if (_braceDepths.isNotEmpty && _braceDepths.last == _braces) {
        _braceDepths.removeLast();
        _keep(1);
        return _stringBody(_openQuotes.removeLast(), raw: false);
      }
      _braces--;
    }
    _keep(1);
  }

  void _string(String opening, String quote) {
    _keep(opening.length);
    _stringBody(quote, raw: opening.startsWith('r'));
  }

  void _stringBody(String quote, {required bool raw}) {
    while (_index < source.length) {
      if (source.startsWith(quote, _index)) return _keep(quote.length);
      if (!raw && source.startsWith(r'${', _index)) {
        _keep(2);
        _braces++;
        _braceDepths.add(_braces);
        _openQuotes.add(quote);
        return;
      }
      final width = !raw && source[_index] == r'\' ? 2 : 1;
      keepStrings ? _keep(width) : _blankUntil(_index + width);
    }
  }

  int _endOf(String marker, {required int from, bool inclusive = false}) {
    final found = source.indexOf(marker, from);
    if (found == -1) return source.length;
    return inclusive ? found + marker.length : found;
  }

  void _keep(int width) {
    final end = (_index + width).clamp(0, source.length);
    _out.write(source.substring(_index, end));
    _index = end;
  }

  void _blankUntil(int end) {
    final stop = end.clamp(0, source.length);
    _out.write(source.substring(_index, stop).replaceAll(RegExp(r'[^\n]'), ' '));
    _index = stop;
  }
}

List<Violation> checkStyleIn(List<Directory> roots) => roots
    .expand((root) => root.listSync(recursive: true).whereType<File>())
    .where((file) => file.path.endsWith('.dart'))
    .expand((file) => checkStyle(file.path.replaceAll('\\', '/'), file.readAsStringSync()))
    .toList();
