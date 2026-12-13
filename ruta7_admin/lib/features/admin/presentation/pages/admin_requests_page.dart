import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/admin_entities.dart';
import '../providers/admin_controller.dart';
import '../widgets/admin_status_chip.dart';
import '../widgets/admin_ui.dart';

enum HistoryPeriod { daily, weekly, monthly, annual }

class AdminRequestsPage extends StatefulWidget {
  const AdminRequestsPage({super.key, required this.controller});

  final AdminController controller;

  @override
  State<AdminRequestsPage> createState() => _AdminRequestsPageState();
}

class _AdminRequestsPageState extends State<AdminRequestsPage> {
  HistoryPeriod _period = HistoryPeriod.daily;
  AdminRideRequestStatus? _status;
  AdminVehicleType? _vehicleType;
  String? _clientId;
  String? _driverId;
  String _query = '';
  int _page = 0;
  static const _pageSize = 10;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final query = _query.trim().toLowerCase();
        final filtered = widget.controller.requests.where((request) {
          final matchesPeriod = _withinPeriod(request.requestedAt, _period);
          final matchesStatus = _status == null || request.status == _status;
          final matchesVehicle =
              _vehicleType == null || request.vehicleType == _vehicleType;
          final matchesClient =
              _clientId == null || request.clientId == _clientId;
          final matchesDriver =
              _driverId == null || request.driverId == _driverId;
          final matchesQuery =
              query.isEmpty ||
              request.id.toLowerCase().contains(query) ||
              request.clientName.toLowerCase().contains(query) ||
              request.driverName.toLowerCase().contains(query) ||
              request.pickup.toLowerCase().contains(query) ||
              request.destination.toLowerCase().contains(query);
          return matchesPeriod &&
              matchesStatus &&
              matchesVehicle &&
              matchesClient &&
              matchesDriver &&
              matchesQuery;
        }).toList()..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));

        final pageCount = max(1, (filtered.length / _pageSize).ceil());
        if (_page >= pageCount) _page = pageCount - 1;
        final start = _page * _pageSize;
        final pageItems = filtered.skip(start).take(_pageSize).toList();

        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'Historial de solicitudes y carreras',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 5),
            const Text(
              'Consulta el recorrido completo del servicio y filtra por período.',
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 20),
            _Filters(
              period: _period,
              status: _status,
              vehicleType: _vehicleType,
              clientId: _clientId,
              driverId: _driverId,
              clients: widget.controller.clients,
              drivers: widget.controller.drivers,
              onPeriod: (value) => _resetPage(() => _period = value),
              onStatus: (value) => _resetPage(() => _status = value),
              onVehicleType: (value) => _resetPage(() => _vehicleType = value),
              onClient: (value) => _resetPage(() => _clientId = value),
              onDriver: (value) => _resetPage(() => _driverId = value),
              onQuery: (value) => _resetPage(() => _query = value),
            ),
            const SizedBox(height: 20),
            if (pageItems.isEmpty)
              const AdminEmptyState(
                message: 'No hay solicitudes para los filtros seleccionados.',
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 1100) {
                    return _RequestsTable(
                      requests: pageItems,
                      onDetails: (request) => _showDetails(context, request),
                      onStatus: (request, status) =>
                          _updateStatus(context, request, status),
                    );
                  }
                  return Column(
                    children: pageItems
                        .map(
                          (request) => _RequestCard(
                            request: request,
                            onDetails: () => _showDetails(context, request),
                            onStatus: (status) =>
                                _updateStatus(context, request, status),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            const SizedBox(height: 16),
            if (filtered.isNotEmpty)
              _Pagination(
                page: _page,
                pageCount: pageCount,
                total: filtered.length,
                onPageChanged: (page) => setState(() => _page = page),
              ),
          ],
        );
      },
    );
  }

  void _resetPage(VoidCallback update) {
    setState(() {
      update();
      _page = 0;
    });
  }

  Future<void> _updateStatus(
    BuildContext context,
    AdminRideRequest request,
    AdminRideRequestStatus status,
  ) async {
    final success = await widget.controller.updateRideRequestStatus(
      request.id,
      status,
    );
    if (!context.mounted) return;
    showAdminSnack(
      context,
      success
          ? 'Estado de la solicitud actualizado.'
          : widget.controller.error ?? 'No se pudo actualizar la solicitud.',
      error: !success,
    );
  }

  void _showDetails(BuildContext context, AdminRideRequest request) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Solicitud ${request.id}'),
        content: SizedBox(
          width: 560,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailRow(label: 'Cliente', value: request.clientName),
              _DetailRow(label: 'Conductor', value: request.driverName),
              _DetailRow(
                label: 'Vehículo',
                value: vehicleTypeLabel(request.vehicleType),
              ),
              _DetailRow(
                label: 'Fecha y hora',
                value: formatDateTime(request.requestedAt),
              ),
              _DetailRow(label: 'Origen', value: request.pickup),
              _DetailRow(label: 'Destino', value: request.destination),
              _DetailRow(
                label: 'Estado',
                value: requestStatusLabel(request.status),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

bool _withinPeriod(DateTime date, HistoryPeriod period) {
  final now = DateTime.now();
  final start = switch (period) {
    HistoryPeriod.daily => now.subtract(const Duration(days: 1)),
    HistoryPeriod.weekly => now.subtract(const Duration(days: 7)),
    HistoryPeriod.monthly => now.subtract(const Duration(days: 30)),
    HistoryPeriod.annual => now.subtract(const Duration(days: 365)),
  };
  return date.isAfter(start);
}

class _Filters extends StatelessWidget {
  const _Filters({
    required this.period,
    required this.status,
    required this.vehicleType,
    required this.clientId,
    required this.driverId,
    required this.clients,
    required this.drivers,
    required this.onPeriod,
    required this.onStatus,
    required this.onVehicleType,
    required this.onClient,
    required this.onDriver,
    required this.onQuery,
  });

  final HistoryPeriod period;
  final AdminRideRequestStatus? status;
  final AdminVehicleType? vehicleType;
  final String? clientId;
  final String? driverId;
  final List<AdminClient> clients;
  final List<AdminDriver> drivers;
  final ValueChanged<HistoryPeriod> onPeriod;
  final ValueChanged<AdminRideRequestStatus?> onStatus;
  final ValueChanged<AdminVehicleType?> onVehicleType;
  final ValueChanged<String?> onClient;
  final ValueChanged<String?> onDriver;
  final ValueChanged<String> onQuery;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          SizedBox(
            width: 320,
            child: TextField(
              onChanged: onQuery,
              decoration: const InputDecoration(
                hintText: 'Buscar solicitud, cliente, origen o destino',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          _select<HistoryPeriod>(
            label: 'Período',
            value: period,
            items: HistoryPeriod.values.map((value) {
              return DropdownMenuItem(
                value: value,
                child: Text(_periodLabel(value)),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) onPeriod(value);
            },
          ),
          _select<AdminRideRequestStatus?>(
            label: 'Estado',
            value: status,
            items: [
              const DropdownMenuItem(value: null, child: Text('Todos')),
              ...AdminRideRequestStatus.values.map(
                (value) => DropdownMenuItem(
                  value: value,
                  child: Text(requestStatusLabel(value)),
                ),
              ),
            ],
            onChanged: onStatus,
          ),
          _select<AdminVehicleType?>(
            label: 'Vehículo',
            value: vehicleType,
            items: [
              const DropdownMenuItem(value: null, child: Text('Todos')),
              ...AdminVehicleType.values.map(
                (value) => DropdownMenuItem(
                  value: value,
                  child: Text(vehicleTypeLabel(value)),
                ),
              ),
            ],
            onChanged: onVehicleType,
          ),
          _select<String?>(
            label: 'Cliente',
            value: clientId,
            items: [
              const DropdownMenuItem(value: null, child: Text('Todos')),
              ...clients.map(
                (client) => DropdownMenuItem(
                  value: client.id,
                  child: Text(client.fullName),
                ),
              ),
            ],
            onChanged: onClient,
          ),
          _select<String?>(
            label: 'Conductor',
            value: driverId,
            items: [
              const DropdownMenuItem(value: null, child: Text('Todos')),
              ...drivers.map(
                (driver) => DropdownMenuItem(
                  value: driver.id,
                  child: Text(driver.fullName),
                ),
              ),
            ],
            onChanged: onDriver,
          ),
        ],
      ),
    );
  }

  Widget _select<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return SizedBox(
      width: 190,
      child: DropdownButtonFormField<T>(
        initialValue: value,
        decoration: InputDecoration(labelText: label),
        items: items,
        onChanged: onChanged,
      ),
    );
  }
}

String _periodLabel(HistoryPeriod period) {
  switch (period) {
    case HistoryPeriod.daily:
      return 'Día';
    case HistoryPeriod.weekly:
      return 'Semana';
    case HistoryPeriod.monthly:
      return 'Mes';
    case HistoryPeriod.annual:
      return 'Año';
  }
}

class _RequestsTable extends StatelessWidget {
  const _RequestsTable({
    required this.requests,
    required this.onDetails,
    required this.onStatus,
  });

  final List<AdminRideRequest> requests;
  final ValueChanged<AdminRideRequest> onDetails;
  final void Function(AdminRideRequest, AdminRideRequestStatus) onStatus;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Solicitud')),
            DataColumn(label: Text('Cliente')),
            DataColumn(label: Text('Conductor')),
            DataColumn(label: Text('Vehículo')),
            DataColumn(label: Text('Fecha')),
            DataColumn(label: Text('Hora')),
            DataColumn(label: Text('Origen')),
            DataColumn(label: Text('Destino')),
            DataColumn(label: Text('Estado')),
            DataColumn(label: Text('Detalle')),
          ],
          rows: requests.map((request) {
            return DataRow(
              cells: [
                DataCell(Text(request.id)),
                DataCell(Text(request.clientName)),
                DataCell(Text(request.driverName)),
                DataCell(Text(vehicleTypeLabel(request.vehicleType))),
                DataCell(Text(formatDate(request.requestedAt))),
                DataCell(Text(_time(request.requestedAt))),
                DataCell(Text(request.pickup)),
                DataCell(Text(request.destination)),
                DataCell(
                  DropdownButton<AdminRideRequestStatus>(
                    value: request.status,
                    underline: const SizedBox(),
                    items: AdminRideRequestStatus.values.map((value) {
                      return DropdownMenuItem(
                        value: value,
                        child: Text(requestStatusLabel(value)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) onStatus(request, value);
                    },
                  ),
                ),
                DataCell(
                  IconButton(
                    tooltip: 'Ver detalles',
                    onPressed: () => onDetails(request),
                    icon: const Icon(Icons.visibility_outlined),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.onDetails,
    required this.onStatus,
  });

  final AdminRideRequest request;
  final VoidCallback onDetails;
  final ValueChanged<AdminRideRequestStatus> onStatus;

  @override
  Widget build(BuildContext context) {
    final status = requestStatusLabel(request.status);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${request.id} · ${request.clientName}',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
                AdminStatusChip(label: status, color: statusColor(status)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${request.pickup} → ${request.destination}',
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 8),
            Text(
              '${formatDateTime(request.requestedAt)} · ${vehicleTypeLabel(request.vehicleType)}',
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<AdminRideRequestStatus>(
              initialValue: request.status,
              decoration: const InputDecoration(labelText: 'Estado'),
              items: AdminRideRequestStatus.values.map((value) {
                return DropdownMenuItem(
                  value: value,
                  child: Text(requestStatusLabel(value)),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) onStatus(value);
              },
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: onDetails,
              child: const Text('Ver información del viaje'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pagination extends StatelessWidget {
  const _Pagination({
    required this.page,
    required this.pageCount,
    required this.total,
    required this.onPageChanged,
  });

  final int page;
  final int pageCount;
  final int total;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Página anterior',
          onPressed: page > 0 ? () => onPageChanged(page - 1) : null,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Text('$total solicitudes · Página ${page + 1} de $pageCount'),
        IconButton(
          tooltip: 'Página siguiente',
          onPressed: page + 1 < pageCount
              ? () => onPageChanged(page + 1)
              : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

String _time(DateTime date) {
  return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}
