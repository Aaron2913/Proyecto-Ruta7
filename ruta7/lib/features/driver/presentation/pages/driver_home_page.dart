import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/widgets/app_haptics.dart';
import '../../../../core/widgets/app_staggered_entry.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../location/domain/entities/location_entity.dart';
import '../../../location/presentation/providers/location_provider.dart';
import '../../../ride_request/domain/entities/ride_request.dart';
import '../providers/driver_availability_controller.dart';
import '../providers/driver_ride_controller.dart';

class DriverHomePage extends ConsumerStatefulWidget {
  const DriverHomePage({super.key});

  @override
  ConsumerState<DriverHomePage> createState() => _DriverHomePageState();
}

class _DriverHomePageState extends ConsumerState<DriverHomePage> {
  final Set<String> _newRequestIds = {};
  Timer? _clearNewRequestTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initialize());
  }

  @override
  void dispose() {
    _clearNewRequestTimer?.cancel();
    super.dispose();
  }

  Future<void> _initialize() async {
    final user = ref.read(authControllerProvider).user;
    if (user == null) return;
    await ref.read(driverRideControllerProvider.notifier).initialize(user.id);
    await ref.read(driverAvailabilityProvider.notifier).initialize(user.id);
    final rideState = ref.read(driverRideControllerProvider);
    await ref
        .read(driverAvailabilityProvider.notifier)
        .setRideActive(rideState.activeRide != null);
    ref
        .read(driverRideControllerProvider.notifier)
        .setAvailable(ref.read(driverAvailabilityProvider));
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _requestEntry(
    int index,
    RideRequest ride,
    DriverRideState rides,
    LocationEntity? location,
  ) {
    return AppStaggeredEntry(
      key: ValueKey(ride.id),
      pulse: _newRequestIds.contains(ride.id),
      delay: index < 8
          ? Duration(milliseconds: AppMotion.stagger.inMilliseconds * index)
          : Duration.zero,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _RideRequestCard(
          ride: ride,
          distanceMeters: location == null
              ? null
              : Geolocator.distanceBetween(
                  location.latitude,
                  location.longitude,
                  ride.pickupLatitude,
                  ride.pickupLongitude,
                ),
          isLoading: rides.isLoading,
          onAccept: () async {
            try {
              await ref
                  .read(driverRideControllerProvider.notifier)
                  .acceptRequest(ride.id);
              AppHaptics.lightImpact();
            } catch (error) {
              _showError(
                ref.read(driverRideControllerProvider).errorMessage ??
                    error.toString(),
              );
              ref.read(driverRideControllerProvider.notifier).clearError();
            }
          },
          onHide: () => ref
              .read(driverRideControllerProvider.notifier)
              .hideRequest(ride.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final availability = ref.watch(driverAvailabilityProvider);
    final rides = ref.watch(driverRideControllerProvider);
    final location = ref.watch(locationProvider).location;
    final user = auth.user;

    ref.listen<DriverRideState>(driverRideControllerProvider, (previous, next) {
      final previousRequestIds =
          previous?.visibleRequests.map((ride) => ride.id).toSet() ?? {};
      final newRequestIds = next.visibleRequests
          .map((ride) => ride.id)
          .where((id) => !previousRequestIds.contains(id))
          .toSet();
      if (availability && newRequestIds.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          setState(() => _newRequestIds.addAll(newRequestIds));
          AppHaptics.lightImpact();
          _clearNewRequestTimer?.cancel();
          _clearNewRequestTimer = Timer(AppMotion.slow, () {
            if (mounted) {
              setState(_newRequestIds.clear);
            }
          });
        });
      }
      if (previous?.activeRide?.id != next.activeRide?.id) {
        ref
            .read(driverAvailabilityProvider.notifier)
            .setRideActive(next.activeRide != null);
      }
    });

    if (user?.driverApprovalStatus != DriverApprovalStatus.approved) {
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
        title: const Text(
          'Panel del conductor',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.person_outline),
            tooltip: 'Perfil y configuración',
          ),
          IconButton(
            onPressed: () async {
              try {
                final controller =
                    ref.read(driverAvailabilityProvider.notifier);
                await controller.setRideActive(false);
                await controller.setAvailable(false);
              } catch (error) {
                _showError(error.toString());
                return;
              }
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
                Text(
                  user?.fullName.isNotEmpty == true
                      ? 'Hola, ${user!.firstName}'
                      : 'Panel del conductor',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 5),
                const Text(
                  '¿Listo para trabajar?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        availability
                            ? 'Estás disponible'
                            : 'No estás disponible',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Switch.adaptive(
                      value: availability,
                      activeThumbColor: AppColors.yellow,
                      onChanged: rides.vehicle == null
                          ? null
                          : (value) async {
                              try {
                                await ref
                                    .read(driverAvailabilityProvider.notifier)
                                    .setAvailable(value);
                                ref
                                    .read(driverRideControllerProvider.notifier)
                                    .setAvailable(value);
                              } catch (error) {
                                _showError(error.toString());
                              }
                            },
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (ref.watch(driverAvailabilityErrorProvider) != null) ...[
            const SizedBox(height: 12),
            _InfoCard(
              icon: Icons.error_outline,
              message: ref.watch(driverAvailabilityErrorProvider)!,
            ),
          ],
          const SizedBox(height: 22),
          const Text(
            'Solicitudes cercanas',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          if (rides.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (rides.errorMessage != null)
            _InfoCard(
              icon: Icons.error_outline,
              message: rides.errorMessage!,
            )
          else if (rides.vehicle == null)
            const _InfoCard(
              icon: Icons.directions_car_outlined,
              message:
                  'No tienes un vehículo activo registrado. Contacta a administración para registrarlo.',
            )
          else if (rides.activeRide != null)
            _ActiveRideCard(
              ride: rides.activeRide!,
              isLoading: rides.isLoading,
              onAdvance: () async {
                try {
                  await ref
                      .read(driverRideControllerProvider.notifier)
                      .advanceActiveRide();
                } catch (error) {
                  _showError(
                    ref.read(driverRideControllerProvider).errorMessage ??
                        error.toString(),
                  );
                  ref.read(driverRideControllerProvider.notifier).clearError();
                }
              },
            )
          else if (!availability)
            const _InfoCard(
              icon: Icons.power_settings_new,
              message:
                  'Activa tu disponibilidad para recibir solicitudes del tipo de vehículo que tienes registrado.',
            )
          else if (rides.visibleRequests.isEmpty)
            const _InfoCard(
              icon: Icons.search,
              message: 'No hay solicitudes disponibles para tu vehículo.',
            )
          else
            ...rides.visibleRequests.asMap().entries.map(
                  (entry) => _requestEntry(
                    entry.key,
                    entry.value,
                    rides,
                    location,
                  ),
                ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.green, size: 34),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, height: 1.4),
            ),
          ],
        ),
      );
}

class _RideRequestCard extends StatelessWidget {
  const _RideRequestCard({
    required this.ride,
    required this.distanceMeters,
    required this.isLoading,
    required this.onAccept,
    required this.onHide,
  });

  final RideRequest ride;
  final double? distanceMeters;
  final bool isLoading;
  final VoidCallback onAccept;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    final vehicle = ride.vehicleType == VehicleType.taxi ? 'Taxi' : 'Camioneta';
    final distance = distanceMeters == null
        ? 'Distancia no disponible'
        : distanceMeters! < 1000
            ? '${distanceMeters!.round()} m aprox.'
            : '${(distanceMeters! / 1000).toStringAsFixed(1)} km aprox.';
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(vehicle, style: const TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text(
            'Recogida: ${ride.pickupLatitude.toStringAsFixed(5)}, ${ride.pickupLongitude.toStringAsFixed(5)}',
            style: const TextStyle(fontSize: 12),
          ),
          if (ride.destination != null)
            Text(
              'Destino: ${ride.destination}',
              style: const TextStyle(fontSize: 12),
            ),
          const SizedBox(height: 5),
          Text(
            '$distance · ${TimeOfDay.fromDateTime(ride.createdAt.toLocal()).format(context)}',
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onHide,
                  child: const Text('Ocultar'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: isLoading ? null : onAccept,
                  child: const Text('Aceptar'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActiveRideCard extends StatelessWidget {
  const _ActiveRideCard({
    required this.ride,
    required this.isLoading,
    required this.onAdvance,
  });

  final RideRequest ride;
  final bool isLoading;
  final VoidCallback onAdvance;

  @override
  Widget build(BuildContext context) {
    final nextAction = switch (ride.status) {
      RideStatus.accepted => 'Iniciar viaje',
      RideStatus.onTheWay => 'Marcar llegada',
      RideStatus.arrived => 'Completar servicio',
      _ => null,
    };
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.greenLight,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Servicio activo',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
          ),
          if (ride.customerName != null) Text('Cliente: ${ride.customerName}'),
          const SizedBox(height: 8),
          Text(
            'Recogida: ${ride.pickupLatitude.toStringAsFixed(5)}, ${ride.pickupLongitude.toStringAsFixed(5)}',
          ),
          if (ride.destination != null) Text('Destino: ${ride.destination}'),
          const SizedBox(height: 12),
          if (nextAction != null)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : onAdvance,
                child: Text(nextAction),
              ),
            ),
        ],
      ),
    );
  }
}
