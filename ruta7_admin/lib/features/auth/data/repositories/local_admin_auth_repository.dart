import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/admin_account.dart';
import '../../domain/repositories/admin_auth_repository.dart';

class LocalAdminAuthRepository implements AdminAuthRepository {
  LocalAdminAuthRepository({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  static const _accountKey = 'ruta7_admin_account';
  static const _passwordKey = 'ruta7_admin_password';
  static const _saltKey = 'ruta7_admin_salt';
  static const _sessionKey = 'ruta7_admin_session';

  @override
  Future<bool> hasAdminAccount() async {
    return await _preferences.getString(_accountKey) != null;
  }

  @override
  Future<AdminAccount?> getCurrentAccount() async {
    final session = await _preferences.getString(_sessionKey);
    if (session == null) return null;
    final account = await _preferences.getString(_accountKey);
    if (account == null) return null;
    final decoded = jsonDecode(account) as Map<String, dynamic>;
    final current = AdminAccount.fromJson(decoded);
    return session == current.id ? current : null;
  }

  @override
  Future<AdminAccount> createAdminAccount({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (await hasAdminAccount()) {
      throw AdminAuthException('Ya existe una cuenta administrativa.');
    }
    final normalizedEmail = email.trim().toLowerCase();
    final salt = _createSalt();
    final account = AdminAccount(
      id: 'admin-${DateTime.now().microsecondsSinceEpoch}',
      fullName: fullName.trim(),
      email: normalizedEmail,
    );
    await _preferences.setString(_accountKey, jsonEncode(account.toJson()));
    await _preferences.setString(_saltKey, salt);
    await _preferences.setString(_passwordKey, _hashPassword(password, salt));
    await _preferences.setString(_sessionKey, account.id);
    return account;
  }

  @override
  Future<AdminAccount> signIn({
    required String email,
    required String password,
  }) async {
    final accountJson = await _preferences.getString(_accountKey);
    final salt = await _preferences.getString(_saltKey);
    final storedHash = await _preferences.getString(_passwordKey);
    if (accountJson == null || salt == null || storedHash == null) {
      throw AdminAuthException('No existe una cuenta administrativa.');
    }
    final account = AdminAccount.fromJson(
      jsonDecode(accountJson) as Map<String, dynamic>,
    );
    if (account.email != email.trim().toLowerCase()) {
      throw AdminAuthException('Correo o contraseña incorrectos.');
    }
    if (_hashPassword(password, salt) != storedHash) {
      throw AdminAuthException('Correo o contraseña incorrectos.');
    }
    await _preferences.setString(_sessionKey, account.id);
    return account;
  }

  @override
  Future<void> signOut() async {
    await _preferences.remove(_sessionKey);
  }

  String _createSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64Url.encode(bytes);
  }

  String _hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt:$password');
    return sha256.convert(bytes).toString();
  }
}

class AdminAuthException implements Exception {
  const AdminAuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
