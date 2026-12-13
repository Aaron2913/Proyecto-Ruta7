import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/get_current_profile_use_case.dart';
import '../../domain/usecases/send_phone_otp_use_case.dart';
import '../../domain/usecases/sign_in_with_email_otp_use_case.dart';
import '../../domain/usecases/sign_out_use_case.dart';
import '../../domain/usecases/sign_up_use_case.dart';
import '../../domain/usecases/verify_email_otp_use_case.dart';
import '../../domain/usecases/verify_phone_otp_use_case.dart';

enum AuthOtpStep { email, phone }

class PendingAuthFlow {
  const PendingAuthFlow({
    required this.email,
    required this.isSignUp,
    this.firstName,
    this.lastName,
    this.phone,
    this.role,
    this.step = AuthOtpStep.email,
    this.returnLocation,
  });

  final String email;
  final bool isSignUp;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final UserRole? role;
  final AuthOtpStep step;
  final String? returnLocation;

  PendingAuthFlow copyWith({
    String? phone,
    AuthOtpStep? step,
    String? returnLocation,
  }) {
    return PendingAuthFlow(
      email: email,
      isSignUp: isSignUp,
      firstName: firstName,
      lastName: lastName,
      phone: phone ?? this.phone,
      role: role,
      step: step ?? this.step,
      returnLocation: returnLocation ?? this.returnLocation,
    );
  }
}

class AuthState {
  const AuthState({
    this.user,
    this.pendingFlow,
    this.isLoading = false,
    this.isInitialized = false,
    this.errorMessage,
  });

  final AppUser? user;
  final PendingAuthFlow? pendingFlow;
  final bool isLoading;
  final bool isInitialized;
  final String? errorMessage;

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    AppUser? user,
    bool clearUser = false,
    PendingAuthFlow? pendingFlow,
    bool clearPendingFlow = false,
    bool? isLoading,
    bool? isInitialized,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : user ?? this.user,
      pendingFlow: clearPendingFlow ? null : pendingFlow ?? this.pendingFlow,
      isLoading: isLoading ?? this.isLoading,
      isInitialized: isInitialized ?? this.isInitialized,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  AuthController({
    required AuthRepository repository,
    required SignUpUseCase signUp,
    required SignInWithEmailOtpUseCase sendLoginOtp,
    required VerifyEmailOtpUseCase verifyEmailOtp,
    required SendPhoneOtpUseCase sendPhoneOtp,
    required VerifyPhoneOtpUseCase verifyPhoneOtp,
    required GetCurrentProfileUseCase getCurrentProfile,
    required SignOutUseCase signOut,
  })  : _repository = repository,
        _signUp = signUp,
        _sendLoginOtp = sendLoginOtp,
        _verifyEmailOtp = verifyEmailOtp,
        _sendPhoneOtp = sendPhoneOtp,
        _verifyPhoneOtp = verifyPhoneOtp,
        _getCurrentProfile = getCurrentProfile,
        _signOut = signOut,
        super(const AuthState(isLoading: true)) {
    _initialize();
  }

  final AuthRepository _repository;
  final SignUpUseCase _signUp;
  final SignInWithEmailOtpUseCase _sendLoginOtp;
  final VerifyEmailOtpUseCase _verifyEmailOtp;
  final SendPhoneOtpUseCase _sendPhoneOtp;
  final VerifyPhoneOtpUseCase _verifyPhoneOtp;
  final GetCurrentProfileUseCase _getCurrentProfile;
  final SignOutUseCase _signOut;
  StreamSubscription<AppUser?>? _subscription;

