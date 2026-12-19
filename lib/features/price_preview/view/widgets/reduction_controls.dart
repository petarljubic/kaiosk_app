import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kaiosk/core/l10n/guest_locales.dart';
import 'package:kaiosk/core/theme/app_theme.dart';
import 'package:kaiosk/features/price_preview/domain/settlement.dart';
import 'package:kaiosk/features/price_preview/view/logic/price_preview_cubit.dart';
import 'package:kaiosk/features/price_preview/view/widgets/input_controls.dart';

class ReductionControls extends StatefulWidget {
  const ReductionControls({super.key});

  @override
  State<ReductionControls> createState() => _ReductionControlsState();
}

class _ReductionControlsState extends State<ReductionControls> {
  final _ownPrice = TextEditingController();

  @override
  void dispose() {
    _ownPrice.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wording = context.wording;
    final spacing = context.spacing;
    return BlocConsumer<PricePreviewCubit, PricePreviewState>(
      listenWhen: (before, after) => after.preview.reduction is! OwnPrice && !after.ownPriceRefused,
      listener: (context, state) => _ownPrice.clear(),
      builder: (context, state) {
        final cubit = context.read<PricePreviewCubit>();
        final reduction = state.preview.reduction;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(wording.reductionHeading, style: context.textTheme.titleMedium),
            SizedBox(height: spacing.small),
            Choices<Percent>(
              options: Percent.values,
              selected: reduction is PercentOff ? reduction.percent : null,
              labelOf: (percent) => wording.percentChoice(percent.value),
              keyOf: (percent) => 'percent.${percent.value}',
              onSelected: state.priceExists ? cubit.choosePercent : null,
            ),
            SizedBox(height: spacing.medium),
            _ownPriceRow(context, cubit, state),
            if (reduction is! NoReduction)
              TextButton.icon(
                key: const ValueKey('removeReduction'),
                onPressed: cubit.removeReduction,
                icon: const Icon(Icons.close),
                label: Text(wording.removeReduction),
              ),
          ],
        );
      },
    );
  }

  Widget _ownPriceRow(BuildContext context, PricePreviewCubit cubit, PricePreviewState state) {
    final wording = context.wording;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextField(
            key: const ValueKey('ownPrice'),
            controller: _ownPrice,
            enabled: state.priceExists,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            onSubmitted: cubit.provideOwnPrice,
            decoration: InputDecoration(
              labelText: wording.ownPriceLabel,
              suffixText: wording.currencySymbol,
              errorText: state.ownPriceRefused ? wording.ownPriceRefused : null,
            ),
          ),
        ),
        SizedBox(width: context.spacing.small),
        FilledButton.tonal(
          key: const ValueKey('ownPrice.apply'),
          onPressed: state.priceExists ? () => cubit.provideOwnPrice(_ownPrice.text) : null,
          child: Text(wording.applyOwnPrice),
        ),
      ],
    );
  }
}
