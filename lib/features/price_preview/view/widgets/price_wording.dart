import 'package:kaiosk/core/l10n/generated/app_localizations.dart';
import 'package:kaiosk/features/price_preview/domain/quote.dart';
import 'package:kaiosk/features/price_preview/domain/settlement.dart';
import 'package:kaiosk/features/price_preview/domain/tariff.dart';
import 'package:kaiosk/features/price_preview/view/widgets/euro_format.dart';

extension PriceWording on AppLocalizations {
  String vehicleName(Vehicle vehicle) => this.vehicle(vehicle.name);

  String label(PriceLine line) => switch (line.item) {
        LineItem.vehicle => vehicle(line.vehicle?.name ?? ''),
        LineItem.adults => lineAdults(line.quantity),
        LineItem.children => lineChildren(line.quantity),
        LineItem.smallChildren => lineSmallChildren(line.quantity),
        LineItem.electricity => lineElectricity,
        LineItem.washingMachine => lineWashingMachine,
        LineItem.touristTax => lineTouristTax,
      };

  String workedOut(PriceLine line) => switch (line.item) {
        LineItem.vehicle || LineItem.electricity => '${lineNights(line.nights)} × ${line.rate.euro}',
        LineItem.adults ||
        LineItem.children ||
        LineItem.touristTax =>
          '${line.quantity} × ${lineNights(line.nights)} × ${line.rate.euro}',
        LineItem.washingMachine => '${lineUses(line.quantity)} × ${line.rate.euro}',
        LineItem.smallChildren => lineFree,
      };

  String adjustmentLabel(Adjustment adjustment) => switch (adjustment) {
        PercentTakenOff(:final percent) => lineReductionPercent(percent.value),
        OwnPriceTakenOff() => lineReduction,
        OwnPriceAdded() => lineAdjustedPrice,
      };

  String adjustmentAmount(Adjustment adjustment) => switch (adjustment) {
        OwnPriceAdded(:final amount) => amount.euro,
        PercentTakenOff(:final amount) || OwnPriceTakenOff(:final amount) => amount.takenOff,
      };
}
