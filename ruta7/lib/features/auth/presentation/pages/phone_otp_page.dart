import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/primary_button.dart';
import '../widgets/otp_code_field.dart';

class PhoneOtpPage extends ConsumerStatefulWidget {
  const PhoneOtpPage({super.key});

  @override
  ConsumerState<PhoneOtpPage> createState() => _PhoneOtpPageState();
}

class _PhoneOtpPageState extends ConsumerState<PhoneOtpPage> {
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
    final returnLocation =
        ref.read(authControllerProvider).pendingFlow?.returnLocation;
    await ref.read(authControllerProvider.notifier).verifyPhoneCode(_code.text);
    if (!mounted) return;
    final user = ref.read(authControllerProvider).user;
    if (user?.phoneVerified == true) {
      context.go(
        returnLocation ??
            (user!.role.name == 'driver' ? '/driver/approval' : '/client/home'),
      );
    }
  }

  Future<void> _resend() async {
    await ref.read(authControllerProvider.notifier).resendPhoneCode();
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
    final phone = auth.pendingFlow?.phone ?? auth.user?.phone ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Verifica tu celular')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (auth.isLoading) const LinearProgressIndicator(),
            const Icon(
              Icons.sms_outlined,
              color: AppColors.green,
              size: 62,
            ),
            const SizedBox(height: 18),
            Text(
              'Ingresa el código SMS',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              phone.isEmpty
                  ? 'Enviamos un código al número registrado.'
                  : 'Enviamos un código a $phone',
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
              label: auth.isLoading ? 'Verificando...' : 'Verificar celular',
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
                      ? 'Reenviar SMS en ${_secondsRemaining}s'
                      : 'Reenviar SMS',
                ),
              ),
            ),
            Center(
              child: TextButton(
                onPressed: () async {
                  await ref.read(authControllerProvider.notifier).signOut();
                  if (context.mounted) context.go('/login');
                },
                child: const Text('Cerrar sesión'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
