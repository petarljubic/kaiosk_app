import 'package:equatable/equatable.dart';

import 'package:kaiosk/features/price_preview/domain/money.dart';
import 'package:kaiosk/features/price_preview/domain/party.dart';
import 'package:kaiosk/features/price_preview/domain/quote.dart';
import 'package:kaiosk/features/price_preview/domain/settlement.dart';
import 'package:kaiosk/features/price_preview/domain/tariff.dart';

final class PricePreview extends Equatable {
  const PricePreview(
    this.tariff, {
    this.party = const Party(),
    this.reduction = const NoReduction(),
  });

  final Tariff tariff;
  final Party party;
  final Reduction reduction;

  Quote? get quote => quoteFor(party, tariff);

  Settlement? get settlement {
    final current = quote;
    return current == null ? null : settle(current.total, reduction);
  }

  PricePreview changeCount(Counter counter, int value) =>
      withParty(party.withCount(counter, tariff.limits.of(counter).clamp(value)));

  PricePreview chooseVehicle(Vehicle? vehicle) => withParty(party.copyWith(vehicle: () => vehicle));

  PricePreview chooseElectricity(bool wanted) => withParty(party.copyWith(electricity: wanted));

  PricePreview withParty(Party changed) => PricePreview(
        tariff,
        party: changed,
        reduction: quoteFor(changed, tariff) == null ? const NoReduction() : reduction,
      );

  PricePreview choosePercent(Percent percent) {
    final current = reduction;
    final isActive = current is PercentOff && current.percent == percent;
    return _reducedBy(isActive ? const NoReduction() : PercentOff(percent));
  }

  PricePreview applyOwnPrice(Money price) => _reducedBy(OwnPrice(price));

  PricePreview removeReduction() => _reducedBy(const NoReduction());

  PricePreview _reducedBy(Reduction chosen) {
    if (quote == null) return this;
    return PricePreview(tariff, party: party, reduction: chosen);
  }

  @override
  List<Object> get props => [tariff, party, reduction];
}
