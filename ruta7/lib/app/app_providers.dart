import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/data/datasources/auth_remote_data_source.dart';
import '../features/auth/data/datasources/mock_auth_data_source.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/presentation/providers/auth_controller.dart';
import '../features/ride_request/data/datasources/mock_ride_data_source.dart';
import '../features/ride_request/data/datasources/ride_remote_data_source.dart';
import '../features/ride_request/data/repositories/ride_repository_impl.dart';
import '../features/ride_request/domain/repositories/ride_repository.dart';

final authDataSourceProvider = Provider<AuthRemoteDataSource>(
  (ref) => const MockAuthDataSource(),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(ref.watch(authDataSourceProvider)),
);

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref.watch(authRepositoryProvider)),
);

final rideDataSourceProvider = Provider<RideRemoteDataSource>(
  (ref) => const MockRideDataSource(),
);

final rideRepositoryProvider = Provider<RideRepository>(
  (ref) => RideRepositoryImpl(ref.watch(rideDataSourceProvider)),
);
