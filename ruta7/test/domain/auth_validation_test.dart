import 'package:flutter_test/flutter_test.dart';
import 'package:macara_movilidad/features/auth/domain/entities/app_user.dart';
import 'package:macara_movilidad/features/auth/domain/repositories/auth_repository.dart';
import 'package:macara_movilidad/features/auth/domain/usecases/get_current_profile_use_case.dart';
import 'package:macara_movilidad/features/auth/domain/usecases/send_phone_otp_use_case.dart';
import 'package:macara_movilidad/features/auth/domain/usecases/sign_in_with_email_otp_use_case.dart';
import 'package:macara_movilidad/features/auth/domain/usecases/sign_out_use_case.dart';
import 'package:macara_movilidad/features/auth/domain/usecases/sign_up_use_case.dart';
import 'package:macara_movilidad/features/auth/domain/usecases/verify_email_otp_use_case.dart';
import 'package:macara_movilidad/features/auth/domain/usecases/verify_phone_otp_use_case.dart';
import 'package:macara_movilidad/features/auth/presentation/providers/auth_controller.dart';

class _AuthRepositoryStub implements AuthRepository {
  bool configured = true;
  String? sentEmail;
  String? sentFirstName;
  UserRole? sentRole;
  Object? loginError;
  Object? signUpError;
  AppUser? emailVerifiedUser;
  int phoneOtpRequests = 0;

  @override
  bool get isConfigured => configured;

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
    if (loginError != null) throw loginError!;
  }

  @override
  Future<void> sendPhoneOtp(String phone) async {
    phoneOtpRequests++;
  }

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
    if (signUpError != null) throw signUpError!;
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<AppUser> verifyEmailOtp(String email, String token) async {
    final user = emailVerifiedUser;
    if (user == null) throw StateError('No test user configured.');
    return user;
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
      role: UserRole.driver,
    );

    expect(repository.sentEmail, 'ana@gmail.com');
    expect(repository.sentFirstName, 'Ana');
    expect(repository.sentRole, UserRole.driver);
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

  test('el login indica registrarse si el correo aún no tiene cuenta',
      () async {
    final repository = _AuthRepositoryStub()
      ..configured = false
      ..loginError = Exception('AuthApiException: otp_disabled');
    final controller = AuthController(
      repository: repository,
      signUp: SignUpUseCase(repository),
      sendLoginOtp: SignInWithEmailOtpUseCase(repository),
      verifyEmailOtp: VerifyEmailOtpUseCase(repository),
      sendPhoneOtp: SendPhoneOtpUseCase(repository),
      verifyPhoneOtp: VerifyPhoneOtpUseCase(repository),
      getCurrentProfile: GetCurrentProfileUseCase(repository),
      signOut: SignOutUseCase(repository),
    );

    await controller.sendLoginCode('nuevo@example.com');

    expect(
      controller.state.errorMessage,
      'No existe una cuenta con ese correo. Regístrate primero.',
    );
    controller.dispose();
  });

  test('el registro explica cuando Supabase no puede enviar el correo',
      () async {
    final repository = _AuthRepositoryStub()
      ..configured = false
      ..signUpError = Exception('Error sending confirmation email');
    final controller = AuthController(
      repository: repository,
      signUp: SignUpUseCase(repository),
      sendLoginOtp: SignInWithEmailOtpUseCase(repository),
      verifyEmailOtp: VerifyEmailOtpUseCase(repository),
      sendPhoneOtp: SendPhoneOtpUseCase(repository),
      verifyPhoneOtp: VerifyPhoneOtpUseCase(repository),
      getCurrentProfile: GetCurrentProfileUseCase(repository),
      signOut: SignOutUseCase(repository),
    );

    await controller.register(
      firstName: 'Ana',
      lastName: 'Pérez',
      email: 'ana@example.com',
      role: UserRole.customer,
    );

    expect(
      controller.state.errorMessage,
      'Supabase no pudo enviar el correo de confirmación. Revisa la configuración SMTP y la plantilla de correo.',
    );
    controller.dispose();
  });

  test('registrarse termina tras confirmar correo, sin pedir SMS', () async {
    const user = AppUser(
      id: 'user-id',
      firstName: 'Ana',
      lastName: 'Pérez',
      email: 'ana@example.com',
      role: UserRole.customer,
      phone: null,
      phoneVerified: false,
    );
    final repository = _AuthRepositoryStub()
      ..configured = false
      ..emailVerifiedUser = user;
    final controller = AuthController(
      repository: repository,
      signUp: SignUpUseCase(repository),
      sendLoginOtp: SignInWithEmailOtpUseCase(repository),
      verifyEmailOtp: VerifyEmailOtpUseCase(repository),
      sendPhoneOtp: SendPhoneOtpUseCase(repository),
      verifyPhoneOtp: VerifyPhoneOtpUseCase(repository),
      getCurrentProfile: GetCurrentProfileUseCase(repository),
      signOut: SignOutUseCase(repository),
    );

    await controller.register(
      firstName: 'Ana',
      lastName: 'Pérez',
      email: 'ana@example.com',
      role: UserRole.customer,
    );
    await controller.verifyEmailCode('123456');

    expect(controller.state.user, same(user));
    expect(controller.state.pendingFlow, isNull);
    expect(repository.phoneOtpRequests, 0);
    controller.dispose();
  });

  test('la verificación telefónica conserva la ruta de retorno del perfil',
      () async {
    const user = AppUser(
      id: 'user-id',
      firstName: 'Ana',
      lastName: 'Pérez',
      email: 'ana@example.com',
      role: UserRole.customer,
      phone: null,
      phoneVerified: false,
    );
    final repository = _AuthRepositoryStub()
      ..configured = false
      ..emailVerifiedUser = user;
    final controller = AuthController(
      repository: repository,
      signUp: SignUpUseCase(repository),
      sendLoginOtp: SignInWithEmailOtpUseCase(repository),
      verifyEmailOtp: VerifyEmailOtpUseCase(repository),
      sendPhoneOtp: SendPhoneOtpUseCase(repository),
      verifyPhoneOtp: VerifyPhoneOtpUseCase(repository),
      getCurrentProfile: GetCurrentProfileUseCase(repository),
      signOut: SignOutUseCase(repository),
    );

    await controller.register(
      firstName: 'Ana',
      lastName: 'Pérez',
      email: 'ana@example.com',
      role: UserRole.customer,
    );
    await controller.verifyEmailCode('123456');
    await controller.beginPhoneVerification(
      '+593987654321',
      returnLocation: '/settings',
    );

    expect(repository.phoneOtpRequests, 1);
    expect(controller.state.pendingFlow?.step, AuthOtpStep.phone);
    expect(controller.state.pendingFlow?.returnLocation, '/settings');
    controller.dispose();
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
