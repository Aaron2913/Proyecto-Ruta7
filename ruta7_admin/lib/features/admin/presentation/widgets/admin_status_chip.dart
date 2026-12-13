import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class AdminStatusChip extends StatelessWidget {
  const AdminStatusChip({
    super.key,
    required this.label,
    required this.color,
    this.background,
  });

  final String label;
  final Color color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background ?? color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

Color statusColor(String status) {
  switch (status) {
    case 'Habilitado':
    case 'Aprobado':
    case 'Completada':
      return AppColors.green;
    case 'Pendiente':
      return const Color(0xFF9A6700);
    case 'Aceptada':
    case 'En curso':
      return const Color(0xFF2563EB);
    case 'Inactivo':
    case 'Deshabilitado':
    case 'Cancelada':
      return AppColors.red;
    default:
      return AppColors.muted;
  }
}
