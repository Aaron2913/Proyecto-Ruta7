import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class VerifyEmailOtpUseCase {
  const VerifyEmailOtpUseCase(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({required String email, required String token}) {
    if (token.trim().length != 6) {
      throw ArgumentError('El código debe tener seis dígitos.');
    }
    return _repository.verifyEmailOtp(email, token.trim());
  }
}