  Future<void> _initialize() async {
    if (!_repository.isConfigured) {
      state = const AuthState(
        isInitialized: true,
        errorMessage:
            'Configura SUPABASE_URL y SUPABASE_PUBLISHABLE_KEY para continuar.',
      );
      return;
    }

    _subscription = _repository.authStateChanges.listen(
      (user) {
        state = state.copyWith(
          user: user,
          clearUser: user == null,
          isLoading: false,
          isInitialized: true,
          clearError: true,
        );
      },
      onError: (Object error) {
        state = state.copyWith(
          isLoading: false,
          isInitialized: true,
          errorMessage: _messageFor(error),
        );
      },
    );

    try {
      final user = await _getCurrentProfile();
      state = state.copyWith(
        user: user,
        clearUser: user == null,
        isLoading: false,
        isInitialized: true,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        isInitialized: true,
        errorMessage: _messageFor(error),
      );
    }
  }

  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required UserRole role,
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearPendingFlow: true,
    );
    try {
      await _signUp(
        firstName: firstName,
        lastName: lastName,
        email: email,
        role: role,
      );
      state = state.copyWith(
        isLoading: false,
        pendingFlow: PendingAuthFlow(
          email: email.trim().toLowerCase(),
          firstName: firstName.trim(),
          lastName: lastName.trim(),
          role: role,
          isSignUp: true,
        ),
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFor(error),
      );
    }
  }

  Future<void> sendLoginCode(String email) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearPendingFlow: true,
    );
    try {
      await _sendLoginOtp(email);
      state = state.copyWith(
        isLoading: false,
        pendingFlow: PendingAuthFlow(
          email: email.trim().toLowerCase(),
          isSignUp: false,
        ),
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _loginMessageFor(error),
      );
    }
  }

  Future<void> verifyEmailCode(String token) async {
    final flow = state.pendingFlow;
    if (flow == null || flow.step != AuthOtpStep.email) {
      state = state.copyWith(
        errorMessage: 'No hay una verificación de correo pendiente.',
      );
      return;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _verifyEmailOtp(
        email: flow.email,
        token: token,
      );
      state = state.copyWith(
        user: user,
        isLoading: false,
        clearPendingFlow: true,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFor(error),
      );
    }
  }

  Future<void> resendEmailCode() async {
    final flow = state.pendingFlow;
    if (flow == null || flow.step != AuthOtpStep.email) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repository.resendEmailOtp(
        flow.email,
        isSignUp: flow.isSignUp,
      );
      state = state.copyWith(isLoading: false);
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFor(error),
      );
    }
  }

  Future<void> beginPhoneVerification(
    String phone, {
    String? returnLocation,
  }) async {
    final user = state.user;
    if (user == null) {
      state = state.copyWith(
        errorMessage: 'Inicia sesión antes de verificar tu celular.',
      );
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _sendPhoneOtp(phone);
      state = state.copyWith(
        isLoading: false,
        pendingFlow: PendingAuthFlow(
          email: user.email,
          isSignUp: false,
          phone: phone,
          step: AuthOtpStep.phone,
          returnLocation: returnLocation,
        ),
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFor(error),
      );
    }
  }

  Future<void> verifyPhoneCode(String token) async {
    final flow = state.pendingFlow;
    final phone = flow?.phone ?? state.user?.phone;
    if (phone == null || phone.isEmpty) {
      state = state.copyWith(
        errorMessage:
            'No se encontró el teléfono pendiente. Vuelve a registrarlo o contacta soporte.',
      );
      return;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _verifyPhoneOtp(phone: phone, token: token);
      state = state.copyWith(
        user: user,
        isLoading: false,
        clearPendingFlow: true,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFor(error),
      );
    }
  }

  Future<void> resendPhoneCode() async {
    final flow = state.pendingFlow;
    final phone = flow?.phone ?? state.user?.phone;
    if (phone == null || phone.isEmpty) {
      state = state.copyWith(
        errorMessage: 'No se encontró un teléfono pendiente de verificación.',
      );
      return;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repository.resendPhoneOtp(phone);
      state = state.copyWith(
        isLoading: false,
        pendingFlow: flow?.copyWith(step: AuthOtpStep.phone),
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFor(error),
      );
    }
  }

  Future<void> signOut() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _signOut();
      state = const AuthState(isInitialized: true);
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFor(error),
      );
    }
  }

  static String _messageFor(Object error) {
    final message = error.toString().toLowerCase();
    if (message.contains('error sending confirmation email')) {
      return 'Supabase no pudo enviar el correo de confirmación. Revisa la configuración SMTP y la plantilla de correo.';
    }
    if (message.contains('teléfono verificado') ||
        message.contains('phone is not verified')) {
      return 'El celular todavía no aparece verificado. Revisa el código SMS.';
    }
    if (message.contains('phone') && message.contains('already')) {
      return 'Este número celular ya está asociado a otra cuenta.';
    }
    if (message.contains('already registered') ||
        message.contains('user already')) {
      return 'Este correo ya está registrado. Inicia sesión.';
    }
    if (message.contains('invalid') ||
        message.contains('expired') ||
        message.contains('otp') ||
        message.contains('token')) {
      return 'El código es incorrecto o expiró. Verifica e inténtalo nuevamente.';
    }
    if (message.contains('rate limit') ||
        message.contains('too many') ||
        message.contains('429')) {
      return 'Se alcanzó el límite de intentos. Espera unos minutos.';
    }
    if (message.contains('socket') ||
        message.contains('network') ||
        message.contains('connection')) {
      return 'No se pudo conectar. Revisa tu conexión a internet.';
    }
    if (message.contains('supabase_url') ||
        message.contains('publishable_key')) {
      return 'La autenticación aún no está configurada en esta instalación.';
    }
    if (message.contains('no se encontró el perfil') ||
        message.contains('profiles')) {
      return 'No se encontró tu perfil. Contacta soporte para revisar tu cuenta.';
    }
    return 'No se pudo completar la operación. Inténtalo nuevamente.';
  }

  static String _loginMessageFor(Object error) {
    final message = error.toString().toLowerCase();
    if (message.contains('otp_disabled') ||
        message.contains('signups not allowed for otp')) {
      return 'No existe una cuenta con ese correo. Regístrate primero.';
    }
    return _messageFor(error);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
