import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'style_rules.dart';

const widget = 'lib/features/stay/view/widgets/board.dart';
const domain = 'lib/features/stay/domain/stay.dart';
const data = 'lib/features/stay/data/stay_rates.dart';
const testFile = 'test/features/stay/board_test.dart';

void rejects(String path, String source, String why) {
  expect(checkStyle(path, source), isNotEmpty, reason: 'should reject $why: $source');
}

void allows(String path, String source, String why) {
  expect(checkStyle(path, source), isEmpty, reason: 'should allow $why: $source');
}

void main() {
  group('the style rules reject', () {
    test('a null assertion', () {
      rejects(widget, 'final style = theme.bodyLarge!;', 'a `!` after a getter');
      rejects(domain, "final euros = match.group(1)!;", 'a `!` after a call');
      rejects(widget, 'final text = labels[counter]!;', 'a `!` after an index');
    });

    test('a throwing parse', () {
      rejects(domain, 'final euros = int.parse(text);', 'int.parse');
      rejects(domain, 'final price = double.parse(text);', 'double.parse');
    });

    test('hand-written equality in a feature', () {
      rejects(domain, 'bool operator ==(Object other) => other is Party;', 'operator ==');
    });

    test('a copy method not named copyWith', () {
      rejects(domain, 'Party _copy({int? adults}) => Party();', '_copy');
    });

    test('a collection for', () {
      rejects(widget, 'children: [for (final option in options) Chip(option)],', 'a list built with for');
      rejects(testFile, 'final labels = [for (final row in rows) row.first];', 'a list built with for in a test');
    });

    test('rates written in domain or view', () {
      rejects(domain, 'static const adultPerNight = Money.cents(700);', 'a rate in domain');
      rejects(widget, 'const fee = Money.cents(150);', 'a rate in a widget');
    });

    test('text style tweaks in a widget', () {
      rejects(widget, 'style: textTheme.bodyLarge?.copyWith(fontSize: 24),', 'copyWith on a style');
      rejects(widget, 'style: const TextStyle(fontWeight: FontWeight.bold),', 'a TextStyle');
    });

    test('spacing literals in a widget', () {
      rejects(widget, 'padding: const EdgeInsets.all(16),', 'EdgeInsets with a number');
      rejects(widget, 'const SizedBox(height: 24),', 'SizedBox with a number');
      rejects(widget, 'Wrap(spacing: 8, children: chips)', 'Wrap spacing with a number');
    });

    test('user-facing literals in a widget', () {
      rejects(widget, "label: const Text('Start again'),", 'a literal Text');
      rejects(widget, "decoration: InputDecoration(labelText: 'Own price'),", 'a literal label');
    });

    test('an expect without a reason', () {
      rejects(testFile, "expect(total, euros('8,00 €'));", 'expect without reason');
      rejects(testFile, 'await expectLater(future, completes);', 'expectLater without reason');
    });

    test('a test helper outside utils', () {
      rejects('test/features/stay/harness.dart', 'void pumpBoard() {}', 'a helper beside the tests');
    });
  });

  group('the style rules allow', () {
    test('negation and inequality', () {
      allows(widget, 'if (!state.priceExists && a != b) return;', '! as negation and !=');
      allows(widget, 'final open = reduction is! NoReduction;', 'the is! operator');
    });

    test('a ! inside a string or a comment', () {
      allows(widget, "final hello = 'Hello!';", 'a ! in a string');
      allows(widget, "final hello = 'Hi \${name}!';", 'a ! after an interpolation');
    });

    test('tryParse and Equatable', () {
      allows(domain, "final euros = int.tryParse(match?.group(1) ?? '');", 'tryParse');
      allows(domain, 'List<Object> get props => [cents];', 'Equatable props');
    });

    test('map instead of a collection for, and loops as statements', () {
      allows(widget, 'children: options.map(Chip.new).toList(),', 'map');
      allows(testFile, "for (final row in rows) {\n  expect(row, isNotEmpty, reason: 'row');\n}", 'a for statement');
    });

    test('rates in data and zero anywhere', () {
      allows(data, 'adultPerNight: Money.cents(700),', 'a rate in data');
      allows(domain, 'static const zero = Money.cents(0);', 'zero');
    });

    test('theme lookups and wording in a widget', () {
      allows(widget, 'padding: EdgeInsets.all(context.spacing.large),', 'spacing from the theme');
      allows(widget, 'label: Text(context.wording.startAgain),', 'wording from the .arb files');
      allows(widget, "child: Text('\$value'),", 'a number shown as text');
    });

    test('an expect with a reason', () {
      allows(testFile, "expect(total, euros('8,00 €'), reason: 'one adult');", 'expect with reason');
    });

    test('test helpers in utils', () {
      allows('test/utils/pump_app.dart', 'void pumpApp() {}', 'a shared helper');
      allows('test/features/stay/utils/stay_harness.dart', 'void pumpBoard() {}', 'a feature helper');
    });

    test('generated localizations', () {
      allows('lib/core/l10n/generated/app_localizations.dart', 'return Localizations.of(context, AppLocalizations)!;', 'generated code');
    });
  });

  test('lib/ and test/ follow the style rules', () {
    final violations = checkStyleIn([Directory('lib'), Directory('test')]);
    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}
