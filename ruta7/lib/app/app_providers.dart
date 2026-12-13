import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show Supabase, SupabaseClient;

import 'app_config.dart';
import '../features/auth/data/datasources/auth_remote_data_source.dart';
import '../features/auth/data/datasources/supabase_auth_remote_data_source.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/presentation/providers/auth_controller.dart';
import '../features/auth/domain/usecases/get_current_profile_use_case.dart';
import '../features/auth/domain/usecases/send_phone_otp_use_case.dart';
import '../features/auth/domain/usecases/sign_in_with_email_otp_use_case.dart';
import '../features/auth/domain/usecases/sign_out_use_case.dart';
import '../features/auth/domain/usecases/sign_up_use_case.dart';
import '../features/auth/domain/usecases/verify_email_otp_use_case.dart';
import '../features/auth/domain/usecases/verify_phone_otp_use_case.dart';
import '../features/ride_request/data/datasources/ride_remote_data_source.dart';
import '../features/ride_request/data/datasources/supabase_ride_remote_data_source.dart';
import '../features/ride_request/data/datasources/unsupported_ride_data_source.dart';
import '../features/ride_request/data/repositories/ride_repository_impl.dart';
import '../features/ride_request/domain/repositories/ride_repository.dart';
import '../features/ride_request/domain/usecases/request_ride_use_case.dart';
import '../features/ride_request/domain/usecases/cancel_ride_use_case.dart';
import '../features/ride_request/domain/usecases/accept_ride_use_case.dart';
import '../features/ride_request/domain/usecases/update_ride_status_use_case.dart';
import '../features/ride_request/domain/usecases/watch_ride_use_case.dart';
import '../features/ride_request/domain/usecases/watch_searching_rides_use_case.dart';
import '../features/notifications/data/datasources/notification_remote_data_source.dart';
import '../features/notifications/data/datasources/supabase_notification_remote_data_source.dart';
import '../features/notifications/data/datasources/unsupported_notification_remote_data_source.dart';
import '../features/notifications/data/repositories/notification_repository_impl.dart';
import '../features/notifications/domain/repositories/notification_repository.dart';

final supabaseClientProvider = Provider<SupabaseClient?>(
  (ref) => AppConfig.usesSupabase ? Supabase.instance.client : null,
);

final authDataSourceProvider = Provider<AuthRemoteDataSource>(
  (ref) => SupabaseAuthRemoteDataSource(ref.watch(supabaseClientProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(ref.watch(authDataSourceProvider)),
);

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) {
    final repository = ref.watch(authRepositoryProvider);
    return AuthController(
      repository: repository,
      signUp: SignUpUseCase(repository),
      sendLoginOtp: SignInWithEmailOtpUseCase(repository),
      verifyEmailOtp: VerifyEmailOtpUseCase(repository),
      sendPhoneOtp: SendPhoneOtpUseCase(repository),
      verifyPhoneOtp: VerifyPhoneOtpUseCase(repository),
      getCurrentProfile: GetCurrentProfileUseCase(repository),
      signOut: SignOutUseCase(repository),
    );
  },
);

final rideDataSourceProvider = Provider<RideRemoteDataSource>(
  (ref) {
    if (!AppConfig.usesSupabase) {
      return const UnsupportedRideDataSource();
    }
    return SupabaseRideRemoteDataSource(ref.watch(supabaseClientProvider)!);
  },
);

final rideRepositoryProvider = Provider<RideRepository>(
  (ref) => RideRepositoryImpl(ref.watch(rideDataSourceProvider)),
);

final requestRideUseCaseProvider = Provider<RequestRideUseCase>(
  (ref) => RequestRideUseCase(ref.watch(rideRepositoryProvider)),
);
final cancelRideUseCaseProvider = Provider<CancelRideUseCase>(
  (ref) => CancelRideUseCase(ref.watch(rideRepositoryProvider)),
);
final acceptRideUseCaseProvider = Provider<AcceptRideUseCase>(
  (ref) => AcceptRideUseCase(ref.watch(rideRepositoryProvider)),
);
final updateRideStatusUseCaseProvider = Provider<UpdateRideStatusUseCase>(
  (ref) => UpdateRideStatusUseCase(ref.watch(rideRepositoryProvider)),
);
final watchRideUseCaseProvider = Provider<WatchRideUseCase>(
  (ref) => WatchRideUseCase(ref.watch(rideRepositoryProvider)),
);
final watchSearchingRidesUseCaseProvider =
    Provider<WatchSearchingRidesUseCase>(
  (ref) => WatchSearchingRidesUseCase(ref.watch(rideRepositoryProvider)),
);

final notificationDataSourceProvider =
    Provider<NotificationRemoteDataSource>((ref) {
  if (!AppConfig.usesSupabase) {
    return const UnsupportedNotificationRemoteDataSource();
  }
  return SupabaseNotificationRemoteDataSource(
    ref.watch(supabaseClientProvider)!,
  );
});

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepositoryImpl(ref.watch(notificationDataSourceProvider)),
);
