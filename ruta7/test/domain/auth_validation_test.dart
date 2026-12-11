import 'package:flutter_test/flutter_test.dart';
import 'package:macara_movilidad/features/auth/domain/entities/app_user.dart';
import 'package:macara_movilidad/features/auth/domain/repositories/auth_repository.dart';
import 'package:macara_movilidad/features/auth/domain/usecases/sign_in_with_email_otp_use_case.dart';
import 'package:macara_movilidad/features/auth/domain/usecases/sign_up_use_case.dart';
import 'package:macara_movilidad/features/auth/domain/usecases/verify_email_otp_use_case.dart';
import 'package:macara_movilidad/features/auth/domain/usecases/verify_phone_otp_use_case.dart';

class _AuthRepositoryStub implements AuthRepository {
  String? sentEmail;
  String? sentFirstName;
  UserRole? sentRole;

  @override
  bool get isConfigured => true;

  @override
  Stream<AppUser?> get authStateChanges => const Stream.empty();

  @override
  Future<AppUser?> getCurrentProfile() async => null;

  @override
  Future<void> resendEmailOtp(String email, {required bool isSignUp}) async {}

  @override
  Future<void> resendPhoneOtp(String phone) async {}

  @override
  Future<void> sendLoginOtp(String email) async {
    sentEmail = email;
  }

  @override
  Future<void> sendPhoneOtp(String phone) async {}

  @override
  Future<void> sendSignUpOtp({
    required String email,
    required String firstName,
    required String lastName,
    required UserRole role,
  }) async {
    sentEmail = email;
    sentFirstName = firstName;
    sentRole = role;
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<AppUser> verifyEmailOtp(String email, String token) {
    throw UnimplementedError();
  }

  @override
  Future<AppUser> verifyPhoneOtp(String phone, String token) {
    throw UnimplementedError();
  }
}

void main() {
  test('SignUpUseCase normaliza correo y conserva rol seleccionado', () async {
    final repository = _AuthRepositoryStub();
    final useCase = SignUpUseCase(repository);

    await useCase(
      firstName: 'Ana',
      lastName: 'Pérez',
      email: '  ANA@GMAIL.COM ',
      phone: '+593987654321',
      role: UserRole.driver,
    );

    expect(repository.sentEmail, 'ana@gmail.com');
    expect(repository.sentFirstName, 'Ana');
    expect(repository.sentRole, UserRole.driver);
  });

  test('SignUpUseCase rechaza teléfono que no sea E.164', () {
    final useCase = SignUpUseCase(_AuthRepositoryStub());

    expect(
      () => useCase(
        firstName: 'Ana',
        lastName: 'Pérez',
        email: 'ana@example.com',
        phone: '0987654321',
        role: UserRole.customer,
      ),
      throwsArgumentError,
    );
  });

  test('SignInWithEmailOtpUseCase normaliza y envía el correo', () async {
    final repository = _AuthRepositoryStub();
    final useCase = SignInWithEmailOtpUseCase(repository);

    await useCase('  CLIENTE@GMAIL.COM ');

    expect(repository.sentEmail, 'cliente@gmail.com');
  });

  test('SignInWithEmailOtpUseCase rechaza correo inválido', () {
    final useCase = SignInWithEmailOtpUseCase(_AuthRepositoryStub());

    expect(() => useCase('correo-invalido'), throwsArgumentError);
  });

  test('los casos de uso OTP exigen seis dígitos', () {
    final repository = _AuthRepositoryStub();
    final verifyEmail = VerifyEmailOtpUseCase(repository);
    final verifyPhone = VerifyPhoneOtpUseCase(repository);

    expect(
      () => verifyEmail(email: 'a@gmail.com', token: '123'),
      throwsArgumentError,
    );
    expect(
      () => verifyPhone(phone: '+593987654321', token: '1234567'),
      throwsArgumentError,
    );
  });
}
