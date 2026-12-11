import 'package:flutter_test/flutter_test.dart';
import 'package:macara_movilidad/features/auth/domain/entities/app_user.dart';
import 'package:macara_movilidad/features/auth/domain/repositories/auth_repository.dart';
import 'package:macara_movilidad/features/auth/domain/usecases/sign_in_use_case.dart';

class _AuthRepositoryStub implements AuthRepository {
  AppUser? result;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    return result ?? const AppUser(
      id: '1',
      fullName: 'Cliente',
      email: 'cliente@macara.app',
      role: UserRole.customer,
    );
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<AppUser> getCurrentUser() async => const AppUser(
        id: '1',
        fullName: 'Cliente',
        email: 'cliente@macara.app',
        role: UserRole.customer,
      );
}

void main() {
  test('SignInUseCase rechaza correo inválido', () {
    final useCase = SignInUseCase(_AuthRepositoryStub());

    expect(
      () => useCase(email: 'correo', password: '12345678'),
      throwsArgumentError,
    );
  });

  test('SignInUseCase rechaza contraseña corta', () {
    final useCase = SignInUseCase(_AuthRepositoryStub());

    expect(
      () => useCase(email: 'cliente@macara.app', password: '123'),
      throwsArgumentError,
    );
  });

  test('SignInUseCase acepta datos válidos', () async {
    final useCase = SignInUseCase(_AuthRepositoryStub());

    final user = await useCase(
      email: 'cliente@macara.app',
      password: '12345678',
    );

    expect(user.role, UserRole.customer);
  });
}
