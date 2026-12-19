import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kaiosk/core/di/dependencies.dart';
import 'package:kaiosk/features/price_preview/view/logic/price_preview_cubit.dart';
import 'package:kaiosk/features/price_preview/view/pages/price_preview_page.dart';
import 'package:material_ui/material_ui.dart';

part 'app_router.g.dart';

@TypedGoRoute<PricePreviewRoute>(path: '/')
class PricePreviewRoute extends GoRouteData with $PricePreviewRoute {
  const PricePreviewRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
        create: (_) => getIt<PricePreviewCubit>(),
        child: const PricePreviewPage(),
      );
}

final appRouter = GoRouter(routes: $appRoutes);
