import 'package:kaiosk/core/di/dependencies.dart';
import 'package:kaiosk/core/l10n/generated/app_localizations.dart';
import 'package:kaiosk/core/l10n/guest_locales.dart';
import 'package:kaiosk/core/router/app_router.dart';
import 'package:kaiosk/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'kAIosk',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      locale: ownerLocale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: appRouter,
    );
  }
}
