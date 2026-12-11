import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/app_user.dart';
import '../models/profile_model.dart';
import 'auth_remote_data_source.dart';

class SupabaseAuthRemoteDataSource implements AuthRemoteDataSource {
  const SupabaseAuthRemoteDataSource(this._client);

  final SupabaseClient? _client;

  @override
  bool get isConfigured => _client != null;

  GoTrueClient get _auth =>
      _client?.auth ??
      (throw StateError(
        'Configura SUPABASE_URL y SUPABASE_PUBLISHABLE_KEY para usar autenticación.',
      ));

  SupabaseClient get _supabase =>
      _client ??
      (throw StateError(
        'Configura SUPABASE_URL y SUPABASE_PUBLISHABLE_KEY para usar autenticación.',
      ));

  @override
  Future<void> sendSignUpOtp({
    required String email,
    required String firstName,
    required String lastName,
    required UserRole role,
  }) {
    return _auth.signInWithOtp(
      email: email.trim().toLowerCase(),
      shouldCreateUser: true,
      data: {
        'first_name': firstName.trim(),
        'last_name': lastName.trim(),
        'role': role == UserRole.driver ? 'driver' : 'customer',
      },
    );
  }

  @override
  Future<void> sendLoginOtp(String email) {
    return _auth.signInWithOtp(
      email: email.trim().toLowerCase(),
      shouldCreateUser: false,
    );
  }

  @override
  Future<void> verifyEmailOtp(String email, String token) async {
    await _auth.verifyOTP(
      email: email.trim().toLowerCase(),
      token: token.trim(),
      type: OtpType.email,
    );
  }

  @override
  Future<void> sendPhoneOtp(String phone) async {
    if (_auth.currentSession == null) {
      throw const AuthException(
        'La sesión de correo no está activa. Inicia sesión nuevamente.',
      );
    }
    await _auth.updateUser(UserAttributes(phone: phone));
  }

  @override
  Future<void> verifyPhoneOtp(String phone, String token) async {
    await _auth.verifyOTP(
      phone: phone,
      token: token.trim(),
      type: OtpType.phoneChange,
    );
  }

  @override
  Future<void> resendEmailOtp(String email, {required bool isSignUp}) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (isSignUp) {
      await _auth.resend(
        email: normalizedEmail,
        type: OtpType.signup,
      );
      return;
    }
    await _auth.signInWithOtp(
      email: normalizedEmail,
      shouldCreateUser: false,
    );
  }

  @override
  Future<void> resendPhoneOtp(String phone) async {
    await _auth.resend(type: OtpType.phoneChange, phone: phone);
  }

  @override
  Future<AppUser?> getCurrentProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final response = await _supabase
        .from('profiles')
        .select(
          'id, first_name, last_name, phone, phone_verified, role, driver_approval_status',
        )
        .eq('id', user.id)
        .maybeSingle();

    if (response == null) {
      throw const AuthException(
        'No se encontró el perfil. Verifica que el trigger de profiles esté configurado.',
      );
    }
    return ProfileModel.fromJson(
      response,
      email: user.email ?? '',
    ).toEntity();
  }

  @override
  Stream<AppUser?> get authStateChanges {
    return _auth.onAuthStateChange.asyncMap((state) async {
      if (state.session == null) return null;
      return getCurrentProfile();
    });
  }

  @override
  Future<void> signOut() => _auth.signOut();
}
