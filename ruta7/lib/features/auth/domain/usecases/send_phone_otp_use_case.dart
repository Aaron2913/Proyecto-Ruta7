import '../repositories/auth_repository.dart';

class SendPhoneOtpUseCase {
  const SendPhoneOtpUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call(String phone) {
    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(phone)) {
      throw ArgumentError('El número de celular no tiene formato válido.');
    }
    return _repository.sendPhoneOtp(phone);
  }
}
