import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaiosk/features/price_preview/domain/party.dart';
import 'package:kaiosk/features/price_preview/domain/price_preview.dart';
import 'package:kaiosk/features/price_preview/domain/settlement.dart';
import 'package:kaiosk/features/price_preview/view/price_preview_cubit.dart';
import 'package:kaiosk/features/price_preview/view/price_preview_page.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

const phone = Size(375, 812);
const laptop = Size(1400, 1600);

Future<PricePreviewCubit> pumpAt(WidgetTester tester, Size size, [Party party = const Party()]) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final cubit = cubitWith(party);
  await tester.pumpWidget(
    MaterialApp(
      home: BlocProvider.value(value: cubit, child: const PricePreviewPage()),
    ),
  );
  return cubit;
}

Size panelSize(WidgetTester tester) => tester.getSize(find.byKey(const ValueKey('pricePanel')));

Future<List<Size>> panelSizesThroughAParty(WidgetTester tester, PricePreviewCubit cubit) async {
  final sizes = [panelSize(tester)];
  Future<void> after(void Function() change) async {
    change();
    await tester.pumpAndSettle();
    sizes.add(panelSize(tester));
  }

  await after(() => cubit.changeCount(Counter.adults, 1));
  await after(() => cubit.changeCount(Counter.adults, 2));
  await after(() => cubit.changeCount(Counter.children, 1));
  await after(() => cubit.changeCount(Counter.smallChildren, 1));
  await after(() => cubit.changeCount(Counter.washes, 2));
  await after(() => cubit.chooseElectricity(true));
  await after(() => cubit.changeCount(Counter.nights, 60));
  await after(() => cubit.choosePercent(Percent.ten));
  await after(() => cubit.provideOwnPrice('abc'));
  await after(() => cubit.provideOwnPrice('99999,99'));
  await after(() => cubit.chooseLanguage(GuestLanguage.serbian));
  await after(cubit.removeReduction);
  return sizes;
}

List<Finder> lineTexts(int column) => [
  for (final row in find.descendant(of: itemised, matching: find.byKey(const ValueKey('row'))).evaluate().take(6))
    find.descendant(of: find.byWidget(row.widget), matching: find.byType(Text)).at(column),
];

void main() {
  for (final (name, size) in [('laptop', laptop), ('phone', phone)]) {
    testWidgets('UI - The price panel keeps its size while the party changes on a $name', (tester) async {
      final cubit = await pumpAt(tester, size);
      final sizes = await panelSizesThroughAParty(tester, cubit);
      expect(sizes.toSet(), hasLength(1), reason: '$sizes');
      expect(tester.takeException(), isNull);
    });

    testWidgets('UI - Worked-out figures and amounts line up in columns on a $name', (tester) async {
      await pumpAt(tester, size, workedExample.withCount(Counter.washes, 2));
      final starts = {for (final text in lineTexts(1)) tester.getTopLeft(text).dx};
      final ends = {for (final text in lineTexts(2)) tester.getTopRight(text).dx};
      expect(starts, hasLength(1), reason: 'worked-out figures start at $starts');
      expect(ends, hasLength(1), reason: 'amounts end at $ends');
      expect(tester.getTopRight(find.byKey(const ValueKey('headline'))).dx, ends.single);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('UI - The guest language takes one row on a phone and still changes the price wording', (tester) async {
    await pumpAt(tester, phone, workedExample);
    final picker = find.byKey(const ValueKey('language'));
    expect(tester.getSize(picker).height, lessThanOrEqualTo(64));
    await tester.tap(picker);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byKey(const ValueKey('language.german')), matching: find.text('Deutsch')),
    );
    await tester.pumpAndSettle();
    expect(inItemised('Gesamt'), findsOneWidget);
  });

  testWidgets('UI - The guest view language picker takes one row on a phone', (tester) async {
    final cubit = await pumpAt(tester, phone, workedExample);
    cubit.showGuests();
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(const ValueKey('language'))).height, lessThanOrEqualTo(64));
  });
}
