import '../../domain/entities/app_user.dart';

/// Contrato para autenticación remota.
/// Se conectará a Supabase Auth en la fase de backend.
abstract interface class AuthRemoteDataSource {
  Future<AppUser> signIn({
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<AppUser> getCurrentUser();
}
