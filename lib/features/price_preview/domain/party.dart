import 'package:equatable/equatable.dart';

import 'package:kaiosk/features/price_preview/domain/tariff.dart';

final class Party extends Equatable {
  const Party({
    this.adults = 0,
    this.children = 0,
    this.smallChildren = 0,
    this.vehicle,
    this.electricity = false,
    this.nights = 1,
    this.washes = 0,
  });

  final int adults;
  final int children;
  final int smallChildren;
  final Vehicle? vehicle;
  final bool electricity;
  final int nights;
  final int washes;

  int count(Counter counter) => switch (counter) {
        Counter.adults => adults,
        Counter.children => children,
        Counter.smallChildren => smallChildren,
        Counter.nights => nights,
        Counter.washes => washes,
      };

  Party withCount(Counter counter, int value) => switch (counter) {
        Counter.adults => copyWith(adults: value),
        Counter.children => copyWith(children: value),
        Counter.smallChildren => copyWith(smallChildren: value),
        Counter.nights => copyWith(nights: value),
        Counter.washes => copyWith(washes: value),
      };

  Party copyWith({
    int? adults,
    int? children,
    int? smallChildren,
    Vehicle? Function()? vehicle,
    bool? electricity,
    int? nights,
    int? washes,
  }) =>
      Party(
        adults: adults ?? this.adults,
        children: children ?? this.children,
        smallChildren: smallChildren ?? this.smallChildren,
        vehicle: vehicle == null ? this.vehicle : vehicle(),
        electricity: electricity ?? this.electricity,
        nights: nights ?? this.nights,
        washes: washes ?? this.washes,
      );

  @override
  List<Object?> get props => [adults, children, smallChildren, vehicle, electricity, nights, washes];
}
