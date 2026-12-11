import 'package:flutter/material.dart';

import '../../domain/entities/admin_entities.dart';

String formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

String formatDateTime(DateTime date) {
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '${formatDate(date)} $hour:$minute';
}

String clientStatusLabel(AdminClientStatus status) {
  return status == AdminClientStatus.active ? 'Habilitado' : 'Deshabilitado';
}

String driverStatusLabel(AdminDriverStatus status) {
  switch (status) {
    case AdminDriverStatus.pending:
      return 'Pendiente';
    case AdminDriverStatus.active:
      return 'Habilitado';
    case AdminDriverStatus.inactive:
      return 'Deshabilitado';
  }
}

String vehicleTypeLabel(AdminVehicleType type) {
  return type == AdminVehicleType.taxi ? 'Taxi' : 'Camioneta';
}

String requestStatusLabel(AdminRideRequestStatus status) {
  switch (status) {
    case AdminRideRequestStatus.pending:
      return 'Pendiente';
    case AdminRideRequestStatus.accepted:
      return 'Aceptada';
    case AdminRideRequestStatus.inProgress:
      return 'En curso';
    case AdminRideRequestStatus.completed:
      return 'Completada';
    case AdminRideRequestStatus.cancelled:
      return 'Cancelada';
  }
}

Future<bool> showAdminConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                  )
                : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

void showAdminSnack(
  BuildContext context,
  String message, {
  bool error = false,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Theme.of(context).colorScheme.error : null,
      ),
    );
}

class AdminEmptyState extends StatelessWidget {
  const AdminEmptyState({super.key, required this.message, this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(36),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE3EAE5)),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.inbox_outlined,
              size: 42,
              color: Color(0xFF718078),
            ),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
