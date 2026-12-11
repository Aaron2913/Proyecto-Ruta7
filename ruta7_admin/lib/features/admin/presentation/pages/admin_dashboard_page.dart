import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/admin_entities.dart';
import '../providers/admin_controller.dart';

enum DashboardPeriod { daily, weekly, monthly, annual }

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({
    super.key,
    required this.controller,
    required this.onNavigate,
  });

  final AdminController controller;
  final ValueChanged<int> onNavigate;

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  DashboardPeriod _period = DashboardPeriod.daily;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final filteredClients = _inPeriod(
          widget.controller.clients,
          (item) => item.registeredAt,
          _period,
        );
        final filteredDrivers = _inPeriod(
          widget.controller.drivers,
          (item) => item.registeredAt,
          _period,
        );
        final filteredRequests = _inPeriod(
          widget.controller.requests,
          (item) => item.requestedAt,
          _period,
        );

        final enabledClients = filteredClients
            .where((item) => item.status == AdminClientStatus.active)
            .length;
        final disabledClients = filteredClients.length - enabledClients;
        final activeDrivers = filteredDrivers
            .where((item) => item.status == AdminDriverStatus.active)
            .length;
        final pendingDrivers = filteredDrivers
            .where((item) => item.status == AdminDriverStatus.pending)
            .length;
        final inactiveDrivers =
            filteredDrivers.length - activeDrivers - pendingDrivers;
        final taxis = filteredDrivers
            .where((item) => item.vehicleType == AdminVehicleType.taxi)
            .length;
        final pickups = filteredDrivers
            .where((item) => item.vehicleType == AdminVehicleType.pickup)
            .length;
        final completed = filteredRequests
            .where((item) => item.status == AdminRideRequestStatus.completed)
            .length;
        final pending = filteredRequests
            .where((item) => item.status == AdminRideRequestStatus.pending)
            .length;
        final cancelled = filteredRequests
            .where((item) => item.status == AdminRideRequestStatus.cancelled)
            .length;

        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _Header(period: _period, onPeriodChanged: _setPeriod),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 1180
                    ? 5
                    : constraints.maxWidth >= 700
                    ? 3
                    : 2;
                return GridView.count(
                  crossAxisCount: columns,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: columns >= 5 ? 1.25 : 1.35,
                  children: [
                    _StatCard(
                      label: 'Clientes registrados',
                      value: filteredClients.length,
                      icon: Icons.people_alt_rounded,
                      color: const Color(0xFF2563EB),
                    ),
                    _StatCard(
                      label: 'Clientes habilitados',
                      value: enabledClients,
                      icon: Icons.verified_user_rounded,
                      color: AppColors.green,
                    ),
                    _StatCard(
                      label: 'Clientes deshabilitados',
                      value: disabledClients,
                      icon: Icons.person_off_rounded,
                      color: AppColors.red,
                    ),
                    _StatCard(
                      label: 'Taxistas registrados',
                      value: filteredDrivers.length,
                      icon: Icons.badge_rounded,
                      color: const Color(0xFF7C3AED),
                    ),
                    _StatCard(
                      label: 'Taxis',
                      value: taxis,
                      icon: Icons.local_taxi_rounded,
                      color: AppColors.green,
                    ),
                    _StatCard(
                      label: 'Camionetas',
                      value: pickups,
                      icon: Icons.airport_shuttle_rounded,
                      color: const Color(0xFF0F766E),
                    ),
                    _StatCard(
                      label: 'Solicitudes totales',
                      value: filteredRequests.length,
                      icon: Icons.assignment_rounded,
                      color: const Color(0xFF2563EB),
                    ),
                    _StatCard(
                      label: 'Carreras completadas',
                      value: completed,
                      icon: Icons.check_circle_rounded,
                      color: AppColors.green,
                    ),
                    _StatCard(
                      label: 'Carreras pendientes',
                      value: pending,
                      icon: Icons.schedule_rounded,
                      color: const Color(0xFF9A6700),
                    ),
                    _StatCard(
                      label: 'Carreras canceladas',
                      value: cancelled,
                      icon: Icons.cancel_rounded,
                      color: AppColors.red,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 28),
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 900;
                final activityChart = _ChartCard(
                  title: 'Actividad de solicitudes',
                  subtitle: 'Solicitudes recibidas y carreras completadas',
                  child: _RequestActivityChart(
                    requests: filteredRequests,
                    period: _period,
                  ),
                );
                final statusChart = _ChartCard(
                  title: 'Estado de las carreras',
                  subtitle: 'Distribución según el período',
                  child: _StatusChart(
                    completed: completed,
                    pending: pending,
                    cancelled: cancelled,
                    other:
                        filteredRequests.length -
                        completed -
                        pending -
                        cancelled,
                  ),
                );
                if (wide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: activityChart),
                      const SizedBox(width: 16),
                      Expanded(child: statusChart),
                    ],
                  );
                }
                return Column(
                  children: [
                    activityChart,
                    const SizedBox(height: 16),
                    statusChart,
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 900;
                final clientChart = _ChartCard(
                  title: 'Crecimiento de clientes',
                  subtitle: 'Clientes registrados por período',
                  child: _ClientGrowthChart(
                    clients: filteredClients,
                    period: _period,
                  ),
                );
                final vehicleChart = _ChartCard(
                  title: 'Taxis y camionetas',
                  subtitle: 'Comparación de vehículos registrados',
                  child: _VehicleChart(taxis: taxis, pickups: pickups),
                );
                if (wide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: clientChart),
                      const SizedBox(width: 16),
                      Expanded(child: vehicleChart),
                    ],
                  );
                }
                return Column(
                  children: [
                    clientChart,
                    const SizedBox(height: 16),
                    vehicleChart,
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            _ChartCard(
              title: 'Actividad de conductores',
              subtitle: 'Conductores activos, pendientes e inactivos',
              child: _DriverActivityChart(
                active: activeDrivers,
                pending: pendingDrivers,
                inactive: inactiveDrivers,
              ),
            ),
            const SizedBox(height: 24),
            _QuickActions(onNavigate: widget.onNavigate),
          ],
        );
      },
    );
  }

  void _setPeriod(DashboardPeriod period) {
    setState(() => _period = period);
  }
}

