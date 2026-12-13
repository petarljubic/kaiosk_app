import 'package:flutter_test/flutter_test.dart';
import 'package:kaiosk/core/l10n/generated/app_localizations.dart';
import 'package:kaiosk/core/l10n/guest_locales.dart';
import 'package:kaiosk/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

const tabletSize = Size(1400, 1600);

Future<void> pumpApp(WidgetTester tester, Widget home, {Size size = tabletSize}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    locale: ownerLocale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ));
  await tester.pumpAndSettle();
}

Finder byKey(String key) => find.byKey(ValueKey(key));

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.ensureVisible(byKey(key));
  await tester.tap(byKey(key));
  await tester.pumpAndSettle();
}

bool isSelected(WidgetTester tester, String key) => tester.widget<ChoiceChip>(byKey(key)).selected;

bool isEnabled(WidgetTester tester, String key) {
  final widget = tester.widget(byKey(key));
  return switch (widget) {
    TextField(:final enabled) => enabled ?? true,
    ButtonStyleButton() => widget.enabled,
    _ => throw StateError('$key is ${widget.runtimeType}'),
  };
}

String textOf(WidgetTester tester, String key) => tester.widget<Text>(byKey(key)).data ?? '';

void expectInOrder(List<String> actual, List<String> expected, {required String what}) {
  expect(actual.length, expected.length, reason: 'number of $what in $actual');
  for (final (index, line) in expected.indexed) {
    expect(actual.elementAtOrNull(index), line, reason: '$what ${index + 1}');
  }
}
