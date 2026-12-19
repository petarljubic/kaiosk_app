import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kaiosk/core/l10n/guest_locales.dart';
import 'package:kaiosk/features/price_preview/domain/own_price_entry.dart';
import 'package:kaiosk/features/price_preview/domain/price_preview.dart';
import 'package:kaiosk/features/price_preview/domain/settlement.dart';
import 'package:kaiosk/features/price_preview/domain/tariff.dart';

final class PartySnapshot extends Equatable {
  const PartySnapshot(this.preview, this.language);

  final PricePreview preview;
  final Locale language;

  @override
  List<Object> get props => [preview, language];
}

final class PricePreviewState extends Equatable {
  const PricePreviewState({
    required this.preview,
    this.language = ownerLocale,
    this.ownPriceRefused = false,
    this.showingGuests = false,
    this.previous,
  });

  final PricePreview preview;
  final Locale language;
  final bool ownPriceRefused;
  final bool showingGuests;
  final PartySnapshot? previous;

  bool get priceExists => preview.quote != null;

  PricePreviewState copyWith({
    PricePreview? preview,
    Locale? language,
    bool? ownPriceRefused,
    bool? showingGuests,
    PartySnapshot? Function()? previous,
  }) =>
      PricePreviewState(
        preview: preview ?? this.preview,
        language: language ?? this.language,
        ownPriceRefused: ownPriceRefused ?? this.ownPriceRefused,
        showingGuests: showingGuests ?? this.showingGuests,
        previous: previous == null ? this.previous : previous(),
      );

  @override
  List<Object?> get props => [preview, language, ownPriceRefused, showingGuests, previous];
}

final class PricePreviewCubit extends Cubit<PricePreviewState> {
  PricePreviewCubit(Tariff tariff) : super(PricePreviewState(preview: PricePreview(tariff)));

  PricePreview get _preview => state.preview;

  void changeCount(Counter counter, int value) => _provide(_preview.changeCount(counter, value));

  void chooseVehicle(Vehicle? vehicle) => _provide(_preview.chooseVehicle(vehicle));

  void chooseElectricity(bool wanted) => _provide(_preview.chooseElectricity(wanted));

  void chooseLanguage(Locale language) => emit(state.copyWith(language: language, previous: () => null));

  void choosePercent(Percent percent) => _provide(_preview.choosePercent(percent));

  void provideOwnPrice(String entry) {
    if (!state.priceExists) return;
    final price = parseOwnPrice(entry.trim());
    if (price == null) {
      emit(state.copyWith(ownPriceRefused: true));
      return;
    }
    _provide(_preview.applyOwnPrice(price), ownPriceRefused: false);
  }

  void removeReduction() => _provide(_preview.removeReduction());

  void showGuests() {
    if (state.priceExists) emit(state.copyWith(showingGuests: true));
  }

  void returnFromGuests() => emit(state.copyWith(showingGuests: false));

  void startAgain() => emit(PricePreviewState(
        preview: PricePreview(_preview.tariff),
        previous: PartySnapshot(_preview, state.language),
      ));

  void goBack() {
    final previous = state.previous;
    if (previous != null) emit(PricePreviewState(preview: previous.preview, language: previous.language));
  }

  void _provide(PricePreview preview, {bool? ownPriceRefused}) => emit(state.copyWith(
        preview: preview,
        ownPriceRefused: ownPriceRefused,
        previous: () => null,
      ));
}
