import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/dependencies.dart';
import 'core/l10n/generated/app_localizations.dart';
import 'core/l10n/guest_locales.dart';
import 'core/theme/app_theme.dart';
import 'features/price_preview/view/logic/price_preview_cubit.dart';
import 'features/price_preview/view/pages/price_preview_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'kAIosk',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      locale: ownerLocale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider(
        create: (_) => getIt<PricePreviewCubit>(),
        child: const PricePreviewPage(),
      ),
    );
  }
}
