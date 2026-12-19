import 'package:analyzer/diagnostic/diagnostic.dart';
import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:test/test.dart';
import 'package:kaiosk_lints/rules.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

const widget = 'lib/features/stay/view/widgets/board.dart';
const domain = 'lib/features/stay/domain/stay.dart';
const data = 'lib/features/stay/data/stay_rates.dart';
const testFile = 'test/features/stay/board_test.dart';

const _stubs = r'''
class Money { const Money.cents(int cents); }
class EdgeInsets { const EdgeInsets.all(double value); }
class SizedBox { const SizedBox({double? width, double? height}); }
class TextStyle {
  const TextStyle({double? fontSize, int? fontWeight});
  TextStyle copyWith({double? fontSize}) => this;
}
class Text { const Text(String data); }
class InputDecoration { const InputDecoration({String? labelText}); }
class Wrap { const Wrap({double spacing = 0}); }
void expect(Object? actual, Object? matcher, {String? reason}) {}
Future<void> expectLater(Object? actual, Object? matcher, {String? reason}) async {}
''';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(NoNullAssertionTest);
    defineReflectiveTests(NoThrowingParseTest);
    defineReflectiveTests(NoHandWrittenEqualityTest);
    defineReflectiveTests(CopiesAreNamedCopyWithTest);
    defineReflectiveTests(NoCollectionForTest);
    defineReflectiveTests(NoRatesOutsideDataTest);
    defineReflectiveTests(NoTextStyleTweaksInScreensTest);
    defineReflectiveTests(NoSpacingLiteralsInScreensTest);
    defineReflectiveTests(NoUserFacingLiteralsInScreensTest);
    defineReflectiveTests(ExpectHasReasonTest);
    defineReflectiveTests(TestHelpersLiveInUtilsTest);
  });
}

abstract class KaioskRuleTest extends AnalysisRuleTest {
  String get ruleName;

  @override
  void setUp() {
    rule = kaioskRules().firstWhere((candidate) => candidate.name == ruleName);
    super.setUp();
    newFile(convertPath('$testPackageLibPath/stubs.dart'), _stubs);
  }

  Future<void> rejects(String path, String code) async {
    expect(await _reported(path, code), isNotEmpty, reason: '$ruleName should reject in $path: $code');
  }

  Future<void> allows(String path, String code) async {
    expect(await _reported(path, code), isEmpty, reason: '$ruleName should allow in $path: $code');
  }

  Future<List<Diagnostic>> _reported(String path, String code) async {
    final file = newFile(convertPath('$testPackageRootPath/$path'), "import 'package:test/stubs.dart';\n$code");
    final resolved = await resolveFile(file.path);
    return resolved.diagnostics.where((diagnostic) => diagnostic.diagnosticCode.lowerCaseName == ruleName).toList();
  }
}

@reflectiveTest
class NoNullAssertionTest extends KaioskRuleTest {
  @override
  String get ruleName => 'no_null_assertion';

  Future<void> test_rejects_null_assertions() async {
    await rejects(widget, 'int f(int? size) => size!;');
    await rejects(domain, "int f(Map<String, int> labels) => labels['adults']!;");
    await rejects(domain, 'void f(int? size) { if (size case final known!) {} }');
  }

  Future<void> test_allows_negation_inequality_and_strings() async {
    await allows(widget, 'bool f(bool open, int a, int b) => !open && a != b;');
    await allows(widget, 'bool f(Object reduction) => reduction is! int;');
    await allows(widget, r"String f(String name) => 'Hi ${name}!';");
  }

  Future<void> test_allows_generated_code() async {
    await allows('lib/core/l10n/generated/app_localizations.dart', 'int f(int? size) => size!;');
    await allows('lib/core/router/app_router.g.dart', 'int f(int? size) => size!;');
  }
}

@reflectiveTest
class NoThrowingParseTest extends KaioskRuleTest {
  @override
  String get ruleName => 'no_throwing_parse';

  Future<void> test_rejects_parse() async {
    await rejects(domain, 'int f(String text) => int.parse(text);');
    await rejects(domain, 'double f(String text) => double.parse(text);');
  }

  Future<void> test_allows_try_parse() async {
    await allows(domain, 'int? f(String text) => int.tryParse(text);');
  }
}

@reflectiveTest
class NoHandWrittenEqualityTest extends KaioskRuleTest {
  @override
  String get ruleName => 'no_hand_written_equality';

  static const party = '''
class Party {
  @override
  bool operator ==(Object other) => other is Party;

  @override
  int get hashCode => 0;
}
''';

  Future<void> test_rejects_operator_equals_in_a_feature() async {
    await rejects(domain, party);
  }

  Future<void> test_allows_operator_equals_outside_features() async {
    await allows('lib/core/theme/party.dart', party);
  }
}

