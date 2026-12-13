import 'package:flutter_test/flutter_test.dart';
import 'package:kaiosk/features/price_preview/data/standard_tariff_repository.dart';
import 'package:kaiosk/features/price_preview/domain/party.dart';
import 'package:kaiosk/features/price_preview/domain/price_preview.dart';
import 'package:kaiosk/features/price_preview/domain/quote.dart';
import 'package:kaiosk/features/price_preview/domain/tariff.dart';

import '../utils/euros.dart';
import '../utils/price_preview_harness.dart';

Quote quoted(Party party) => quoteFor(party, standardTariff) ?? (throw StateError('no price for $party'));

PriceLine lineFor(Party party, LineItem item) => quoted(party).lines.singleWhere((line) => line.item == item);

void main() {
  test('Price preview 02 - Children without an adult give no price', () {
    for (final party in const [Party(smallChildren: 3), Party(children: 2), Party(children: 2, smallChildren: 1)]) {
      expect(quoteFor(party, standardTariff), isNull, reason: 'a party without an adult has no price: $party');
    }
  });

  test('Price preview 03 - The first adult brings the price', () {
    expect(quoted(const Party(adults: 1)).total, euros('8,00 €'), reason: 'one adult for one night with tourist tax');
  });

  test('Price preview 04 - The worked example is itemised line by line', () {
    final lines = quoted(workedExample).lines;
    final expected = [
      (LineItem.vehicle, '33,00 €'),
      (LineItem.adults, '42,00 €'),
      (LineItem.children, '12,00 €'),
      (LineItem.smallChildren, '0,00 €'),
      (LineItem.electricity, '9,00 €'),
      (LineItem.touristTax, '9,00 €'),
    ];
    expect(lines.length, expected.length, reason: 'one line per charged item');
    for (final (index, (item, amount)) in expected.indexed) {
      expect(lines[index].item, item, reason: 'line ${index + 1} is the ${item.name} line');
      expect(lines[index].amount, euros(amount), reason: 'the ${item.name} line costs $amount');
    }
    expect(quoted(workedExample).total, euros('105,00 €'), reason: 'the worked example total');
  });

  group('Price preview 05 - The total matches the rates to the cent', () {
    final rows = <(Party, String)>[
      (const Party(nights: 1, adults: 1), '8,00 €'),
      (workedExample, '105,00 €'),
      (const Party(nights: 5, adults: 2, vehicle: Vehicle.caravan), '110,00 €'),
      (const Party(nights: 1, adults: 3, vehicle: Vehicle.tent), '27,00 €'),
      (const Party(nights: 2, adults: 1, smallChildren: 5, vehicle: Vehicle.bicycle, washes: 3), '30,00 €'),
      (const Party(nights: 4, adults: 1, children: 2, vehicle: Vehicle.motorbike, electricity: true, washes: 1), '96,00 €'),
      (const Party(nights: 60, adults: 20, children: 20, smallChildren: 20, vehicle: Vehicle.camper, electricity: true, washes: 20), '16.520,00 €'),
    ];
    for (final (party, total) in rows) {
      test(total, () => expect(quoted(party).total, euros(total), reason: 'total for $party'));
    }
  });

  group('Price preview 06 - Each input shows in the price before the next one', () {
    const base = Party(adults: 2);
    final rows = <(String, Party, String)>[
      ('electricity', base.copyWith(electricity: true), '19,00 €'),
      ('nights', base.withCount(Counter.nights, 2), '32,00 €'),
      ('vehicle', base.copyWith(vehicle: () => Vehicle.car), '21,00 €'),
      ('washing machine uses', base.withCount(Counter.washes, 1), '20,00 €'),
      ('children aged 7 to 15', base.withCount(Counter.children, 1), '21,00 €'),
      ('children under 7', base.withCount(Counter.smallChildren, 2), '16,00 €'),
      ('adults', base.withCount(Counter.adults, 3), '24,00 €'),
    ];
    test('starting total', () => expect(quoted(base).total, euros('16,00 €'), reason: 'two adults, one night'));
    for (final (input, changed, total) in rows) {
      test(input, () => expect(quoted(changed).total, euros(total), reason: 'total after changing $input'));
    }
  });

  test('Price preview 07 - Only the newly chosen vehicle applies', () {
    final party = const Party(nights: 3, adults: 2, vehicle: Vehicle.camper).copyWith(vehicle: () => Vehicle.car);
    final vehicleLine = lineFor(party, LineItem.vehicle);
    expect(vehicleLine.vehicle, Vehicle.car, reason: 'the car replaced the camper');
    expect(vehicleLine.amount, euros('15,00 €'), reason: 'three nights at the car rate');
    expect(quoted(party).total, euros('63,00 €'), reason: 'the total no longer holds the camper');
  });

  test('Price preview 08 - Electricity is charged for every night', () {
    final line = lineFor(const Party(adults: 2, electricity: true, nights: 4), LineItem.electricity);
    expect(line.nights, 4, reason: 'electricity is charged per night');
    expect(line.amount, euros('12,00 €'), reason: 'four nights of electricity');
  });

  test('Price preview 09 - Washing machine uses do not depend on the nights', () {
    final line = lineFor(const Party(adults: 2, washes: 2, nights: 5), LineItem.washingMachine);
    expect(line.quantity, 2, reason: 'the washing machine is charged per use');
    expect(line.nights, 1, reason: 'the nights do not multiply the washing machine');
    expect(line.amount, euros('8,00 €'), reason: 'two uses');
  });

  group('Price preview 10 - The tourist tax is charged per adult and child aged 7 to 15, per night', () {
    final rows = <(Party, int, int, String)>[
      (const Party(nights: 1, adults: 1), 1, 1, '1,00 €'),
      (const Party(nights: 3, adults: 2, children: 1, smallChildren: 1), 3, 3, '9,00 €'),
      (const Party(nights: 2, adults: 1, smallChildren: 5), 1, 2, '2,00 €'),
      (const Party(nights: 60, adults: 20, children: 20, smallChildren: 20), 40, 60, '2.400,00 €'),
    ];
    for (final (party, people, nights, amount) in rows) {
      test(amount, () {
        final taxLines = quoted(party).lines.where((line) => line.item == LineItem.touristTax);
        expect(taxLines, hasLength(1), reason: 'the tourist tax is one line');
        expect(taxLines.single.quantity, people, reason: 'adults and children aged 7 to 15 pay the tax');
        expect(taxLines.single.nights, nights, reason: 'the tax is paid for every night');
        expect(taxLines.single.amount, euros(amount), reason: 'tax amount for $party');
      });
    }
  });

  test('Price preview 11 - Items with nothing to charge have no line, except children under 7', () {
    const party = Party(adults: 1, smallChildren: 4);
    final items = quoted(party).lines.map((line) => line.item).toList();
    expect(items, [LineItem.adults, LineItem.smallChildren, LineItem.touristTax], reason: 'only charged items and children under 7');
    final free = lineFor(party, LineItem.smallChildren);
    expect(free.quantity, 4, reason: 'every child under 7 is counted');
    expect(free.amount, euros('0,00 €'), reason: 'children under 7 are free');
  });

  group('Price preview 13 - Inputs stay within their limits', () {
    final rows = <(Counter, int, int)>[
      (Counter.nights, 1, -1),
      (Counter.nights, 60, 1),
      (Counter.adults, 0, -1),
      (Counter.adults, 20, 1),
      (Counter.children, 0, -1),
      (Counter.children, 20, 1),
      (Counter.smallChildren, 0, -1),
      (Counter.smallChildren, 20, 1),
      (Counter.washes, 0, -1),
      (Counter.washes, 20, 1),
    ];
    for (final (counter, value, step) in rows) {
      test('${counter.name} $value', () {
        final atLimit = const PricePreview(standardTariff).changeCount(counter, value);
        final beyond = atLimit.changeCount(counter, value + step);
        expect(beyond.party.count(counter), value, reason: '${counter.name} stays at its limit $value');
      });
    }
  });
}
