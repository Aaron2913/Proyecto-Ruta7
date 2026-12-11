import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../features/auth/domain/entities/app_user.dart';
import '../providers/driver_availability_controller.dart';

class DriverHomePage extends ConsumerStatefulWidget {
  const DriverHomePage({super.key});

  @override
  ConsumerState<DriverHomePage> createState() => _DriverHomePageState();
}

class _DriverHomePageState extends ConsumerState<DriverHomePage> {

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final isAvailable = ref.watch(driverAvailabilityProvider);
    final accepted = ref.watch(demoRideAcceptedProvider);
    final isApproved =
        auth.user?.driverApprovalStatus == DriverApprovalStatus.approved;
    if (!isApproved) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cuenta de conductor')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.hourglass_top, color: AppColors.green, size: 52),
                SizedBox(height: 16),
                Text(
                  'Cuenta pendiente de aprobación',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
                SizedBox(height: 8),
                Text(
                  'No podrás activar tu disponibilidad ni recibir solicitudes hasta que administración apruebe tu cuenta.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel del conductor', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).signOut();
              if (context.mounted) context.go('/login');
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.green,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Hola, conductor', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 5),
                const Text(
                  '¿Listo para trabajar?',
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isAvailable ? 'Estás disponible' : 'No estás disponible',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                    ),
                    Switch.adaptive(
                      value: isAvailable,
                      activeThumbColor: AppColors.yellow,
                      onChanged: (value) {
                        if (!value) {
                          ref
                              .read(demoRideAcceptedProvider.notifier)
                              .state = false;
                        }
                        ref
                            .read(driverAvailabilityProvider.notifier)
                            .setAvailable(value);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Solicitudes cercanas', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          if (!isAvailable)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: const Column(
                children: [
                  Icon(Icons.power_settings_new, color: AppColors.muted, size: 34),
                  SizedBox(height: 10),
                  Text('Activa tu disponibilidad', style: TextStyle(fontWeight: FontWeight.w800)),
                  SizedBox(height: 5),
                  Text(
                    'Cuando estés disponible podrás recibir solicitudes de servicio.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.4),
                  ),
                ],
              ),
            )
          else if (accepted)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.greenLight,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_circle, color: AppColors.green, size: 32),
                  SizedBox(height: 10),
                  Text('Solicitud aceptada', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                  SizedBox(height: 5),
                  Text('Dirígete al punto de recogida indicado por el cliente.'),
                  SizedBox(height: 8),
                  Text('Estado de demostración: en camino', style: TextStyle(color: AppColors.green, fontWeight: FontWeight.w700)),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.notifications_active, color: AppColors.green),
                      const SizedBox(width: 8),
                      const Expanded(child: Text('Nueva solicitud', style: TextStyle(fontWeight: FontWeight.w900))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF4D2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('Demo', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  const Text('Tipo de vehículo: Taxi', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 7),
                  const Row(
                    children: [
                      Icon(Icons.location_on_outlined, color: AppColors.green, size: 19),
                      SizedBox(width: 7),
                      Text('Punto de recogida cercano', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        ref.read(demoRideAcceptedProvider.notifier).state =
                            true;
                      },
                      child: const Text('Aceptar solicitud'),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          const Text('Tu actividad', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(child: _ActivityCard(icon: Icons.directions_car, title: 'Servicios', value: '0')),
              SizedBox(width: 12),
              Expanded(child: _ActivityCard(icon: Icons.star_outline, title: 'Calificación', value: '—')),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Vista de demostración. La disponibilidad y las solicitudes todavía no se sincronizan con un servidor.',
            style: TextStyle(color: AppColors.muted, fontSize: 11, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.green),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          Text(title, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
        ],
      ),
    );
  }
}
