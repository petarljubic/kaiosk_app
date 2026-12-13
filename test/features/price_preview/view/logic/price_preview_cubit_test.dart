import 'package:flutter_test/flutter_test.dart';
import 'package:kaiosk/features/price_preview/data/standard_tariff_repository.dart';
import 'package:kaiosk/features/price_preview/domain/money.dart';
import 'package:kaiosk/features/price_preview/domain/party.dart';
import 'package:kaiosk/features/price_preview/domain/settlement.dart';
import 'package:kaiosk/features/price_preview/domain/tariff.dart';
import 'package:kaiosk/features/price_preview/view/logic/price_preview_cubit.dart';
import 'package:material_ui/material_ui.dart';

import '../../utils/euros.dart';
import '../../utils/price_preview_harness.dart';

const total101 = Party(adults: 12, children: 1);
const caravanStay = Party(nights: 5, adults: 2, vehicle: Vehicle.caravan);
const dutch = Locale('nl');

Money? toPay(PricePreviewCubit cubit) => cubit.state.preview.settlement?.toPay;

Money? total(PricePreviewCubit cubit) => cubit.state.preview.settlement?.total;

void main() {
  test('Price preview 01 - Nothing is priced before the owner begins', () {
    final state = PricePreviewCubit(standardTariff).state;
    expect(state.priceExists, isFalse, reason: 'no adult yet');
    expect(state.preview.party, const Party(), reason: 'every input at its starting value');
    expect(state.language, const Locale('en'), reason: 'English is the starting guest language');
    expect(state.preview.reduction, isA<NoReduction>(), reason: 'no reduction yet');
  });

  test('Price preview 06 - Each input shows in the price before the next one', () {
    final cubit = cubitWith(const Party(adults: 2));
    expect(total(cubit), euros('16,00 €'), reason: 'two adults');
    cubit.chooseElectricity(true);
    expect(total(cubit), euros('19,00 €'), reason: 'electricity added');
    cubit.chooseVehicle(Vehicle.car);
    expect(total(cubit), euros('24,00 €'), reason: 'car added');
  });

  test('Price preview 20 - A refused own price leaves the previous amount to pay standing', () {
    final cubit = cubitWith(total101)..choosePercent(Percent.ten);
    cubit.provideOwnPrice('40a');
    expect(cubit.state.ownPriceRefused, isTrue, reason: '"40a" is refused');
    expect(cubit.state.preview.reduction, const PercentOff(Percent.ten), reason: 'the 10 % stands');
    expect(toPay(cubit), euros('90,90 €'), reason: 'the previous amount to pay stands');
  });

  test('Price preview 21 - The refusal message goes once an own price is accepted', () {
    final cubit = cubitWith(total101)..provideOwnPrice('1.234,50');
    expect(cubit.state.ownPriceRefused, isTrue, reason: '"1.234,50" is refused');
    cubit.provideOwnPrice('40,00');
    expect(cubit.state.ownPriceRefused, isFalse, reason: '"40,00" is accepted');
    expect(toPay(cubit), euros('40,00 €'), reason: 'the own price is to pay');
  });

  test('Price preview 02 - The owner cannot provide an own price or show the guests without an adult', () {
    final cubit = cubitWith(const Party(children: 2))
      ..provideOwnPrice('40,00')
      ..showGuests();
    expect(cubit.state.preview.reduction, isA<NoReduction>(), reason: 'no own price without a price');
    expect(cubit.state.showingGuests, isFalse, reason: 'nothing to show the guests');
  });

  test('Price preview 30 - Returning from the guests changes nothing', () {
    final cubit = cubitWith(workedExample)
      ..choosePercent(Percent.ten)
      ..chooseLanguage(dutch)
      ..showGuests();
    expect(cubit.state.showingGuests, isTrue, reason: 'the guests see the price');
    cubit.returnFromGuests();
    expect(cubit.state.showingGuests, isFalse, reason: 'the owner is back');
    expect(cubit.state.preview.party, workedExample, reason: 'the party is unchanged');
    expect(cubit.state.language, dutch, reason: 'the guest language is unchanged');
    expect(toPay(cubit), euros('94,50 €'), reason: 'the amount to pay is unchanged');
  });

  test('Price preview 34 - The guest language chosen while showing the guests is the one choice', () {
    final cubit = cubitWith(workedExample)..showGuests();
    cubit.chooseLanguage(const Locale('fr'));
    cubit.returnFromGuests();
    expect(cubit.state.language, const Locale('fr'), reason: 'French was chosen in the guest view');
  });

  test('Price preview 35 - The guest language is one choice kept with the party', () {
    final cubit = cubitWith(caravanStay)
      ..choosePercent(Percent.ten)
      ..chooseLanguage(const Locale('tr'));
    expect(cubit.state.language, const Locale('tr'), reason: 'Turkish was chosen');
    expect(cubit.state.preview.party, caravanStay, reason: 'the party is unchanged');
    expect(cubit.state.preview.reduction, isA<PercentOff>(), reason: 'the reduction is unchanged');
  });

  test('Price preview 37 - Starting again returns every input to its starting value', () {
    final cubit = cubitWith(workedExample)
      ..choosePercent(Percent.ten)
      ..chooseLanguage(dutch)
      ..startAgain();
    expect(cubit.state.priceExists, isFalse, reason: 'no adult after starting again');
    expect(cubit.state.preview.party, const Party(), reason: 'every input at its starting value');
    expect(cubit.state.preview.reduction, isA<NoReduction>(), reason: 'no reduction after starting again');
    expect(cubit.state.language, const Locale('en'), reason: 'English after starting again');
  });

  test('Price preview 38 - Going back after a mistaken start again restores the previous party', () {
    final cubit = cubitWith(workedExample)
      ..choosePercent(Percent.ten)
      ..chooseLanguage(dutch)
      ..startAgain();
    expect(cubit.state.previous, isNotNull, reason: 'the previous party can be restored');
    cubit.goBack();
    expect(cubit.state.preview.party, workedExample, reason: 'the party is restored');
    expect(cubit.state.preview.reduction, const PercentOff(Percent.ten), reason: 'the 10 % is restored');
    expect(cubit.state.language, dutch, reason: 'the guest language is restored');
    expect(toPay(cubit), euros('94,50 €'), reason: 'the amount to pay is restored');
    expect(cubit.state.previous, isNull, reason: 'going back is possible once');
  });

  group('Price preview 39 - The previous party is gone once the next party has an input', () {
    final inputs = <(String, void Function(PricePreviewCubit))>[
      ('1 adult', (cubit) => cubit.changeCount(Counter.adults, 1)),
      ('2 nights', (cubit) => cubit.changeCount(Counter.nights, 2)),
      ('Turkish as guest language', (cubit) => cubit.chooseLanguage(const Locale('tr'))),
    ];
    for (final (name, provide) in inputs) {
      test(name, () {
        final cubit = cubitWith(caravanStay)..startAgain();
        provide(cubit);
        expect(cubit.state.previous, isNull, reason: '$name was the next input');
        cubit.goBack();
        expect(cubit.state.preview.party.adults, isNot(2), reason: 'going back does not restore the caravan stay');
      });
    }
  });

  test('Price preview 40 - Nothing is kept when the app is opened again', () {
    cubitWith(caravanStay).close();
    final reopened = PricePreviewCubit(standardTariff);
    expect(reopened.state.priceExists, isFalse, reason: 'no price after reopening');
    expect(reopened.state.preview.party, const Party(), reason: 'no party after reopening');
    expect(reopened.state.previous, isNull, reason: 'no previous party after reopening');
  });
}
