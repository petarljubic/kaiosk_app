import 'package:material_ui/material_ui.dart';

import 'package:kaiosk/core/l10n/guest_locales.dart';
import 'package:kaiosk/core/theme/app_theme.dart';
import 'package:kaiosk/features/price_preview/domain/quote.dart';
import 'package:kaiosk/features/price_preview/domain/settlement.dart';
import 'package:kaiosk/features/price_preview/view/widgets/euro_format.dart';
import 'package:kaiosk/features/price_preview/view/widgets/price_wording.dart';

class ItemisedPrice extends StatelessWidget {
  const ItemisedPrice({
    super.key,
    required this.quote,
    required this.settlement,
    required this.language,
  });

  final Quote quote;
  final Settlement settlement;
  final Locale language;

  @override
  Widget build(BuildContext context) => Localizations.override(
        context: context,
        locale: language,
        child: Builder(builder: _buildInLanguage),
      );

  Widget _buildInLanguage(BuildContext context) {
    final wording = context.wording;
    final adjustment = settlement.adjustment;
    final lines = quote.lines.map(
      (line) => _Row(label: wording.label(line), workedOut: wording.workedOut(line), amount: line.amount.euro),
    );
    return DefaultTextStyle.merge(
      style: context.priceStyles.line,
      child: Column(
        key: const ValueKey('itemised'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...lines,
          const Divider(),
          _Row(label: wording.lineTotal, amount: settlement.total.euro, isHeadline: adjustment == null),
          if (adjustment != null) ...[
            _Row(label: wording.adjustmentLabel(adjustment), amount: wording.adjustmentAmount(adjustment)),
            _Row(label: wording.lineToPay, amount: settlement.toPay.euro, isHeadline: true),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.amount, this.workedOut, this.isHeadline = false});

  final String label;
  final String? workedOut;
  final String amount;
  final bool isHeadline;

  @override
  Widget build(BuildContext context) {
    final styles = context.priceStyles;
    final shownWorkedOut = workedOut;
    return Padding(
      key: const ValueKey('row'),
      padding: EdgeInsets.symmetric(vertical: context.spacing.tight),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(flex: 3, child: Text(label, style: isHeadline ? styles.emphasis : null)),
          if (shownWorkedOut != null) Expanded(flex: 3, child: Text(shownWorkedOut)),
          Text(
            amount,
            key: isHeadline ? const ValueKey('headline') : null,
            style: isHeadline ? styles.headline : null,
            textAlign: TextAlign.end,
          ),
        ],
      ),
    );
  }
}
