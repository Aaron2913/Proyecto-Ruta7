import '../repositories/auth_repository.dart';

class SignInWithEmailOtpUseCase {
  const SignInWithEmailOtpUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call(String email) {
    final normalized = email.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(normalized)) {
      throw ArgumentError('Ingresa un correo electrónico válido.');
    }
    return _repository.sendLoginOtp(normalized);
  }
}
