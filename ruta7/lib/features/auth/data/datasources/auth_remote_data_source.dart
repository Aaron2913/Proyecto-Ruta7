import '../../domain/entities/app_user.dart';

abstract interface class AuthRemoteDataSource {
  bool get isConfigured;
  Future<void> sendSignUpOtp({
    required String email,
    required String firstName,
    required String lastName,
    required UserRole role,
  });
  Future<void> sendLoginOtp(String email);
  Future<void> verifyEmailOtp(String email, String token);
  Future<void> sendPhoneOtp(String phone);
  Future<void> verifyPhoneOtp(String phone, String token);
  Future<void> resendEmailOtp(String email, {required bool isSignUp});
  Future<void> resendPhoneOtp(String phone);
  Future<AppUser?> getCurrentProfile();
  Stream<AppUser?> get authStateChanges;
  Future<void> signOut();
}
