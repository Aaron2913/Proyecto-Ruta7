import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class SendEmailOtpUseCase {
  const SendEmailOtpUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call({
    required String email,
    required String firstName,
    required String lastName,
    required UserRole role,
  }) {
    final normalized = email.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(normalized)) {
      throw ArgumentError('Ingresa un correo electrónico válido.');
    }
    if (firstName.trim().isEmpty || lastName.trim().isEmpty) {
      throw ArgumentError('Ingresa tu nombre y apellido.');
    }
    if (role == UserRole.admin) {
      throw ArgumentError('El tipo de cuenta seleccionado no es válido.');
    }
    return _repository.sendSignUpOtp(
      email: normalized,
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      role: role,
    );
  }
}
