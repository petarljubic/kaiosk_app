import 'package:material_ui/material_ui.dart';

import 'package:kaiosk/core/theme/price_styles.dart';
import 'package:kaiosk/core/theme/spacing.dart';

abstract final class AppTheme {
  static final light = _build(Brightness.light, PriceStyles.owner);

  static final dark = _build(Brightness.dark, PriceStyles.owner);

  static final guests = _build(Brightness.light, PriceStyles.guests).copyWith(scaffoldBackgroundColor: Colors.white);

  static ThemeData _build(Brightness brightness, PriceStyles priceStyles) => ThemeData(
        brightness: brightness,
        colorSchemeSeed: Colors.green,
        extensions: [Spacing.standard, priceStyles],
      );
}

extension ThemeLookup on BuildContext {
  Spacing get spacing => Theme.of(this).extension<Spacing>() ?? Spacing.standard;

  PriceStyles get priceStyles => Theme.of(this).extension<PriceStyles>() ?? PriceStyles.owner;

  TextTheme get textTheme => Theme.of(this).textTheme;
}
