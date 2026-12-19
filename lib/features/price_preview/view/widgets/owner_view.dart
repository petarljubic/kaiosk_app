import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kaiosk/core/l10n/guest_locales.dart';
import 'package:kaiosk/core/theme/app_theme.dart';
import 'package:kaiosk/features/price_preview/domain/price_preview.dart';
import 'package:kaiosk/features/price_preview/domain/tariff.dart';
import 'package:kaiosk/features/price_preview/view/logic/price_preview_cubit.dart';
import 'package:kaiosk/features/price_preview/view/widgets/input_controls.dart';
import 'package:kaiosk/features/price_preview/view/widgets/itemised_price.dart';
import 'package:kaiosk/features/price_preview/view/widgets/price_wording.dart';
import 'package:kaiosk/features/price_preview/view/widgets/reduction_controls.dart';

const _wideLayoutWidth = 900.0;

class OwnerView extends StatelessWidget {
  const OwnerView({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.wording.pricePreviewTitle),
        actions: [const _PartyActions(), SizedBox(width: spacing.small)],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < _wideLayoutWidth) {
            return ListView(
              padding: EdgeInsets.all(spacing.large),
              children: [const _PartyInputs(), SizedBox(height: spacing.extraLarge), const _PricePanel()],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: ListView(padding: EdgeInsets.all(spacing.extraLarge), children: const [_PartyInputs()])),
              Expanded(child: ListView(padding: EdgeInsets.all(spacing.extraLarge), children: const [_PricePanel()])),
            ],
          );
        },
      ),
    );
  }
}

class _PartyActions extends StatelessWidget {
  const _PartyActions();

  @override
  Widget build(BuildContext context) {
    final wording = context.wording;
    return BlocSelector<PricePreviewCubit, PricePreviewState, bool>(
      selector: (state) => state.previous != null,
      builder: (context, canGoBack) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canGoBack)
            TextButton.icon(
              key: const ValueKey('goBack'),
              onPressed: () => context.read<PricePreviewCubit>().goBack(),
              icon: const Icon(Icons.undo),
              label: Text(wording.goBackToPreviousParty),
            ),
          TextButton.icon(
            key: const ValueKey('startAgain'),
            onPressed: () => context.read<PricePreviewCubit>().startAgain(),
            icon: const Icon(Icons.restart_alt),
            label: Text(wording.startAgain),
          ),
        ],
      ),
    );
  }
}

class _PartyInputs extends StatelessWidget {
  const _PartyInputs();

  @override
  Widget build(BuildContext context) {
    final wording = context.wording;
    final spacing = context.spacing;
    final heading = context.textTheme.titleMedium;
    return BlocSelector<PricePreviewCubit, PricePreviewState, PricePreview>(
      selector: (state) => state.preview,
      builder: (context, preview) {
        final party = preview.party;
        final cubit = context.read<PricePreviewCubit>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...Counter.values.map((counter) => Padding(
                  padding: EdgeInsets.only(bottom: spacing.small),
                  child: CountStepper(
                    counter: counter,
                    range: preview.tariff.limits.of(counter),
                    label: wording.counterLabel(counter),
                    value: party.count(counter),
                    onChanged: (value) => cubit.changeCount(counter, value),
                  ),
                )),
            SizedBox(height: spacing.small),
            Text(wording.vehicleHeading, style: heading),
            SizedBox(height: spacing.small),
            Choices<Vehicle?>(
              options: const [null, ...Vehicle.values],
              selected: party.vehicle,
              labelOf: (vehicle) => vehicle == null ? wording.noVehicle : wording.vehicleName(vehicle),
              keyOf: (vehicle) => 'vehicle.${vehicle?.name ?? 'none'}',
              onSelected: cubit.chooseVehicle,
            ),
            SizedBox(height: spacing.small),
            SwitchListTile(
              key: const ValueKey('electricity'),
              contentPadding: EdgeInsets.zero,
              title: Text(wording.electricitySwitch, style: heading),
              value: party.electricity,
              onChanged: cubit.chooseElectricity,
            ),
          ],
        );
      },
    );
  }
}

class _PricePanel extends StatelessWidget {
  const _PricePanel();

  @override
  Widget build(BuildContext context) {
    final wording = context.wording;
    final spacing = context.spacing;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.large),
        child: BlocBuilder<PricePreviewCubit, PricePreviewState>(
          builder: (context, state) {
            final cubit = context.read<PricePreviewCubit>();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(wording.guestLanguageHeading, style: context.textTheme.titleMedium),
                SizedBox(height: spacing.small),
                LanguageChoices(selected: state.language, onSelected: cubit.chooseLanguage),
                SizedBox(height: spacing.large),
                _price(context, state),
                SizedBox(height: spacing.large),
                const ReductionControls(),
                SizedBox(height: spacing.large),
                FilledButton.icon(
                  key: const ValueKey('showGuests'),
                  onPressed: state.priceExists ? cubit.showGuests : null,
                  icon: const Icon(Icons.visibility),
                  label: Text(wording.showToGuests),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _price(BuildContext context, PricePreviewState state) => switch (state.preview) {
        PricePreview(quote: final quote?, settlement: final settlement?) =>
          ItemisedPrice(quote: quote, settlement: settlement, language: state.language),
        _ => Text(context.wording.addAnAdult, style: context.textTheme.titleLarge),
      };
}
