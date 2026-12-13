import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/price_preview_cubit.dart';
import '../widgets/guest_view.dart';
import '../widgets/owner_view.dart';

class PricePreviewPage extends StatelessWidget {
  const PricePreviewPage({super.key});

  @override
  Widget build(BuildContext context) => BlocSelector<PricePreviewCubit, PricePreviewState, bool>(
        selector: (state) => state.showingGuests && state.priceExists,
        builder: (context, showingGuests) => showingGuests ? const GuestView() : const OwnerView(),
      );
}
