import 'package:flutter_test/flutter_test.dart';
import 'package:kaiosk/features/price_preview/domain/party.dart';
import 'package:kaiosk/features/price_preview/domain/settlement.dart';
import 'package:kaiosk/features/price_preview/domain/tariff.dart';
import 'package:material_ui/material_ui.dart';

import '../../../utils/pump_app.dart';
import '../utils/price_preview_harness.dart';

const hint = 'Add an adult to see the price.';
const refusal = 'Enter an amount like 40,00';

List<String> lastRows(WidgetTester tester, int count) {
  final rows = rowTexts(tester);
  return rows.sublist(rows.length - count);
}

void main() {
  testWidgets('Price preview 01 - Nothing is priced before the owner begins', (tester) async {
    await pumpPreview(tester);
    expect(find.text(hint), findsOneWidget, reason: 'the hint replaces the price');
    expect(find.text('Total'), findsNothing, reason: 'no total without an adult');
    final starting = {
      Counter.adults: '0',
      Counter.children: '0',
      Counter.smallChildren: '0',
      Counter.nights: '1',
      Counter.washes: '0',
    };
    for (final MapEntry(key: counter, value: shown) in starting.entries) {
      expect(shownCount(tester, counter), shown, reason: '${counter.name} starts at $shown');
    }
    expect(isSelected(tester, 'vehicle.none'), isTrue, reason: 'no vehicle is chosen');
    expect(tester.widget<SwitchListTile>(byKey('electricity')).value, isFalse, reason: 'electricity is off');
    expect(isSelected(tester, 'language.en'), isTrue, reason: 'English is the guest language');
  });

  testWidgets('Price preview 02 - Children without an adult give no price', (tester) async {
    await pumpPreview(tester, const Party(children: 2, smallChildren: 1));
    expect(find.text(hint), findsOneWidget, reason: 'children alone give no price');
    expect(isEnabled(tester, 'ownPrice'), isFalse, reason: 'no own price without a price');
    expect(isEnabled(tester, 'showGuests'), isFalse, reason: 'nothing to show the guests');
  });

  testWidgets('Price preview 03 - The first adult brings the price', (tester) async {
    await pumpPreview(tester);
    await tapKey(tester, 'adults.more');
    expect(find.text(hint), findsNothing, reason: 'the price replaces the hint');
    expect(rowTexts(tester).last, 'Total | 8,00 €', reason: 'one adult for one night with tourist tax');
  });

  testWidgets('Price preview 04 - The worked example is itemised line by line', (tester) async {
    await pumpPreview(tester, workedExample);
    expectInOrder(rowTexts(tester), workedExampleRows, what: 'itemised row');
  });

  testWidgets('Price preview 07 - Only the newly chosen vehicle applies', (tester) async {
    await pumpPreview(tester, const Party(nights: 3, adults: 2, vehicle: Vehicle.camper));
    await tapKey(tester, 'vehicle.car');
    expect(rowTexts(tester), contains('Car | 3 nights × 5,00 € | 15,00 €'), reason: 'the car is charged');
    expect(rowTexts(tester).where((row) => row.startsWith('Camper')), isEmpty, reason: 'the camper is gone');
    expect(rowTexts(tester).last, 'Total | 63,00 €', reason: 'the total holds only the car');
  });

  testWidgets('Price preview 08 - Electricity is charged for every night', (tester) async {
    await pumpPreview(tester, const Party(adults: 2, electricity: true));
    for (var night = 1; night < 4; night++) {
      await tapKey(tester, 'nights.more');
    }
    expect(rowTexts(tester), contains('Electricity | 4 nights × 3,00 € | 12,00 €'), reason: 'four nights of electricity');
  });

  testWidgets('Price preview 09 - Washing machine uses do not depend on the nights', (tester) async {
    final cubit = await pumpPreview(tester, const Party(adults: 2, washes: 2));
    cubit.changeCount(Counter.nights, 5);
    await tester.pumpAndSettle();
    expect(rowTexts(tester), contains('Washing machine | 2 uses × 4,00 € | 8,00 €'), reason: 'two uses for five nights');
  });

  testWidgets('Price preview 10 - The tourist tax is charged per adult and child aged 7 to 15, per night', (tester) async {
    await pumpPreview(tester, const Party(adults: 1));
    expect(rowTexts(tester), contains('Tourist tax | 1 × 1 night × 1,00 € | 1,00 €'), reason: 'one adult, one night');
  });

  testWidgets('Price preview 11 - Items with nothing to charge have no line, except children under 7', (tester) async {
    await pumpPreview(tester, const Party(adults: 1, smallChildren: 4));
    expectInOrder(rowTexts(tester), [
      '1 adult | 1 × 1 night × 7,00 € | 7,00 €',
      '4 children (under 7) | free | 0,00 €',
      'Tourist tax | 1 × 1 night × 1,00 € | 1,00 €',
      'Total | 8,00 €',
    ], what: 'itemised row');
  });

  testWidgets('Price preview 12 - Free amenities never appear in the price', (tester) async {
    await pumpPreview(tester, workedExample);
    for (final amenity in ['Water', 'Waste disposal', 'Showers', 'Fridge', 'Pool']) {
      expect(find.descendant(of: itemised, matching: find.textContaining(amenity)), findsNothing, reason: '$amenity is free');
    }
  });

  testWidgets('Price preview 13 - Inputs stay within their limits', (tester) async {
    await pumpPreview(tester, const Party(adults: 20));
    await tapKey(tester, 'nights.fewer');
    await tapKey(tester, 'adults.more');
    await tapKey(tester, 'washes.fewer');
    expect(shownCount(tester, Counter.nights), '1', reason: 'at least one night');
    expect(shownCount(tester, Counter.adults), '20', reason: 'at most 20 adults');
    expect(shownCount(tester, Counter.washes), '0', reason: 'no negative washing machine uses');
  });

  testWidgets('Price preview 14 - The amount to pay is rounded to the nearest 0,10 €', (tester) async {
    await pumpPreview(tester, const Party(adults: 12, children: 1));
    await tapKey(tester, 'percent.10');
    expectInOrder(lastRows(tester, 3), [
      'Total | 101,00 €',
      'Reduction 10 % | −10,10 €',
      'To pay | 90,90 €',
    ], what: 'settlement row');
  });

  testWidgets('Price preview 15 - Choosing the active percentage again removes it', (tester) async {
    await pumpPreview(tester, const Party(adults: 12, children: 1));
    await tapKey(tester, 'percent.10');
    await tapKey(tester, 'percent.10');
    expect(rowTexts(tester).last, 'Total | 101,00 €', reason: 'the reduction is gone');
  });

  testWidgets('Price preview 18 - An own price lower, equal or higher than the total', (tester) async {
    final cubit = await pumpPreview(tester, const Party(adults: 9, children: 5));
    for (final (entry, line) in [
      ('40,00', 'Reduction | −57,00 €'),
      ('97,00', 'Reduction | 0,00 €'),
      ('110,00', 'Adjusted price | 13,00 €'),
    ]) {
      await tester.enterText(byKey('ownPrice'), entry);
      await tapKey(tester, 'ownPrice.apply');
      final [adjustment, toPay] = lastRows(tester, 2);
      expect(adjustment, line, reason: 'adjustment for an own price of $entry');
      expect(toPay, 'To pay | $entry €', reason: 'the own price $entry is to pay');
      expect(cubit.state.ownPriceRefused, isFalse, reason: '$entry is accepted');
      expect(find.byType(AlertDialog), findsNothing, reason: 'no confirmation is asked');
    }
  });

  testWidgets('Price preview 20 - A refused own price leaves the previous amount to pay standing', (tester) async {
    await pumpPreview(tester, const Party(adults: 12, children: 1));
    await tapKey(tester, 'percent.10');
    await tester.enterText(byKey('ownPrice'), '1.234,50');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text(refusal), findsOneWidget, reason: '"1.234,50" is refused');
    expect(rowTexts(tester).last, 'To pay | 90,90 €', reason: 'the 10 % amount stands');
  });

  testWidgets('Price preview 21 - The refusal message goes once an own price is accepted', (tester) async {
    await pumpPreview(tester, const Party(adults: 12, children: 1));
    await tester.enterText(byKey('ownPrice'), '40a');
    await tapKey(tester, 'ownPrice.apply');
    expect(find.text(refusal), findsOneWidget, reason: '"40a" is refused');
    await tester.enterText(byKey('ownPrice'), '40,00');
    await tapKey(tester, 'ownPrice.apply');
    expect(find.text(refusal), findsNothing, reason: '"40,00" is accepted');
    expect(rowTexts(tester).last, 'To pay | 40,00 €', reason: 'the own price is to pay');
  });

  testWidgets('Price preview 25 - Removing a reduction brings back the calculated total', (tester) async {
    const stay = Party(nights: 5, adults: 2, vehicle: Vehicle.caravan);
    final cubit = await pumpPreview(tester, stay);
    await tapKey(tester, 'percent.10');
    await tapKey(tester, 'removeReduction');
    expect(rowTexts(tester).last, 'Total | 110,00 €', reason: 'the calculated total is back');
    expect(cubit.state.preview.reduction, isA<NoReduction>(), reason: 'the reduction is removed');
    expect(cubit.state.preview.party, stay, reason: 'the party is unchanged');
  });

  testWidgets('Price preview 26 - Removing every adult removes the price and its reduction', (tester) async {
    await pumpPreview(tester, const Party(nights: 5, adults: 2, children: 1, vehicle: Vehicle.caravan));
    await tapKey(tester, 'percent.10');
    await tapKey(tester, 'adults.fewer');
    await tapKey(tester, 'adults.fewer');
    expect(find.text(hint), findsOneWidget, reason: 'no adult, no price');
    await tapKey(tester, 'adults.more');
    await tapKey(tester, 'adults.more');
    expect(rowTexts(tester).last, 'Total | 135,00 €', reason: 'the reduction did not come back');
  });

  testWidgets('Price preview 29 - The price cannot be shown to the guests while no price exists', (tester) async {
    await pumpPreview(tester);
    expect(isEnabled(tester, 'showGuests'), isFalse, reason: 'nothing to show the guests');
  });

  testWidgets('Price preview 35 - Only the itemised price changes language', (tester) async {
    await pumpPreview(tester, const Party(adults: 2));
    await tapKey(tester, 'language.tr');
    expect(inItemised('Toplam'), findsOneWidget, reason: 'the itemised price is in Turkish');
    for (final label in ['Adults', 'Nights', 'Vehicle', 'Electricity', 'Show to guests', 'Start again', 'Own price']) {
      expect(find.text(label), findsWidgets, reason: 'the owner control "$label" stays in English');
    }
  });

  testWidgets('Price preview 37 - Starting again returns every input to its starting value', (tester) async {
    final cubit = await pumpPreview(tester, workedExample);
    await tapKey(tester, 'percent.10');
    await tapKey(tester, 'language.nl');
    await tapKey(tester, 'startAgain');
    expect(find.text(hint), findsOneWidget, reason: 'no price after starting again');
    expect(shownCount(tester, Counter.adults), '0', reason: 'adults start at 0');
    expect(shownCount(tester, Counter.nights), '1', reason: 'nights start at 1');
    expect(isSelected(tester, 'language.en'), isTrue, reason: 'English is the guest language again');
    expect(cubit.state.preview.reduction, isA<NoReduction>(), reason: 'no reduction after starting again');
  });

  testWidgets('Price preview 38 - Going back after a mistaken start again restores the previous party', (tester) async {
    await pumpPreview(tester, workedExample);
    await tapKey(tester, 'percent.10');
    await tapKey(tester, 'language.nl');
    await tapKey(tester, 'startAgain');
    await tapKey(tester, 'goBack');
    expect(rowTexts(tester).last, 'Te betalen | 94,50 €', reason: 'the Dutch price with 10 % is back');
    expect(shownCount(tester, Counter.adults), '2', reason: 'the adults are back');
  });

  testWidgets('Price preview 39 - The previous party is gone once the next party has an input', (tester) async {
    await pumpPreview(tester, const Party(nights: 5, adults: 2, vehicle: Vehicle.caravan));
    await tapKey(tester, 'startAgain');
    expect(byKey('goBack'), findsOneWidget, reason: 'going back is offered after starting again');
    await tapKey(tester, 'adults.more');
    expect(byKey('goBack'), findsNothing, reason: 'the next party has an input');
  });

  testWidgets('Price preview 40 - Nothing is kept when the app is opened again', (tester) async {
    await pumpPreview(tester, const Party(nights: 5, adults: 2, vehicle: Vehicle.caravan));
    await pumpPreview(tester);
    expect(find.text(hint), findsOneWidget, reason: 'no price after reopening');
    expect(byKey('goBack'), findsNothing, reason: 'no previous party after reopening');
  });
}
