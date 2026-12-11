abstract interface class AuthService {
  Future<String?> getCurrentUserId();
  Future<void> signOut();
}
