import '../entities/admin_account.dart';

abstract interface class AdminAuthRepository {
  Future<bool> hasAdminAccount();
  Future<AdminAccount?> getCurrentAccount();
  Future<AdminAccount> createAdminAccount({
    required String fullName,
    required String email,
    required String password,
  });
  Future<AdminAccount> signIn({
    required String email,
    required String password,
  });
  Future<void> signOut();
}
