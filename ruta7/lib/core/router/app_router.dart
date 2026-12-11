import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/client_home/presentation/pages/client_home_page.dart';
import '../../features/driver/presentation/pages/driver_home_page.dart';
import '../../features/ride_request/presentation/pages/vehicle_selection_page.dart';
import '../../features/ride_request/presentation/pages/request_search_page.dart';
import '../../features/tracking/presentation/pages/tracking_page.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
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
