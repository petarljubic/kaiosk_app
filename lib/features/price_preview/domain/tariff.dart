import 'package:equatable/equatable.dart';

import 'package:kaiosk/features/price_preview/domain/money.dart';

enum Vehicle { camper, caravan, car, tent, motorbike, bicycle }

enum Counter { adults, children, smallChildren, nights, washes }

final class CountRange extends Equatable {
  const CountRange(this.min, this.max);

  final int min;
  final int max;

  int clamp(int value) => value.clamp(min, max);

  @override
  List<Object> get props => [min, max];
}

final class CountLimits extends Equatable {
  const CountLimits({
    required this.adults,
    required this.children,
    required this.smallChildren,
    required this.nights,
    required this.washes,
  });

  final CountRange adults;
  final CountRange children;
  final CountRange smallChildren;
  final CountRange nights;
  final CountRange washes;

  CountRange of(Counter counter) => switch (counter) {
        Counter.adults => adults,
        Counter.children => children,
        Counter.smallChildren => smallChildren,
        Counter.nights => nights,
        Counter.washes => washes,
      };

  @override
  List<Object> get props => [adults, children, smallChildren, nights, washes];
}

final class VehicleRates extends Equatable {
  const VehicleRates({
    required this.camper,
    required this.caravan,
    required this.car,
    required this.tent,
    required this.motorbike,
    required this.bicycle,
  });

  final Money camper;
  final Money caravan;
  final Money car;
  final Money tent;
  final Money motorbike;
  final Money bicycle;

  Money of(Vehicle vehicle) => switch (vehicle) {
        Vehicle.camper => camper,
        Vehicle.caravan => caravan,
        Vehicle.car => car,
        Vehicle.tent => tent,
        Vehicle.motorbike => motorbike,
        Vehicle.bicycle => bicycle,
      };

  @override
  List<Object> get props => [camper, caravan, car, tent, motorbike, bicycle];
}

final class Tariff extends Equatable {
  const Tariff({
    required this.vehiclePerNight,
    required this.adultPerNight,
    required this.childPerNight,
    required this.electricityPerNight,
    required this.washingMachinePerUse,
    required this.touristTaxPerPersonPerNight,
    required this.limits,
  });

  final VehicleRates vehiclePerNight;
  final Money adultPerNight;
  final Money childPerNight;
  final Money electricityPerNight;
  final Money washingMachinePerUse;
  final Money touristTaxPerPersonPerNight;
  final CountLimits limits;

  @override
  List<Object> get props => [
        vehiclePerNight,
        adultPerNight,
        childPerNight,
        electricityPerNight,
        washingMachinePerUse,
        touristTaxPerPersonPerNight,
        limits,
      ];
}

abstract interface class TariffRepository {
  Future<Tariff> load();
}
