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
import '../../features/profile/presentation/pages/settings_page.dart';
import '../../features/auth/presentation/pages/email_otp_page.dart';
import '../../features/auth/presentation/pages/phone_otp_page.dart';
import '../../features/auth/presentation/pages/pending_approval_page.dart';
import '../../features/auth/presentation/pages/unsupported_account_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authRefresh = _AuthRefreshListenable(ref);
  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: authRefresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final location = state.matchedLocation;
      if (!auth.isInitialized) {
        return location == '/splash' ? null : '/splash';
      }

      if (!auth.isAuthenticated) {
        const publicRoutes = {
          '/splash',
          '/login',
          '/register',
          '/auth/email-otp',
        };
        if (location == '/splash') return '/login';
        return publicRoutes.contains(location) ? null : '/login';
      }

      final user = auth.user!;
      if (user.role == UserRole.admin) {
        return location == '/auth/unavailable' ? null : '/auth/unavailable';
      }
      final flow = auth.pendingFlow;
      if (flow?.step == AuthOtpStep.email && location == '/auth/email-otp') {
        return null;
      }
      if (!user.phoneVerified) {
        return location == '/auth/phone-otp' ? null : '/auth/phone-otp';
      }
      if (location == '/splash' ||
          location == '/login' ||
          location == '/register' ||
          location == '/auth/email-otp' ||
          location == '/auth/phone-otp') {
        if (user.role == UserRole.driver &&
            user.driverApprovalStatus != DriverApprovalStatus.approved) {
          return '/driver/approval';
        }
        return user.role == UserRole.driver ? '/driver/home' : '/client/home';
      }
      if (user.role == UserRole.driver &&
          user.driverApprovalStatus != DriverApprovalStatus.approved) {
        return location == '/driver/approval' ? null : '/driver/approval';
      }
      if (user.role == UserRole.driver &&
          (location.startsWith('/client') || location.startsWith('/ride'))) {
        return '/driver/home';
      }
      if (user.role == UserRole.customer &&
          (location.startsWith('/driver') || location.startsWith('/ride'))) {
        return '/client/home';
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
        path: '/auth/email-otp',
        builder: (context, state) => const EmailOtpPage(),
      ),
      GoRoute(
        path: '/auth/phone-otp',
        builder: (context, state) => const PhoneOtpPage(),
      ),
      GoRoute(
        path: '/driver/approval',
        builder: (context, state) => const PendingApprovalPage(),
      ),
      GoRoute(
        path: '/auth/unavailable',
        builder: (context, state) => const UnsupportedAccountPage(),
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
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsPage(),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    authRefresh.dispose();
  });
  return router;
});

class _AuthRefreshListenable extends ChangeNotifier {
  _AuthRefreshListenable(Ref ref) {
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      notifyListeners();
    });
  }
}
