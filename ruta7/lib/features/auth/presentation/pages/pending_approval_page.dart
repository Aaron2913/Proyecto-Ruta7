import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/app_user.dart';

class PendingApprovalPage extends ConsumerWidget {
  const PendingApprovalPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final rejected =
        user?.driverApprovalStatus == DriverApprovalStatus.rejected;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Estado de cuenta'),
        actions: [
          IconButton(
            tooltip: 'Perfil y configuración',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.person_outline),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).signOut();
              if (context.mounted) context.go('/login');
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                rejected ? Icons.info_outline : Icons.hourglass_top_rounded,
                color: rejected ? AppColors.red : AppColors.green,
                size: 62,
              ),
              const SizedBox(height: 18),
              Text(
                rejected
                    ? 'Tu cuenta requiere revisión'
                    : 'Tu cuenta está pendiente de aprobación',
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Text(
                rejected
                    ? 'Comunícate con soporte para conocer los pasos para continuar. La aprobación se administra desde el panel web.'
                    : 'Cuando administración apruebe tu perfil podrás activar tu disponibilidad. No puedes recibir solicitudes mientras esté pendiente.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
