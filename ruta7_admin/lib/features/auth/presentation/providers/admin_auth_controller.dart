import 'package:flutter/foundation.dart';

import '../../domain/entities/admin_account.dart';
import '../../domain/repositories/admin_auth_repository.dart';

class AdminAuthController extends ChangeNotifier {
  AdminAuthController({required AdminAuthRepository repository})
    : _repository = repository;

  final AdminAuthRepository _repository;

  bool isLoading = true;
  bool hasAdminAccount = false;
  AdminAccount? account;
  String? error;

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      hasAdminAccount = await _repository.hasAdminAccount();
      account = await _repository.getCurrentAccount();
    } catch (_) {
      error = 'No se pudo iniciar el acceso administrativo.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createAccount({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      account = await _repository.createAdminAccount(
        fullName: fullName,
        email: email,
        password: password,
      );
      hasAdminAccount = true;
      error = null;
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    try {
      account = await _repository.signIn(email: email, password: password);
      error = null;
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    try {
      await _repository.signOut();
      account = null;
      error = null;
    } catch (_) {
      error = 'No se pudo cerrar la sesión.';
    }
    notifyListeners();
  }
}
