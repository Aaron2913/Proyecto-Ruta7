import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/primary_button.dart';

class VehicleSelectionPage extends StatefulWidget {
  const VehicleSelectionPage({super.key});

  @override
  State<VehicleSelectionPage> createState() => _VehicleSelectionPageState();
}

class _VehicleSelectionPageState extends State<VehicleSelectionPage> {
  String selectedVehicle = 'Taxi';

  @override
  Widget build(BuildContext context) {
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
            selected: selectedVehicle == 'Taxi',
            onTap: () => setState(() => selectedVehicle = 'Taxi'),
          ),
          const SizedBox(height: 14),
          _VehicleCard(
            title: 'Camioneta',
            description: 'Para más espacio o transportar objetos.',
            icon: Icons.local_shipping_rounded,
            selected: selectedVehicle == 'Camioneta',
            onTap: () => setState(() => selectedVehicle = 'Camioneta'),
          ),
          const SizedBox(height: 25),
          const Text('Destino (opcional)', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const TextField(
            decoration: InputDecoration(
              hintText: '¿A dónde deseas ir?',
              prefixIcon: Icon(Icons.place_outlined),
            ),
          ),
          const SizedBox(height: 25),
          PrimaryButton(
            label: 'Confirmar solicitud',
            icon: Icons.check_circle_outline,
            onPressed: () => context.push('/ride/searching'),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Las solicitudes se habilitarán al integrar el backend.',
              style: TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ),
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
        duration: const Duration(milliseconds: 180),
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
