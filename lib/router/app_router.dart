import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/weather_bundle.dart';
import '../providers/app_providers.dart';
import '../screens/details_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../services/auth_repository.dart';

/// Route paths and names in one place.
class AppRoutes {
  const AppRoutes._();

  static const String login = '/login';
  static const String home = '/home';
  static const String details = 'details';
  static const String favorites = '/favorites';

  static const String loginName = 'login';
  static const String homeName = 'home';
  static const String detailsName = 'details';
  static const String favoritesName = 'favorites';
}

/// The app router. The `redirect` callback is the route guard: it runs before
/// every navigation and sends a signed-out user to the login screen, and a
/// signed-in user away from it.
final Provider<GoRouter> routerProvider = Provider<GoRouter>((Ref ref) {
  final AuthRepository authRepository = ref.watch(authRepositoryProvider);

  final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    // When the login state changes, go_router re-runs `redirect`.
    refreshListenable: authRepository.loggedIn,
    redirect: (BuildContext context, GoRouterState state) {
      final bool isLoggedIn = authRepository.isLoggedIn;
      final bool goingToLogin = state.matchedLocation == AppRoutes.login;

      if (!isLoggedIn && !goingToLogin) {
        return AppRoutes.login;
      }
      if (isLoggedIn && goingToLogin) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        builder: (BuildContext context, GoRouterState state) =>
            const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: AppRoutes.homeName,
        builder: (BuildContext context, GoRouterState state) =>
            const HomeScreen(),
        routes: <RouteBase>[
          GoRoute(
            path: AppRoutes.details,
            name: AppRoutes.detailsName,
            builder: (BuildContext context, GoRouterState state) {
              // The weather is passed from the home screen as `extra`.
              final WeatherBundle? bundle = state.extra as WeatherBundle?;
              return DetailsScreen(bundle: bundle);
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.favorites,
        name: AppRoutes.favoritesName,
        builder: (BuildContext context, GoRouterState state) =>
            const FavoritesScreen(),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
