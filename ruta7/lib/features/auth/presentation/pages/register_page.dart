import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_config.dart';
import '../../../../app/app_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/entities/app_user.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  String _countryCode = '+593';
  UserRole? _role;

  static const _countryCodes = <String, String>{
    'Ecuador (+593)': '+593',
    'Colombia (+57)': '+57',
    'Perú (+51)': '+51',
    'Estados Unidos (+1)': '+1',
  };

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return 'Ingresa $label.';
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ingresa tu correo electrónico.';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
      return 'Ingresa un correo válido.';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Ingresa tu número celular.';
    if (digits.length < 7 || digits.length > 12) {
      return 'Verifica el número celular.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_role == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona el tipo de cuenta.')),
      );
      return;
    }

    var localNumber = _phone.text.replaceAll(RegExp(r'\D'), '');
    if (_countryCode == '+593' && localNumber.startsWith('0')) {
      localNumber = localNumber.substring(1);
    }
    final phone = '$_countryCode$localNumber';
    await ref.read(authControllerProvider.notifier).register(
          firstName: _firstName.text,
          lastName: _lastName.text,
          email: _email.text,
          phone: phone,
          role: _role!,
        );
    if (!mounted) return;
    final auth = ref.read(authControllerProvider);
    if (auth.pendingFlow != null) {
      context.push('/auth/email-otp');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(22),
            children: [
              Text(
                'Únete a RUTA 7 MACARÁ',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Verifica tu correo y celular para crear tu cuenta.',
                style: TextStyle(color: AppColors.muted, height: 1.4),
              ),
              if (!AppConfig.usesSupabase) ...[
                const SizedBox(height: 16),
                const _ConfigurationMessage(),
              ],
              const SizedBox(height: 22),
              TextFormField(
                controller: _firstName,
                textCapitalization: TextCapitalization.words,
                validator: (value) => _required(value, 'tu nombre'),
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _lastName,
                textCapitalization: TextCapitalization.words,
                validator: (value) => _required(value, 'tu apellido'),
                decoration: const InputDecoration(
                  labelText: 'Apellido',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                validator: _validateEmail,
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  hintText: 'nombre@correo.com',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 15),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      initialValue: _countryCode,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'País',
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 16),
                      ),
                      items: _countryCodes.entries
                          .map(
                            (entry) => DropdownMenuItem(
                              value: entry.value,
                              child: Text(
                                '${entry.key} ${entry.value}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _countryCode = value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 5,
                    child: TextFormField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      validator: _validatePhone,
                      decoration: const InputDecoration(
                        labelText: 'Número de celular',
                        hintText: '987654321',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              DropdownButtonFormField<UserRole>(
                initialValue: _role,
                decoration: const InputDecoration(
                  labelText: 'Tipo de cuenta',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                items: const [
                  DropdownMenuItem(
                    value: UserRole.customer,
                    child: Text('Cliente'),
                  ),
                  DropdownMenuItem(
                    value: UserRole.driver,
                    child: Text('Conductor'),
                  ),
                ],
                onChanged: (value) => setState(() => _role = value),
                validator: (value) =>
                    value == null ? 'Selecciona el tipo de cuenta.' : null,
              ),
              if (_role == UserRole.driver) ...[
                const SizedBox(height: 12),
                const Text(
                  'Las cuentas de conductor requieren aprobación antes de activar la disponibilidad.',
                  style: TextStyle(color: AppColors.muted),
                ),
              ],
              if (auth.isLoading) ...[
                const SizedBox(height: 16),
                const LinearProgressIndicator(),
              ],
              if (auth.errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  auth.errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 24),
              PrimaryButton(
                label: auth.isLoading ? 'Enviando código...' : 'Continuar',
                onPressed:
                    auth.isLoading || !AppConfig.usesSupabase ? null : _submit,
              ),
              Center(
                child: TextButton(
                  onPressed: () => context.go('/login'),
                  child: const Text('Ya tengo una cuenta'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfigurationMessage extends StatelessWidget {
  const _ConfigurationMessage();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'Supabase no está configurado. Ejecuta la app con SUPABASE_URL y SUPABASE_PUBLISHABLE_KEY.',
      ),
    );
  }
}
