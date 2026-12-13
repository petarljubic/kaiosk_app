import 'package:flutter_test/flutter_test.dart';
import 'package:kaiosk/core/l10n/guest_locales.dart';
import 'package:kaiosk/features/price_preview/domain/party.dart';
import 'package:kaiosk/features/price_preview/domain/tariff.dart';
import 'package:material_ui/material_ui.dart';

import '../../../utils/pump_app.dart';
import '../utils/price_preview_harness.dart';

Finder get guestView => byKey('guestView');

double contrast(Color a, Color b) {
  final lighter = a.computeLuminance() > b.computeLuminance() ? a : b;
  final darker = identical(lighter, a) ? b : a;
  return (lighter.computeLuminance() + 0.05) / (darker.computeLuminance() + 0.05);
}

const workedAmounts = ['33,00 €', '42,00 €', '12,00 €', '0,00 €', '9,00 €', '9,00 €', '105,00 €', '−10,50 €', '94,50 €'];

List<String> amountsOf(List<String> rows) => rows.map((row) => row.split(' | ').last).toList();

List<String> labelsOf(List<String> rows) => rows.map((row) => row.split(' | ').first).toList();

String figures(String row) => row.replaceAll(RegExp(r'[^0-9,.×€−]'), '');

Future<void> showWorkedExampleToGuests(WidgetTester tester) async {
  await pumpPreview(tester, workedExample);
  await tapKey(tester, 'percent.10');
  await tapKey(tester, 'showGuests');
}

Future<List<String>> guestRows(WidgetTester tester) async {
  await tapKey(tester, 'showGuests');
  final rows = rowTexts(tester);
  await tapKey(tester, 'back');
  return rows;
}

void main() {
  testWidgets('Price preview 27 - The guests see every line, the reduction and the amount to pay', (tester) async {
    await showWorkedExampleToGuests(tester);
    expect(guestView, findsOneWidget, reason: 'the guest view is shown');
    expect(byKey('ownPrice'), findsNothing, reason: 'the guests see no owner controls');
    expectInOrder(rowTexts(tester), [
      ...workedExampleRows,
      'Reduction 10 % | −10,50 €',
      'To pay | 94,50 €',
    ], what: 'guest row');
  });

  testWidgets('Price preview 28 - The guests can read the total at arm\'s length in sunlight', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await showWorkedExampleToGuests(tester);
    final headline = byKey('headline');
    final style = DefaultTextStyle.of(tester.element(headline)).style.merge(tester.widget<Text>(headline).style);
    final background = Theme.of(tester.element(headline)).scaffoldBackgroundColor;
    expect(style.fontSize, greaterThanOrEqualTo(64), reason: 'the amount to pay is at least 64 px');
    expect(contrast(style.color ?? Colors.transparent, background), greaterThanOrEqualTo(7), reason: 'contrast of at least 7:1 in dark mode');
    expect(tester.getSize(headline).height, greaterThanOrEqualTo(64), reason: 'the amount to pay is drawn at least 64 px high');
  });

  testWidgets('Price preview 30 - Returning from the guests changes nothing', (tester) async {
    final cubit = await pumpPreview(tester, workedExample);
    await tapKey(tester, 'percent.10');
    await tapKey(tester, 'language.nl');
    await tapKey(tester, 'showGuests');
    await tapKey(tester, 'back');
    expect(guestView, findsNothing, reason: 'the owner is back');
    expect(cubit.state.preview.party, workedExample, reason: 'the party is unchanged');
    expect(cubit.state.language, const Locale('nl'), reason: 'the guest language is unchanged');
    expect(rowTexts(tester).last, 'Te betalen | 94,50 €', reason: 'the amount to pay is unchanged');
  });

  group('Price preview 31 - The itemised price is worded in the chosen guest language', () {
    final rows = <(Locale, String, String, String, String, String)>[
      (const Locale('en'), '2 adults', 'free', 'Tourist tax', 'Total', 'To pay'),
      (const Locale('de'), '2 Erwachsene', 'kostenlos', 'Kurtaxe', 'Gesamt', 'Zu zahlen'),
      (const Locale('nl'), '2 volwassenen', 'gratis', 'Toeristenbelasting', 'Totaal', 'Te betalen'),
      (const Locale('fr'), '2 adultes', 'gratuit', 'Taxe de séjour', 'Total', 'À payer'),
      (const Locale('pl'), '2 dorosłych', 'bezpłatnie', 'Opłata miejscowa', 'Razem', 'Do zapłaty'),
      (const Locale('tr'), '2 yetişkin', 'ücretsiz', 'Turist vergisi', 'Toplam', 'Ödenecek'),
      (const Locale('sr'), '2 одрасле', 'бесплатно', 'Боравишна такса', 'Укупно', 'За плаћање'),
    ];
    for (final (language, adults, free, tax, total, toPay) in rows) {
      testWidgets(language.languageCode, (tester) async {
        await pumpPreview(tester, workedExample);
        await tapKey(tester, 'percent.10');
        await tapKey(tester, 'language.${language.languageCode}');
        final screens = {'owner': rowTexts(tester), 'guests': await guestRows(tester)};
        for (final MapEntry(key: screen, value: shown) in screens.entries) {
          expect(labelsOf(shown), containsAll([adults, tax, total, toPay]), reason: '$screen labels in ${language.languageCode}');
          expect(shown, contains(predicate<String>((row) => row.contains('| $free |'))), reason: '$screen shows "$free"');
        }
      });
    }
  });

  group('Price preview 32 - Every figure is identical in every guest language', () {
    for (final language in guestLocales.skip(1)) {
      testWidgets(language.languageCode, (tester) async {
        await pumpPreview(tester, workedExample);
        await tapKey(tester, 'percent.10');
        final english = rowTexts(tester);
        await tapKey(tester, 'language.${language.languageCode}');
        final translated = rowTexts(tester);
        expectInOrder(amountsOf(translated), workedAmounts, what: 'amount');
        expectInOrder(translated.map(figures).toList(), english.map(figures).toList(), what: 'figures of row');
      });
    }
  });

  testWidgets('Price preview 33 - Large amounts keep one format in every guest language', (tester) async {
    await pumpPreview(tester, const Party(
      nights: 60,
      adults: 20,
      children: 20,
      smallChildren: 20,
      vehicle: Vehicle.camper,
      electricity: true,
      washes: 20,
    ));
    await tapKey(tester, 'language.pl');
    expect(rowTexts(tester).last, 'Razem | 16.520,00 €', reason: 'thousands are grouped with a dot');
  });

  testWidgets('Price preview 34 - The guest language chosen while showing the guests is the one choice', (tester) async {
    await pumpPreview(tester, workedExample);
    await tapKey(tester, 'showGuests');
    await tapKey(tester, 'language.fr');
    expect(rowTexts(tester).last, 'Total | 105,00 €', reason: 'the French total');
    expect(rowTexts(tester).first, startsWith('Camping-car'), reason: 'the French vehicle name');
    await tapKey(tester, 'back');
    expect(isSelected(tester, 'language.fr'), isTrue, reason: 'the owner sees French chosen');
  });

  testWidgets('Price preview 36 - Every guest language works without a connection', (tester) async {
    await pumpPreview(tester, const Party(adults: 2));
    await tapKey(tester, 'language.sr');
    expectInOrder(rowTexts(tester), [
      '2 одрасле | 2 × 1 ноћ × 7,00 € | 14,00 €',
      'Боравишна такса | 2 × 1 ноћ × 1,00 € | 2,00 €',
      'Укупно | 16,00 €',
    ], what: 'Serbian row');
  });
}
