import 'package:flutter_test/flutter_test.dart';
import 'package:kaiosk/features/price_preview/data/standard_tariff_repository.dart';
import 'package:kaiosk/features/price_preview/domain/money.dart';
import 'package:kaiosk/features/price_preview/domain/own_price_entry.dart';
import 'package:kaiosk/features/price_preview/domain/party.dart';
import 'package:kaiosk/features/price_preview/domain/price_preview.dart';
import 'package:kaiosk/features/price_preview/domain/settlement.dart';
import 'package:kaiosk/features/price_preview/domain/tariff.dart';

import '../utils/euros.dart';

const total101 = PricePreview(standardTariff, party: Party(adults: 12, children: 1));
const total97 = PricePreview(standardTariff, party: Party(adults: 9, children: 5));
const caravanStay = PricePreview(standardTariff, party: Party(nights: 5, adults: 2, vehicle: Vehicle.caravan));

Settlement settled(PricePreview preview) => preview.settlement ?? (throw StateError('no price for ${preview.party}'));

Money takenOff(String shown) => euros(shown.replaceAll('−', ''));

Money ownPrice(String entry) => parseOwnPrice(entry) ?? (throw StateError('$entry was refused'));

void main() {
  group('Price preview 14 - The amount to pay is rounded to the nearest 0,10 €', () {
    final rows = <(String, Percent, String, String)>[
      ('101,00 €', Percent.ten, '−10,10 €', '90,90 €'),
      ('97,00 €', Percent.three, '−2,90 €', '94,10 €'),
      ('101,00 €', Percent.three, '−3,00 €', '98,00 €'),
      ('359,00 €', Percent.three, '−10,80 €', '348,20 €'),
      ('25,00 €', Percent.five, '−1,20 €', '23,80 €'),
      ('97,00 €', Percent.five, '−4,80 €', '92,20 €'),
      ('105,00 €', Percent.ten, '−10,50 €', '94,50 €'),
    ];
    for (final (total, percent, off, toPay) in rows) {
      test('$total ${percent.value} %', () {
        final settlement = settle(euros(total), PercentOff(percent));
        expect(settlement.total, euros(total), reason: 'the total is not changed by a percentage');
        expect(settlement.adjustment, PercentTakenOff(percent, takenOff(off)), reason: '${percent.value} % of $total');
        expect(settlement.toPay, euros(toPay), reason: 'rounded to the nearest 0,10 €');
      });
    }
  });

  test('Price preview 15 - Choosing the active percentage again removes it', () {
    final preview = total101.choosePercent(Percent.ten).choosePercent(Percent.ten);
    expect(preview.reduction, isA<NoReduction>(), reason: 'the second choice removes the 10 %');
    expect(settled(preview).toPay, euros('101,00 €'), reason: 'the total is to pay again');
  });

  test('Price preview 16 - A different percentage replaces the active one', () {
    final preview = total101.choosePercent(Percent.ten).choosePercent(Percent.five);
    expect(preview.reduction, const PercentOff(Percent.five), reason: '5 % replaces 10 %');
    expect(settled(preview).toPay, euros('96,00 €'), reason: '5 % off 101,00 €, rounded');
  });

  test('Price preview 17 - A percentage follows a change of inputs', () {
    final reduced = caravanStay.choosePercent(Percent.ten);
    expect(settled(reduced).total, euros('110,00 €'), reason: 'five nights');
    final settlement = settled(reduced.changeCount(Counter.nights, 6));
    expect(settlement.total, euros('132,00 €'), reason: 'six nights');
    expect(settlement.adjustment?.amount, takenOff('−13,20 €'), reason: '10 % of the new total');
    expect(settlement.toPay, euros('118,80 €'), reason: 'the new total less 10 %');
  });

  group('Price preview 18 - An own price lower, equal or higher than the total', () {
    final rows = <(String, Type, String, String)>[
      ('40,00', OwnPriceTakenOff, '−57,00 €', '40,00 €'),
      ('96,99', OwnPriceTakenOff, '−0,01 €', '96,99 €'),
      ('97,00', OwnPriceTakenOff, '0,00 €', '97,00 €'),
      ('110,00', OwnPriceAdded, '13,00 €', '110,00 €'),
    ];
    for (final (entry, kind, difference, toPay) in rows) {
      test(entry, () {
        final settlement = settled(total97.applyOwnPrice(ownPrice(entry)));
        expect(settlement.total, euros('97,00 €'), reason: 'an own price leaves the total');
        expect(settlement.adjustment.runtimeType, kind, reason: 'an own price of $entry against 97,00 €');
        expect(settlement.adjustment?.amount, takenOff(difference), reason: 'difference to the total');
        expect(settlement.toPay, euros(toPay), reason: 'the own price is to pay');
      });
    }
  });

  group('Price preview 19 - Own prices the owner may provide', () {
    final rows = <(String, String)>[
      ('40', '40,00 €'),
      ('40,5', '40,50 €'),
      ('40.50', '40,50 €'),
      ('0,01', '0,01 €'),
      ('1234,50', '1.234,50 €'),
      ('99999,99', '99.999,99 €'),
    ];
    for (final (entry, toPay) in rows) {
      test(entry, () => expect(parseOwnPrice(entry), euros(toPay), reason: '"$entry" is accepted as $toPay'));
    }
  });

  group('Price preview 20 - A refused own price leaves the previous amount to pay standing', () {
    const entries = ['40a', '1.234,50', '40.5.0', '40,505', '0', '0,00', '-40', '40 €', '4 0', '100000', '99999,999', ''];
    for (final entry in entries) {
      test('"$entry"', () => expect(parseOwnPrice(entry), isNull, reason: '"$entry" is refused'));
    }
  });

  test('Price preview 22 - An own price stays fixed when inputs change', () {
    final preview = caravanStay.applyOwnPrice(euros('40,00 €')).changeCount(Counter.nights, 6);
    expect(settled(preview).total, euros('132,00 €'), reason: 'the total follows the nights');
    expect(settled(preview).toPay, euros('40,00 €'), reason: 'the own price does not follow the nights');
  });

  test('Price preview 23 - An own price replaces a percentage', () {
    final preview = total101.choosePercent(Percent.ten).applyOwnPrice(euros('40,00 €'));
    expect(preview.reduction, isA<OwnPrice>(), reason: 'the own price replaced 10 %');
    expect(settled(preview).toPay, euros('40,00 €'), reason: 'the own price is to pay');
  });

  test('Price preview 24 - A percentage replaces an own price', () {
    final preview = total101.applyOwnPrice(euros('40,00 €')).choosePercent(Percent.five);
    expect(preview.reduction, const PercentOff(Percent.five), reason: '5 % replaced the own price');
    expect(settled(preview).toPay, euros('96,00 €'), reason: '5 % off 101,00 €, rounded');
  });

  group('Price preview 25 - Removing a reduction brings back the calculated total', () {
    final rows = <(String, PricePreview)>[
      ('a 10 % reduction', caravanStay.choosePercent(Percent.ten)),
      ('an own price of 40,00 €', caravanStay.applyOwnPrice(euros('40,00 €'))),
      ('an own price of 120,00 €', caravanStay.applyOwnPrice(euros('120,00 €'))),
    ];
    for (final (name, reduced) in rows) {
      test(name, () {
        final preview = reduced.removeReduction();
        expect(preview.reduction, isA<NoReduction>(), reason: '$name is removed');
        expect(settled(preview).toPay, euros('110,00 €'), reason: 'the calculated total is to pay');
        expect(preview.party, caravanStay.party, reason: 'the party is unchanged');
      });
    }
  });

  group('Price preview 26 - Removing every adult removes the price and its reduction', () {
    const stay = PricePreview(standardTariff, party: Party(nights: 5, adults: 2, children: 1, vehicle: Vehicle.caravan));
    final rows = <(String, PricePreview)>[
      ('a 10 % reduction', stay.choosePercent(Percent.ten)),
      ('an own price of 40,00 €', stay.applyOwnPrice(euros('40,00 €'))),
    ];
    for (final (name, reduced) in rows) {
      test(name, () {
        final empty = reduced.changeCount(Counter.adults, 0);
        expect(empty.settlement, isNull, reason: 'no adult, no price');
        expect(empty.reduction, isA<NoReduction>(), reason: '$name goes with the price');
        final again = empty.changeCount(Counter.adults, 2);
        expect(settled(again).toPay, euros('135,00 €'), reason: 'the adults are back without the reduction');
      });
    }
  });

  test('Price preview 02 - No reduction can apply while no price exists', () {
    const childrenOnly = PricePreview(standardTariff, party: Party(children: 2));
    expect(childrenOnly.choosePercent(Percent.ten).reduction, isA<NoReduction>(), reason: 'no percentage without a price');
    expect(childrenOnly.applyOwnPrice(euros('40,00 €')).reduction, isA<NoReduction>(), reason: 'no own price without a price');
  });
}
