import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

import '../../app/app_providers.dart';
import '../../features/auth/domain/entities/app_user.dart';
import '../../features/auth/presentation/providers/auth_controller.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/client_home/presentation/pages/client_home_page.dart';
import '../../features/driver/presentation/pages/driver_home_page.dart';
import '../../features/ride_request/presentation/pages/vehicle_selection_page.dart';
import '../../features/ride_request/presentation/pages/request_search_page.dart';
import '../../features/tracking/presentation/pages/tracking_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: _AuthRefreshListenable(ref),
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final location = state.matchedLocation;
      final publicRoutes = {'/splash', '/login', '/register'};
      final isPublic = publicRoutes.contains(location);

      if (!auth.isAuthenticated && !isPublic) return '/login';
      if (auth.isAuthenticated && isPublic && location != '/splash') {
        return auth.user!.role == UserRole.driver
            ? '/driver/home'
            : '/client/home';
      }

      if (auth.isAuthenticated && auth.user!.role == UserRole.customer) {
        if (location.startsWith('/driver')) return '/client/home';
      }
      if (auth.isAuthenticated && auth.user!.role == UserRole.driver) {
        if (location.startsWith('/client') ||
            location.startsWith('/ride')) {
          return '/driver/home';
        }
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/client/home',
        builder: (context, state) => const ClientHomePage(),
      ),
      GoRoute(
        path: '/ride/select',
        builder: (context, state) => const VehicleSelectionPage(),
      ),
      GoRoute(
        path: '/ride/searching',
        builder: (context, state) => const RequestSearchPage(),
      ),
      GoRoute(
        path: '/ride/tracking',
        builder: (context, state) => const TrackingPage(),
      ),
      GoRoute(
        path: '/driver/home',
        builder: (context, state) => const DriverHomePage(),
      ),
    ],
  );
});

class _AuthRefreshListenable extends ChangeNotifier {
  _AuthRefreshListenable(Ref ref) {
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      notifyListeners();
    });
  }
}
