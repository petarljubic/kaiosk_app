import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kaiosk/core/l10n/guest_locales.dart';
import 'package:kaiosk/core/theme/app_theme.dart';
import 'package:kaiosk/features/price_preview/domain/price_preview.dart';
import 'package:kaiosk/features/price_preview/view/logic/price_preview_cubit.dart';
import 'package:kaiosk/features/price_preview/view/widgets/input_controls.dart';
import 'package:kaiosk/features/price_preview/view/widgets/itemised_price.dart';

class GuestView extends StatelessWidget {
  const GuestView({super.key});

  @override
  Widget build(BuildContext context) => Theme(
        key: const ValueKey('guestView'),
        data: AppTheme.guests,
        child: Builder(builder: _buildThemed),
      );

  Widget _buildThemed(BuildContext context) {
    final spacing = context.spacing;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(spacing.extraLarge),
          child: BlocBuilder<PricePreviewCubit, PricePreviewState>(
            builder: (context, state) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OutlinedButton.icon(
                      key: const ValueKey('back'),
                      onPressed: () => context.read<PricePreviewCubit>().returnFromGuests(),
                      icon: const Icon(Icons.arrow_back),
                      label: Text(context.wording.backToOwner),
                    ),
                    SizedBox(width: spacing.extraLarge),
                    Expanded(
                      child: LanguageChoices(
                        selected: state.language,
                        onSelected: (language) => context.read<PricePreviewCubit>().chooseLanguage(language),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: spacing.extraLarge),
                Expanded(child: SingleChildScrollView(child: _price(state))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _price(PricePreviewState state) => switch (state.preview) {
        PricePreview(quote: final quote?, settlement: final settlement?) =>
          ItemisedPrice(quote: quote, settlement: settlement, language: state.language),
        _ => const SizedBox.shrink(),
      };
}
