import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/presentation/home_screen.dart';

/// All screen addresses in one place, so we never mistype a path.
abstract final class AppRoutes {
  static const home = '/';
}

/// The app's navigation map: which screen opens for which path.
/// New screens are added here as new GoRoute entries.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
    ],
  );
});
