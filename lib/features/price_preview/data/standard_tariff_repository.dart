import 'package:kaiosk/features/price_preview/domain/money.dart';
import 'package:kaiosk/features/price_preview/domain/tariff.dart';

const standardTariff = Tariff(
  vehiclePerNight: VehicleRates(
    camper: Money.cents(1100),
    caravan: Money.cents(600),
    car: Money.cents(500),
    tent: Money.cents(300),
    motorbike: Money.cents(200),
    bicycle: Money.cents(100),
  ),
  adultPerNight: Money.cents(700),
  childPerNight: Money.cents(400),
  electricityPerNight: Money.cents(300),
  washingMachinePerUse: Money.cents(400),
  touristTaxPerPersonPerNight: Money.cents(100),
  limits: CountLimits(
    adults: CountRange(0, 20),
    children: CountRange(0, 20),
    smallChildren: CountRange(0, 20),
    nights: CountRange(1, 60),
    washes: CountRange(0, 20),
  ),
);

final class StandardTariffRepository implements TariffRepository {
  const StandardTariffRepository();

  @override
  Future<Tariff> load() async => standardTariff;
}
