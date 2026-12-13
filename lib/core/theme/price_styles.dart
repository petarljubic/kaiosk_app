import 'package:material_ui/material_ui.dart';

final class PriceStyles extends ThemeExtension<PriceStyles> {
  const PriceStyles({required this.line, required this.emphasis, required this.headline});

  static const owner = PriceStyles(
    line: TextStyle(fontSize: 16),
    emphasis: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    headline: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
  );

  static const guests = PriceStyles(
    line: TextStyle(fontSize: 24),
    emphasis: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
    headline: TextStyle(fontSize: 72, fontWeight: FontWeight.bold, color: Colors.black),
  );

  final TextStyle line;
  final TextStyle emphasis;
  final TextStyle headline;

  @override
  PriceStyles copyWith({TextStyle? line, TextStyle? emphasis, TextStyle? headline}) => PriceStyles(
        line: line ?? this.line,
        emphasis: emphasis ?? this.emphasis,
        headline: headline ?? this.headline,
      );

  @override
  PriceStyles lerp(PriceStyles? other, double t) {
    if (other == null) return this;
    return PriceStyles(
      line: TextStyle.lerp(line, other.line, t) ?? line,
      emphasis: TextStyle.lerp(emphasis, other.emphasis, t) ?? emphasis,
      headline: TextStyle.lerp(headline, other.headline, t) ?? headline,
    );
  }
}
