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
    required UserRole role,
  }) {
    return SendEmailOtpUseCase(_repository).call(
      email: email,
      firstName: firstName,
      lastName: lastName,
      role: role,
    );
  }
}
