import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../domain/price_preview.dart';
import '../domain/quote.dart';
import '../domain/settlement.dart';
import 'euro_format.dart';
import 'guest_wording.dart';

class ItemisedPrice extends StatelessWidget {
  const ItemisedPrice({
    super.key,
    required this.quote,
    required this.settlement,
    required this.language,
    this.forGuests = false,
    this.placeholder,
  });

  final Quote? quote;
  final Settlement? settlement;
  final GuestLanguage language;
  final bool forGuests;
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).textTheme.bodyLarge!
        .copyWith(fontSize: forGuests ? 24 : 16, fontFeatures: const [FontFeature.tabularFigures()]);
    return DefaultTextStyle(
      style: base,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final shown = quote;
          final amounts = [for (final line in shown?.lines ?? const <PriceLine>[]) euro(line.amount)];
          final grid = _Grid.of(context, base, constraints.maxWidth, _headline(base), amounts);
          return SizedBox(
            height: grid.height,
            child: shown == null
                ? Center(child: placeholder)
                : _priceColumn(wordingFor(language), shown, settlement!, grid),
          );
        },
      ),
    );
  }

  Widget _priceColumn(GuestWording wording, Quote quote, Settlement settlement, _Grid grid) {
    final adjustment = settlement.adjustment;
    final headline = _headline(grid.base);
    return Column(
      key: const ValueKey('itemised'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final line in quote.lines)
          _Line(grid: grid, label: wording.label(line), workedOut: wording.workedOut(line), amount: euro(line.amount)),
        const Spacer(),
        const Divider(height: _Grid.dividerHeight),
        if (adjustment == null) SizedBox(height: grid.summaryExtent * 2),
        _Summary(
          grid: grid,
          label: wording.total,
          amount: euro(settlement.total),
          headline: adjustment == null ? headline : null,
        ),
        if (adjustment != null) ...[
          _Summary(
            grid: grid,
            label: wording.adjustmentLabel(adjustment),
            amount: wording.adjustmentAmount(adjustment),
          ),
          _Summary(grid: grid, label: wording.toPay, amount: euro(settlement.toPay), headline: headline),
        ],
      ],
    );
  }

  TextStyle _headline(TextStyle base) =>
      base.copyWith(fontSize: forGuests ? 72 : 28, fontWeight: FontWeight.bold, color: forGuests ? Colors.black : null);
}

final class _Grid {
  _Grid._(this.base, this.compact, this.lineExtent, this.summaryExtent, this.headlineExtent, this.amountWidth);

  static const lineSlots = 7;
  static const dividerHeight = 17.0;
  static const _rowPadding = 12.0;
  factory _Grid.of(BuildContext context, TextStyle base, double width, TextStyle headline, List<String> amounts) {
    final scaler = MediaQuery.textScalerOf(context);
    double measure(TextStyle style, String text, {bool wide = false}) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      final size = wide ? painter.width : painter.height;
      painter.dispose();
      return size;
    }

    final compact = width < base.fontSize! * 32;
    final textLine = measure(base, 'Ag');
    final lineExtent = textLine * (compact ? 2 : 1) + _rowPadding;
    return _Grid._(
      base,
      compact,
      lineExtent,
      textLine + _rowPadding,
      measure(headline, 'Ag') + (compact ? textLine : 0) + _rowPadding,
      [0.0, for (final amount in amounts) measure(base, amount, wide: true)].reduce(max),
    );
  }

  final TextStyle base;
  final bool compact;
  final double lineExtent;
  final double summaryExtent;
  final double headlineExtent;
  final double amountWidth;

  double get height => lineSlots * lineExtent + dividerHeight + summaryExtent * 2 + headlineExtent;
}

class _Line extends StatelessWidget {
  const _Line({required this.grid, required this.label, required this.workedOut, required this.amount});

  final _Grid grid;
  final String label;
  final String workedOut;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final figures = Text(workedOut, maxLines: 1, softWrap: false, overflow: TextOverflow.fade);
    final name = Text(label, maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis);
    return SizedBox(
      key: const ValueKey('row'),
      height: grid.lineExtent,
      child: Row(
        children: [
          if (grid.compact)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  name,
                  DefaultTextStyle.merge(style: _quiet(context), child: figures),
                ],
              ),
            )
          else ...[
            Expanded(flex: 5, child: name),
            const SizedBox(width: 12),
            Expanded(flex: 6, child: figures),
          ],
          const SizedBox(width: 12),
          SizedBox(
            width: grid.amountWidth,
            child: Text(amount, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }

  TextStyle _quiet(BuildContext context) => TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant);
}

class _Summary extends StatelessWidget {
  const _Summary({required this.grid, required this.label, required this.amount, this.headline});

  final _Grid grid;
  final String label;
  final String amount;
  final TextStyle? headline;

  @override
  Widget build(BuildContext context) {
    final style = headline;
    final labelSize = grid.compact ? grid.base.fontSize : null;
    final name = Text(
      label,
      style: style?.copyWith(fontSize: labelSize),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    if (style == null) {
      return SizedBox(
        key: const ValueKey('row'),
        height: grid.summaryExtent,
        child: Row(
          children: [
            Expanded(child: name),
            Text(amount, textAlign: TextAlign.end),
          ],
        ),
      );
    }
    final figure = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: Text(amount, key: const ValueKey('headline'), style: style, textAlign: TextAlign.end),
    );
    return SizedBox(
      key: const ValueKey('row'),
      height: grid.headlineExtent,
      child: grid.compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                name,
                Flexible(child: figure),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: name),
                Flexible(flex: 3, child: figure),
              ],
            ),
    );
  }
}
