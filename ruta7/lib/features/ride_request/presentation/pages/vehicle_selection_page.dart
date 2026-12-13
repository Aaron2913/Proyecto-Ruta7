import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../location/presentation/providers/location_provider.dart';
import '../../domain/entities/ride_request.dart';
import '../providers/client_ride_controller.dart';

class VehicleSelectionPage extends ConsumerStatefulWidget {
  const VehicleSelectionPage({super.key, this.initialDestination});

  final String? initialDestination;

  @override
  ConsumerState<VehicleSelectionPage> createState() =>
      _VehicleSelectionPageState();
}

class _VehicleSelectionPageState extends ConsumerState<VehicleSelectionPage> {
  VehicleType selectedVehicle = VehicleType.taxi;
  final _destinationController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _destinationController.text = widget.initialDestination ?? '';
  }

  @override
  void dispose() {
    _destinationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final location = ref.read(locationProvider).location;
    final userId = ref.read(authControllerProvider).user?.id;
    if (!ref.read(locationProvider).hasUsableLocation ||
        location == null ||
        userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Se requiere una ubicación GPS válida para continuar.'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final request = await ref
          .read(clientRideControllerProvider.notifier)
          .createRequest(
            customerId: userId,
            vehicleType: selectedVehicle,
            latitude: location.latitude,
            longitude: location.longitude,
            destination: _destinationController.text.trim().isEmpty
                ? null
                : _destinationController.text.trim(),
          );
      if (mounted) context.go('/ride/searching/${request.id}');
    } catch (_) {
      if (!mounted) return;
      final message = ref.read(clientRideControllerProvider).errorMessage ??
          'No se pudo crear la solicitud. Inténtalo nuevamente.';
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = ref.watch(locationProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Solicitar transporte')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            '¿Qué transporte necesitas?',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 7),
          const Text(
            'Selecciona el tipo de vehículo que deseas solicitar.',
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 24),
          _VehicleCard(
            title: 'Taxi',
            description: 'Para tus traslados personales.',
            icon: Icons.local_taxi_rounded,
            selected: selectedVehicle == VehicleType.taxi,
            onTap: () => setState(() => selectedVehicle = VehicleType.taxi),
          ),
          const SizedBox(height: 14),
          _VehicleCard(
            title: 'Camioneta',
            description: 'Para más espacio o transportar objetos.',
            icon: Icons.local_shipping_rounded,
            selected: selectedVehicle == VehicleType.pickup,
            onTap: () => setState(() => selectedVehicle = VehicleType.pickup),
          ),
          const SizedBox(height: 25),
          const Text('Destino (opcional)', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          TextField(
            controller: _destinationController,
            decoration: const InputDecoration(
              hintText: '¿A dónde deseas ir?',
              prefixIcon: Icon(Icons.place_outlined),
            ),
          ),
          const SizedBox(height: 25),
          PrimaryButton(
            label: _isSubmitting ? 'Enviando solicitud...' : 'Confirmar solicitud',
            icon: Icons.check_circle_outline,
            onPressed: _isSubmitting || !location.hasUsableLocation
                ? null
                : _submit,
          ),
          if (location.location == null) ...[
            const SizedBox(height: 12),
            Text(
              location.errorMessage ??
                  'Esperando una ubicación GPS para crear la solicitud.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: AppMotion.durationFor(context, AppMotion.base),
        curve: AppMotion.easeOut,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: selected ? AppColors.greenLight : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.green : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Icon(icon, color: AppColors.green, size: 34),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text(description, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppColors.green : AppColors.muted,
            ),
          ],
        ),
      ),
    );
  }
}
