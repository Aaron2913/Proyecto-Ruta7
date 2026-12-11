import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remoteDataSource);

  final AuthRemoteDataSource _remoteDataSource;

  @override
  bool get isConfigured => _remoteDataSource.isConfigured;

  @override
  Future<void> sendSignUpOtp({
    required String email,
    required String firstName,
    required String lastName,
    required UserRole role,
  }) =>
      _remoteDataSource.sendSignUpOtp(
        email: email,
        firstName: firstName,
        lastName: lastName,
        role: role,
      );

  @override
  Future<void> sendLoginOtp(String email) =>
      _remoteDataSource.sendLoginOtp(email);

  @override
  Future<AppUser> verifyEmailOtp(String email, String token) async {
    await _remoteDataSource.verifyEmailOtp(email, token);
    final user = await _remoteDataSource.getCurrentProfile();
    if (user == null) {
      throw StateError('No se encontró el perfil creado por el trigger.');
    }
    return user;
  }

  @override
  Future<void> sendPhoneOtp(String phone) =>
      _remoteDataSource.sendPhoneOtp(phone);

  @override
  Future<AppUser> verifyPhoneOtp(String phone, String token) async {
    await _remoteDataSource.verifyPhoneOtp(phone, token);
    final user = await _remoteDataSource.getCurrentProfile();
    if (user == null) {
      throw StateError('No se encontró el perfil del usuario.');
    }
    if (!user.phoneVerified) {
      throw StateError('El perfil aún no registra el teléfono verificado.');
    }
    return user;
  }

  @override
  Future<void> resendEmailOtp(String email, {required bool isSignUp}) =>
      _remoteDataSource.resendEmailOtp(email, isSignUp: isSignUp);

  @override
  Future<void> resendPhoneOtp(String phone) =>
      _remoteDataSource.resendPhoneOtp(phone);

  @override
  Future<AppUser?> getCurrentProfile() => _remoteDataSource.getCurrentProfile();

  @override
  Stream<AppUser?> get authStateChanges => _remoteDataSource.authStateChanges;

  @override
  Future<void> signOut() => _remoteDataSource.signOut();
}
