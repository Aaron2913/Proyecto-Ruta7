import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class VerifyPhoneOtpUseCase {
  const VerifyPhoneOtpUseCase(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({required String phone, required String token}) {
    if (token.trim().length != 6) {
      throw ArgumentError('El código debe tener seis dígitos.');
    }
    return _repository.verifyPhoneOtp(phone, token.trim());
  }
}
