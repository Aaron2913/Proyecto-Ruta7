import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

import '../../core/widgets/app_page_transition.dart';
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
      if (flow?.step == AuthOtpStep.phone && location == '/auth/phone-otp') {
        return null;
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
        return location == '/driver/approval' || location == '/settings'
            ? null
            : '/driver/approval';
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
        pageBuilder: (context, state) =>
            AppPageTransition.build(context, state, const SplashPage()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) =>
            AppPageTransition.build(context, state, const LoginPage()),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (context, state) =>
            AppPageTransition.build(context, state, const RegisterPage()),
      ),
      GoRoute(
        path: '/auth/email-otp',
        pageBuilder: (context, state) =>
            AppPageTransition.build(context, state, const EmailOtpPage()),
      ),
      GoRoute(
        path: '/auth/phone-otp',
        pageBuilder: (context, state) =>
            AppPageTransition.build(context, state, const PhoneOtpPage()),
      ),
      GoRoute(
        path: '/driver/approval',
        pageBuilder: (context, state) =>
            AppPageTransition.build(context, state, const PendingApprovalPage()),
      ),
      GoRoute(
        path: '/auth/unavailable',
        pageBuilder: (context, state) =>
            AppPageTransition.build(context, state, const UnsupportedAccountPage()),
      ),
      GoRoute(
        path: '/client/home',
        pageBuilder: (context, state) =>
            AppPageTransition.build(context, state, const ClientHomePage()),
      ),
      GoRoute(
        path: '/ride/select',
        pageBuilder: (context, state) => AppPageTransition.build(
          context,
          state,
          VehicleSelectionPage(
            initialDestination:
                state.extra is String ? state.extra as String : null,
          ),
        ),
      ),
      GoRoute(
        path: '/ride/searching/:rideId',
        pageBuilder: (context, state) => AppPageTransition.build(
          context,
          state,
          RequestSearchPage(
            rideId: state.pathParameters['rideId']!,
          ),
        ),
      ),
      GoRoute(
        path: '/ride/tracking/:rideId',
        pageBuilder: (context, state) => AppPageTransition.build(
          context,
          state,
          TrackingPage(
            rideId: state.pathParameters['rideId']!,
          ),
        ),
      ),
      GoRoute(
        path: '/ride/searching',
        redirect: (context, state) => '/client/home',
      ),
      GoRoute(
        path: '/ride/tracking',
        redirect: (context, state) => '/client/home',
      ),
      GoRoute(
        path: '/driver/home',
        pageBuilder: (context, state) =>
            AppPageTransition.build(context, state, const DriverHomePage()),
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) =>
            AppPageTransition.build(context, state, const SettingsPage()),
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