List<T> _inPeriod<T>(
  List<T> values,
  DateTime Function(T) dateOf,
  DashboardPeriod period,
) {
  final now = DateTime.now();
  final start = switch (period) {
    DashboardPeriod.daily => now.subtract(const Duration(days: 1)),
    DashboardPeriod.weekly => now.subtract(const Duration(days: 7)),
    DashboardPeriod.monthly => now.subtract(const Duration(days: 30)),
    DashboardPeriod.annual => now.subtract(const Duration(days: 365)),
  };
  return values.where((item) => dateOf(item).isAfter(start)).toList();
}

class _Header extends StatelessWidget {
  const _Header({required this.period, required this.onPeriodChanged});

  final DashboardPeriod period;
  final ValueChanged<DashboardPeriod> onPeriodChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.greenDark, AppColors.green],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final periodControl = Wrap(
            spacing: 8,
            runSpacing: 8,
            children: DashboardPeriod.values.map((item) {
              final selected = item == period;
              return ChoiceChip(
                label: Text(_periodLabel(item)),
                selected: selected,
                onSelected: (_) => onPeriodChanged(item),
                selectedColor: Colors.white,
                backgroundColor: Colors.white.withValues(alpha: 0.16),
                labelStyle: TextStyle(
                  color: selected ? AppColors.greenDark : Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              );
            }).toList(),
          );
          final text = const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Resumen operativo',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Indicadores reales del servicio según el período seleccionado.',
                style: TextStyle(color: Colors.white70, height: 1.45),
              ),
            ],
          );
          if (constraints.maxWidth >= 720) {
            return Row(
              children: [
                Expanded(child: text),
                periodControl,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [text, const SizedBox(height: 18), periodControl],
          );
        },
      ),
    );
  }
}

String _periodLabel(DashboardPeriod period) {
  switch (period) {
    case DashboardPeriod.daily:
      return 'Diario';
    case DashboardPeriod.weekly:
      return 'Semanal';
    case DashboardPeriod.monthly:
      return 'Mensual';
    case DashboardPeriod.annual:
      return 'Anual';
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          Text(
            '$value',
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900),
          ),
          Text(
            label,
            style: const TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 18),
          SizedBox(height: 260, child: child),
        ],
      ),
    );
  }
}

class _RequestActivityChart extends StatelessWidget {
  const _RequestActivityChart({required this.requests, required this.period});

  final List<AdminRideRequest> requests;
  final DashboardPeriod period;

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) return const _NoChartData();
    final points = _seriesForRequests(requests, period);
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        titlesData: const FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: points.$1,
            isCurved: true,
            color: const Color(0xFF2563EB),
            barWidth: 3,
            dotData: const FlDotData(show: false),
          ),
          LineChartBarData(
            spots: points.$2,
            isCurved: true,
            color: AppColors.green,
            barWidth: 3,
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }
}

(List<FlSpot>, List<FlSpot>) _seriesForRequests(
  List<AdminRideRequest> requests,
  DashboardPeriod period,
) {
  const count = 7;
  final now = DateTime.now();
  final duration = switch (period) {
    DashboardPeriod.daily => const Duration(hours: 24),
    DashboardPeriod.weekly => const Duration(days: 7),
    DashboardPeriod.monthly => const Duration(days: 30),
    DashboardPeriod.annual => const Duration(days: 365),
  };
  final step = duration ~/ count;
  final requestsSpots = <FlSpot>[];
  final completedSpots = <FlSpot>[];
  for (var i = 0; i < count; i++) {
    final start = now.subtract(duration - step * i);
    final end = start.add(step);
    final bucket = requests.where(
      (item) =>
          item.requestedAt.isAfter(start) && item.requestedAt.isBefore(end),
    );
    requestsSpots.add(FlSpot(i.toDouble(), bucket.length.toDouble()));
    completedSpots.add(
      FlSpot(
        i.toDouble(),
        bucket
            .where((item) => item.status == AdminRideRequestStatus.completed)
            .length
            .toDouble(),
      ),
    );
  }
  return (requestsSpots, completedSpots);
}

