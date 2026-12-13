import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/entities/app_user.dart';
import '../widgets/otp_code_field.dart';

class EmailOtpPage extends ConsumerStatefulWidget {
  const EmailOtpPage({super.key});

  @override
  ConsumerState<EmailOtpPage> createState() => _EmailOtpPageState();
}

class _EmailOtpPageState extends ConsumerState<EmailOtpPage> {
  final _code = TextEditingController();
  Timer? _timer;
  int _secondsRemaining = 30;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsRemaining = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining <= 1) {
        timer.cancel();
        if (mounted) setState(() => _secondsRemaining = 0);
      } else if (mounted) {
        setState(() => _secondsRemaining--);
      }
    });
  }

  Future<void> _verify() async {
    await ref.read(authControllerProvider.notifier).verifyEmailCode(_code.text);
    if (!mounted) return;
    final auth = ref.read(authControllerProvider);
    final user = auth.user;
    if (user != null && auth.pendingFlow == null) {
      if (user.role == UserRole.driver &&
          user.driverApprovalStatus != DriverApprovalStatus.approved) {
        context.go('/driver/approval');
      } else {
        context.go(
          user.role == UserRole.driver ? '/driver/home' : '/client/home',
        );
      }
    }
  }

  Future<void> _resend() async {
    await ref.read(authControllerProvider.notifier).resendEmailCode();
    if (!mounted) return;
    if (ref.read(authControllerProvider).errorMessage == null) {
      _code.clear();
      _startTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final email = auth.pendingFlow?.email ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Verifica tu correo')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (auth.isLoading) const LinearProgressIndicator(),
            const Icon(
              Icons.mark_email_read_outlined,
              color: AppColors.green,
              size: 62,
            ),
            const SizedBox(height: 18),
            Text(
              'Ingresa el código de seis dígitos',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              email.isEmpty
                  ? 'Enviamos un código a tu correo.'
                  : 'Enviamos un código a $email',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 32),
            OtpCodeField(
              controller: _code,
              onChanged: (_) => setState(() {}),
              hasError: auth.errorMessage != null,
            ),
            if (auth.errorMessage != null) ...[
              const SizedBox(height: 16),
              Text(
                auth.errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            PrimaryButton(
              label: auth.isLoading ? 'Verificando...' : 'Verificar correo',
              onPressed:
                  auth.isLoading || _code.text.length != 6 ? null : _verify,
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed:
                    auth.isLoading || _secondsRemaining > 0 ? null : _resend,
                child: Text(
                  _secondsRemaining > 0
                      ? 'Reenviar código en ${_secondsRemaining}s'
                      : 'Reenviar código',
                ),
              ),
            ),
            Center(
              child: TextButton(
                onPressed: () => context.go('/login'),
                child: const Text('Cancelar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
