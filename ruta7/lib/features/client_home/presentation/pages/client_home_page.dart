import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../location/presentation/providers/location_provider.dart';
import '../../../location/presentation/widgets/real_location_map.dart';
import '../../../ride_request/domain/entities/ride_request.dart';
import '../../../ride_request/presentation/providers/client_ride_controller.dart';

class ClientHomePage extends ConsumerStatefulWidget {
  const ClientHomePage({super.key});

  @override
  ConsumerState<ClientHomePage> createState() => _ClientHomePageState();
}

class _ClientHomePageState extends ConsumerState<ClientHomePage> {
  final _destinationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final locationNotifier = ref.read(locationProvider.notifier);
      await locationNotifier.getCurrentLocation();
      final userId = ref.read(authControllerProvider).user?.id;
      if (userId == null || !mounted) return;
      final ride = await ref
          .read(clientRideControllerProvider.notifier)
          .restoreActiveRequest(userId);
      if (ride != null && mounted) {
        context.go(
          ride.status == RideStatus.searching
              ? '/ride/searching/${ride.id}'
              : '/ride/tracking/${ride.id}',
        );
      }
    });
  }

  @override
  void dispose() {
    _destinationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final location = ref.watch(locationProvider);
    final rideState = ref.watch(clientRideControllerProvider);
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(
            child: RealLocationMap(),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: const [
                        BoxShadow(
                            color: Color(0x18000000),
                            blurRadius: 12,
                            offset: Offset(0, 4)),
                      ],
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.local_taxi_rounded, color: AppColors.green),
                        SizedBox(width: 8),
                        Text('RUTA 7 MACARÁ',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                  const Spacer(),
                  _MapIconButton(
                    icon: Icons.person_outline,
                    onTap: () => context.push('/settings'),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 26),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                      color: Color(0x18000000),
                      blurRadius: 20,
                      offset: Offset(0, -5)),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '¿A dónde quieres ir?',
                      style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          color: AppColors.text),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Tu ubicación de recogida se seleccionará en el mapa.',
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                    const SizedBox(height: 17),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: TextField(
                        controller: _destinationController,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Escribe tu destino (opcional)',
                          prefixIcon: Icon(
                            Icons.search,
                            color: AppColors.green,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        const Icon(Icons.my_location,
                            color: AppColors.green, size: 18),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Punto de recogida actual',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (location.isLoading)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                      ],
                    ),
                    if (location.errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                location.errorMessage!,
                                style: const TextStyle(
                                  color: AppColors.red,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () async {
                                if (!location.isServiceEnabled) {
                                  await ref
                                      .read(locationProvider.notifier)
                                      .openLocationSettings();
                                } else {
                                  await ref
                                      .read(locationProvider.notifier)
                                      .openAppSettings();
                                }
                              },
                              child: const Text('Abrir ajustes'),
                            ),
                            TextButton(
                              onPressed: location.isLoading
                                  ? null
                                  : () => ref
                                      .read(locationProvider.notifier)
                                      .getCurrentLocation(),
                              child: const Text('Reintentar'),
                            ),
                          ],
                        ),
                      ),
                    if (rideState.errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          rideState.errorMessage!,
                          style: const TextStyle(
                            color: AppColors.red,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: !location.hasUsableLocation
                            ? null
                            : () => context.push(
                                  '/ride/select',
                                  extra: _destinationController.text.trim(),
                                ),
                        icon: const Icon(Icons.local_taxi_rounded),
                        label: const Text('Solicitar transporte'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Center(
                      child: Text(
                        'Taxi y camioneta en Macará',
                        style: TextStyle(fontSize: 11, color: AppColors.muted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapIconButton extends StatelessWidget {
  const _MapIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: SizedBox(
          width: 46,
          height: 46,
          child: Icon(icon, color: AppColors.green),
        ),
      ),
    );
  }
}
