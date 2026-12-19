import 'package:equatable/equatable.dart';

import 'package:kaiosk/features/price_preview/domain/money.dart';
import 'package:kaiosk/features/price_preview/domain/party.dart';
import 'package:kaiosk/features/price_preview/domain/tariff.dart';

enum LineItem {
  vehicle,
  adults,
  children,
  smallChildren,
  electricity,
  washingMachine,
  touristTax,
}

final class PriceLine extends Equatable {
  const PriceLine(this.item, this.rate, {this.quantity = 1, this.nights = 1, this.vehicle});

  final LineItem item;
  final Money rate;
  final int quantity;
  final int nights;
  final Vehicle? vehicle;

  Money get amount => rate.times(quantity * nights);

  @override
  List<Object?> get props => [item, rate, quantity, nights, vehicle];
}

final class Quote extends Equatable {
  const Quote(this.lines);

  final List<PriceLine> lines;

  Money get total => lines.fold(Money.zero, (sum, line) => sum + line.amount);

  @override
  List<Object> get props => [lines];
}

Quote? quoteFor(Party party, Tariff tariff) {
  if (party.adults == 0) return null;
  final nights = party.nights;
  return Quote([
    ?_vehicleLine(party, tariff),
    PriceLine(LineItem.adults, tariff.adultPerNight, quantity: party.adults, nights: nights),
    if (party.children > 0)
      PriceLine(LineItem.children, tariff.childPerNight, quantity: party.children, nights: nights),
    if (party.smallChildren > 0) PriceLine(LineItem.smallChildren, Money.zero, quantity: party.smallChildren),
    if (party.electricity) PriceLine(LineItem.electricity, tariff.electricityPerNight, nights: nights),
    if (party.washes > 0) PriceLine(LineItem.washingMachine, tariff.washingMachinePerUse, quantity: party.washes),
    PriceLine(
      LineItem.touristTax,
      tariff.touristTaxPerPersonPerNight,
      quantity: party.adults + party.children,
      nights: nights,
    ),
  ]);
}

PriceLine? _vehicleLine(Party party, Tariff tariff) {
  final vehicle = party.vehicle;
  if (vehicle == null) return null;
  return PriceLine(
    LineItem.vehicle,
    tariff.vehiclePerNight.of(vehicle),
    nights: party.nights,
    vehicle: vehicle,
  );
}
