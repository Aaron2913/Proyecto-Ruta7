import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/primary_button.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  String selectedRole = 'Cliente';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            Text(
              'Únete a Macará Movilidad',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Regístrate para solicitar transporte o trabajar como conductor.',
              style: TextStyle(color: AppColors.muted, height: 1.4),
            ),
            const SizedBox(height: 24),
            const Text('Nombre completo', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const TextField(
              decoration: InputDecoration(
                hintText: 'Tu nombre y apellido',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Correo electrónico', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const TextField(
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: 'nombre@correo.com',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Contraseña', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const TextField(
              obscureText: true,
              decoration: InputDecoration(
                hintText: 'Mínimo 8 caracteres',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            const SizedBox(height: 22),
            const Text('¿Cómo deseas utilizar la aplicación?', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _RoleCard(
                    title: 'Cliente',
                    subtitle: 'Necesito transporte',
                    icon: Icons.person_pin_circle_outlined,
                    selected: selectedRole == 'Cliente',
                    onTap: () => setState(() => selectedRole = 'Cliente'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _RoleCard(
                    title: 'Conductor',
                    subtitle: 'Ofrezco transporte',
                    icon: Icons.local_taxi_outlined,
                    selected: selectedRole == 'Conductor',
                    onTap: () => setState(() => selectedRole = 'Conductor'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            if (selectedRole == 'Conductor')
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7DD),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: Color(0xFF946A00)),
                    SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'La cuenta de conductor deberá ser revisada y aprobada por administración antes de recibir solicitudes.',
                        style: TextStyle(fontSize: 12, height: 1.4, color: Color(0xFF755500)),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 22),
            PrimaryButton(
              label: 'Continuar',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Registro de demostración. La autenticación se conectará en la siguiente fase.'),
                  ),
                );
              },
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
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.greenLight : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.green : AppColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.green, size: 29),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 3),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
