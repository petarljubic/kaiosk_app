import 'package:get_it/get_it.dart';

import 'package:kaiosk/features/price_preview/data/standard_tariff_repository.dart';
import 'package:kaiosk/features/price_preview/domain/tariff.dart';
import 'package:kaiosk/features/price_preview/view/logic/price_preview_cubit.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  getIt
    ..registerSingleton<TariffRepository>(const StandardTariffRepository())
    ..registerSingletonAsync<Tariff>(() => getIt<TariffRepository>().load())
    ..registerFactory<PricePreviewCubit>(() => PricePreviewCubit(getIt<Tariff>()));
  await getIt.allReady();
}
