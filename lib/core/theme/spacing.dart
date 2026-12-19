import 'package:material_ui/material_ui.dart';

final class Spacing extends ThemeExtension<Spacing> {
  const Spacing({
    required this.tight,
    required this.small,
    required this.medium,
    required this.large,
    required this.extraLarge,
    required this.valueWidth,
  });

  static const standard = Spacing(tight: 6, small: 8, medium: 12, large: 16, extraLarge: 24, valueWidth: 48);

  final double tight;
  final double small;
  final double medium;
  final double large;
  final double extraLarge;
  final double valueWidth;

  @override
  Spacing copyWith({
    double? tight,
    double? small,
    double? medium,
    double? large,
    double? extraLarge,
    double? valueWidth,
  }) =>
      Spacing(
        tight: tight ?? this.tight,
        small: small ?? this.small,
        medium: medium ?? this.medium,
        large: large ?? this.large,
        extraLarge: extraLarge ?? this.extraLarge,
        valueWidth: valueWidth ?? this.valueWidth,
      );

  @override
  Spacing lerp(Spacing? other, double t) {
    if (other == null) return this;
    double between(double a, double b) => a + (b - a) * t;
    return Spacing(
      tight: between(tight, other.tight),
      small: between(small, other.small),
      medium: between(medium, other.medium),
      large: between(large, other.large),
      extraLarge: between(extraLarge, other.extraLarge),
      valueWidth: between(valueWidth, other.valueWidth),
    );
  }
}
