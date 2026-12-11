import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/admin_auth_controller.dart';

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key, required this.controller});

  final AdminAuthController controller;

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _submitting = false;

  bool get _isSetup => !widget.controller.hasAdminAccount;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.navy, AppColors.navyLight],
            stops: [0.0, 1.0],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 980),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final form = _LoginCard(
                      isSetup: _isSetup,
                      formKey: _formKey,
                      nameController: _nameController,
                      emailController: _emailController,
                      passwordController: _passwordController,
                      confirmController: _confirmController,
                      obscurePassword: _obscurePassword,
                      submitting: _submitting,
                      onTogglePassword: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                      onSubmit: _submit,
                    );
                    if (constraints.maxWidth >= 760) {
                      return Row(
                        children: [
                          const Expanded(child: _BrandPanel()),
                          const SizedBox(width: 28),
                          Expanded(child: form),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        const _BrandPanel(compact: true),
                        const SizedBox(height: 20),
                        form,
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final success = _isSetup
        ? await widget.controller.createAccount(
            fullName: _nameController.text,
            email: _emailController.text,
            password: _passwordController.text,
          )
        : await widget.controller.signIn(
            email: _emailController.text,
            password: _passwordController.text,
          );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (!success) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              widget.controller.error ?? 'No se pudo completar el acceso.',
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
    }
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({
    required this.isSetup,
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.confirmController,
    required this.obscurePassword,
    required this.submitting,
    required this.onTogglePassword,
    required this.onSubmit,
  });

  final bool isSetup;
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmController;
  final bool obscurePassword;
  final bool submitting;
  final VoidCallback onTogglePassword;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.97),
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 34,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isSetup ? 'Crear cuenta administrativa' : 'Acceso administrativo',
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              isSetup
                  ? 'Configura la primera cuenta que administrará Ruta 7.'
                  : 'Ingresa con tu correo y contraseña.',
              style: const TextStyle(color: AppColors.muted, height: 1.45),
            ),
            const SizedBox(height: 24),
            if (isSetup) ...[
              TextFormField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nombre completo',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (value) {
                  return value == null || value.trim().length < 3
                      ? 'Ingresa tu nombre completo.'
                      : null;
                },
              ),
              const SizedBox(height: 14),
            ],
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: (value) {
                final email = value?.trim() ?? '';
                return RegExp(r'^.+@.+\..+$').hasMatch(email)
                    ? null
                    : 'Ingresa un correo válido.';
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: passwordController,
              obscureText: obscurePassword,
              decoration: InputDecoration(
                labelText: 'Contraseña',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  tooltip: obscurePassword
                      ? 'Mostrar contraseña'
                      : 'Ocultar contraseña',
                  onPressed: onTogglePassword,
                  icon: Icon(
                    obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: (value) {
                final password = value ?? '';
                if (password.length < 8) {
                  return 'Usa al menos 8 caracteres.';
                }
                return null;
              },
            ),
            if (isSetup) ...[
              const SizedBox(height: 14),
              TextFormField(
                controller: confirmController,
                obscureText: obscurePassword,
                decoration: const InputDecoration(
                  labelText: 'Confirmar contraseña',
                  prefixIcon: Icon(Icons.lock_reset_rounded),
                ),
                validator: (value) {
                  return value == passwordController.text
                      ? null
                      : 'Las contraseñas no coinciden.';
                },
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: submitting ? null : onSubmit,
              icon: submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      isSetup
                          ? Icons.person_add_alt_1_rounded
                          : Icons.login_rounded,
                    ),
              label: Text(
                submitting
                    ? 'Procesando...'
                    : isSetup
                    ? 'Crear cuenta'
                    : 'Ingresar al panel',
              ),
            ),
            if (isSetup) ...[
              const SizedBox(height: 14),
              const Text(
                'Esta configuración se realiza una sola vez en este navegador.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 24 : 38),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: compact
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset(
              'assets/images/ruta7_logo.jpeg',
              width: compact ? 190 : 280,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 26),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.yellow,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              'PANEL ADMINISTRATIVO',
              textAlign: compact ? TextAlign.center : TextAlign.start,
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
              ),
            ),
          ),
          if (!compact) ...[
            const SizedBox(height: 18),
            const Text(
              'Gestiona clientes, taxistas, camionetas y solicitudes desde una sola plataforma.',
              style: TextStyle(
                color: Colors.white70,
                height: 1.55,
                fontSize: 15,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