@reflectiveTest
class CopiesAreNamedCopyWithTest extends KaioskRuleTest {
  @override
  String get ruleName => 'copies_are_named_copy_with';

  Future<void> test_rejects_private_copy() async {
    await rejects(domain, 'class Party { Party _copy() => Party(); Party next() => _copy(); }');
  }

  Future<void> test_allows_copy_with() async {
    await allows(domain, 'class Party { Party copyWith() => Party(); }');
  }
}

@reflectiveTest
class NoCollectionForTest extends KaioskRuleTest {
  @override
  String get ruleName => 'no_collection_for';

  Future<void> test_rejects_collection_for() async {
    await rejects(widget, 'List<int> f(List<int> options) => [for (final option in options) option];');
    await rejects(testFile, 'List<int> f(List<int> rows) => [for (final row in rows) row];');
  }

  Future<void> test_allows_map_and_for_statements() async {
    await allows(widget, 'List<int> f(List<int> options) => options.map((option) => option).toList();');
    await allows(testFile, "void f(List<int> rows) { for (final row in rows) { expect(row, 1, reason: 'row'); } }");
  }
}

@reflectiveTest
class NoRatesOutsideDataTest extends KaioskRuleTest {
  @override
  String get ruleName => 'no_rates_outside_data';

  Future<void> test_rejects_rates_in_domain_or_view() async {
    await rejects(domain, 'const adultPerNight = Money.cents(700);');
    await rejects(widget, 'const fee = Money.cents(150);');
  }

  Future<void> test_allows_rates_in_data_and_zero() async {
    await allows(data, 'const adultPerNight = Money.cents(700);');
    await allows(domain, 'const zero = Money.cents(0);');
  }
}

@reflectiveTest
class NoTextStyleTweaksInScreensTest extends KaioskRuleTest {
  @override
  String get ruleName => 'no_text_style_tweaks_in_screens';

  Future<void> test_rejects_style_tweaks_in_a_widget() async {
    await rejects(widget, 'TextStyle f(TextStyle style) => style.copyWith(fontSize: 24);');
    await rejects(widget, 'const style = TextStyle(fontWeight: 700);');
  }

  Future<void> test_allows_styles_in_the_theme() async {
    await allows('lib/core/theme/price_styles.dart', 'const style = TextStyle(fontSize: 24);');
  }
}

@reflectiveTest
class NoSpacingLiteralsInScreensTest extends KaioskRuleTest {
  @override
  String get ruleName => 'no_spacing_literals_in_screens';

  Future<void> test_rejects_spacing_numbers_in_a_widget() async {
    await rejects(widget, 'const padding = EdgeInsets.all(16);');
    await rejects(widget, 'const gap = SizedBox(height: 24);');
    await rejects(widget, 'const chips = Wrap(spacing: 8);');
  }

  Future<void> test_allows_spacing_from_the_theme() async {
    await allows(widget, 'EdgeInsets f(double large) => EdgeInsets.all(large);');
    await allows(widget, 'SizedBox f(double large) => SizedBox(height: large);');
  }
}

@reflectiveTest
class NoUserFacingLiteralsInScreensTest extends KaioskRuleTest {
  @override
  String get ruleName => 'no_user_facing_literals_in_screens';

  Future<void> test_rejects_literal_text_in_a_widget() async {
    await rejects(widget, "const label = Text('Start again');");
    await rejects(widget, "const decoration = InputDecoration(labelText: 'Own price');");
  }

  Future<void> test_allows_wording_and_numbers() async {
    await allows(widget, 'Text f(String startAgain) => Text(startAgain);');
    await allows(widget, r"Text f(int value) => Text('$value');");
  }
}

@reflectiveTest
class ExpectHasReasonTest extends KaioskRuleTest {
  @override
  String get ruleName => 'expect_has_reason';

  Future<void> test_rejects_expect_without_reason() async {
    await rejects(testFile, 'void f(int total) { expect(total, 8); }');
    await rejects(testFile, 'Future<void> f(Future<void> done) => expectLater(done, null);');
  }

  Future<void> test_allows_expect_with_reason() async {
    await allows(testFile, "void f(int total) { expect(total, 8, reason: 'one adult'); }");
  }
}

@reflectiveTest
class TestHelpersLiveInUtilsTest extends KaioskRuleTest {
  @override
  String get ruleName => 'test_helpers_live_in_utils';

  Future<void> test_rejects_a_helper_beside_the_tests() async {
    await rejects('test/features/stay/harness.dart', 'void pumpBoard() {}');
  }

  Future<void> test_allows_helpers_in_utils_and_tests() async {
    await allows('test/utils/pump_app.dart', 'void pumpApp() {}');
    await allows('test/features/stay/utils/stay_harness.dart', 'void pumpBoard() {}');
    await allows(testFile, 'void main() {}');
  }
}