class _StatusChart extends StatelessWidget {
  const _StatusChart({
    required this.completed,
    required this.pending,
    required this.cancelled,
    required this.other,
  });

  final int completed;
  final int pending;
  final int cancelled;
  final int other;

  @override
  Widget build(BuildContext context) {
    final total = completed + pending + cancelled + other;
    if (total == 0) return const _NoChartData();
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: const FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        barGroups: [
          _bar(0, completed, AppColors.green),
          _bar(1, pending, const Color(0xFF9A6700)),
          _bar(2, cancelled, AppColors.red),
          _bar(3, other, const Color(0xFF64748B)),
        ],
      ),
    );
  }

  BarChartGroupData _bar(int x, int value, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: value.toDouble(),
          color: color,
          width: 28,
          borderRadius: BorderRadius.circular(6),
        ),
      ],
    );
  }
}

class _ClientGrowthChart extends StatelessWidget {
  const _ClientGrowthChart({required this.clients, required this.period});

  final List<AdminClient> clients;
  final DashboardPeriod period;

  @override
  Widget build(BuildContext context) {
    if (clients.isEmpty) return const _NoChartData();
    final spots = <FlSpot>[];
    const count = 7;
    final now = DateTime.now();
    final duration = switch (period) {
      DashboardPeriod.daily => const Duration(hours: 24),
      DashboardPeriod.weekly => const Duration(days: 7),
      DashboardPeriod.monthly => const Duration(days: 30),
      DashboardPeriod.annual => const Duration(days: 365),
    };
    final step = duration ~/ count;
    var cumulative = 0.0;
    for (var i = 0; i < count; i++) {
      final start = now.subtract(duration - step * i);
      final end = start.add(step);
      cumulative += clients
          .where(
            (item) =>
                item.registeredAt.isAfter(start) &&
                item.registeredAt.isBefore(end),
          )
          .length;
      spots.add(FlSpot(i.toDouble(), cumulative));
    }
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        titlesData: const FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: const Color(0xFF2563EB),
            barWidth: 3,
            belowBarData: BarAreaData(
              show: true,
              color: const Color(0xFF2563EB).withValues(alpha: 0.12),
            ),
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }
}

class _VehicleChart extends StatelessWidget {
  const _VehicleChart({required this.taxis, required this.pickups});

  final int taxis;
  final int pickups;

  @override
  Widget build(BuildContext context) {
    final total = taxis + pickups;
    if (total == 0) return const _NoChartData();
    return PieChart(
      PieChartData(
        sectionsSpace: 4,
        centerSpaceRadius: 52,
        sections: [
          PieChartSectionData(
            value: taxis.toDouble(),
            title: 'Taxis\n$taxis',
            color: AppColors.green,
            radius: 58,
            titleStyle: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          PieChartSectionData(
            value: pickups.toDouble(),
            title: 'Camionetas\n$pickups',
            color: const Color(0xFF0F766E),
            radius: 58,
            titleStyle: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _DriverActivityChart extends StatelessWidget {
  const _DriverActivityChart({
    required this.active,
    required this.pending,
    required this.inactive,
  });

  final int active;
  final int pending;
  final int inactive;

  @override
  Widget build(BuildContext context) {
    final total = active + pending + inactive;
    if (total == 0) return const _NoChartData();
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: const FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        barGroups: [
          _bar(0, active, AppColors.green),
          _bar(1, pending, const Color(0xFF9A6700)),
          _bar(2, inactive, AppColors.red),
        ],
      ),
    );
  }

  BarChartGroupData _bar(int x, int value, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: value.toDouble(),
          color: color,
          width: 34,
          borderRadius: BorderRadius.circular(6),
        ),
      ],
    );
  }
}

class _NoChartData extends StatelessWidget {
  const _NoChartData();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.insert_chart_outlined, color: AppColors.muted, size: 38),
          SizedBox(height: 8),
          Text(
            'Sin datos para este período',
            style: TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.onNavigate});

  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _QuickAction(
          label: 'Gestionar clientes',
          icon: Icons.people_rounded,
          onTap: () => onNavigate(2),
        ),
        _QuickAction(
          label: 'Gestionar taxistas',
          icon: Icons.local_taxi_rounded,
          onTap: () => onNavigate(1),
        ),
        _QuickAction(
          label: 'Ver solicitudes',
          icon: Icons.assignment_rounded,
          onTap: () => onNavigate(3),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      ),
    );
  }
}
