import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaiosk/features/price_preview/data/standard_tariff_repository.dart';
import 'package:kaiosk/features/price_preview/domain/party.dart';
import 'package:kaiosk/features/price_preview/domain/tariff.dart';
import 'package:kaiosk/features/price_preview/view/logic/price_preview_cubit.dart';
import 'package:kaiosk/features/price_preview/view/pages/price_preview_page.dart';
import 'package:material_ui/material_ui.dart';

import '../../../utils/pump_app.dart';

const workedExample = Party(
  nights: 3,
  adults: 2,
  children: 1,
  smallChildren: 1,
  vehicle: Vehicle.camper,
  electricity: true,
);

const workedExampleRows = [
  'Camper | 3 nights × 11,00 € | 33,00 €',
  '2 adults | 2 × 3 nights × 7,00 € | 42,00 €',
  '1 child (7 to 15) | 1 × 3 nights × 4,00 € | 12,00 €',
  '1 child (under 7) | free | 0,00 €',
  'Electricity | 3 nights × 3,00 € | 9,00 €',
  'Tourist tax | 3 × 3 nights × 1,00 € | 9,00 €',
  'Total | 105,00 €',
];

PricePreviewCubit cubitWith(Party party) {
  final cubit = PricePreviewCubit(standardTariff);
  for (final counter in Counter.values) {
    cubit.changeCount(counter, party.count(counter));
  }
  cubit
    ..chooseVehicle(party.vehicle)
    ..chooseElectricity(party.electricity);
  return cubit;
}

Future<PricePreviewCubit> pumpPreview(WidgetTester tester, [Party party = const Party()]) async {
  final cubit = cubitWith(party);
  await pumpApp(tester, BlocProvider.value(value: cubit, child: const PricePreviewPage()));
  return cubit;
}

Finder get itemised => find.byKey(const ValueKey('itemised'));

Finder inItemised(String text) => find.descendant(of: itemised, matching: find.text(text));

String _rowText(Element row) => find
    .descendant(of: find.byWidget(row.widget), matching: find.byType(Text))
    .evaluate()
    .map((text) => (text.widget as Text).data ?? '')
    .join(' | ');

List<String> rowTexts(WidgetTester tester) => find
    .descendant(of: itemised, matching: find.byKey(const ValueKey('row'), skipOffstage: false))
    .evaluate()
    .map(_rowText)
    .toList();

String shownCount(WidgetTester tester, Counter counter) => textOf(tester, '${counter.name}.value');
