import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';
import 'send_email_otp_use_case.dart';

class SignUpUseCase {
  const SignUpUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required UserRole role,
  }) {
    if (!_isValidE164(phone)) {
      throw ArgumentError('Ingresa un número de celular válido.');
    }
    return SendEmailOtpUseCase(_repository).call(
      email: email,
      firstName: firstName,
      lastName: lastName,
      role: role,
    );
  }

  bool _isValidE164(String phone) =>
      RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(phone);
}
