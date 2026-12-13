import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/admin_entities.dart';
import '../providers/admin_controller.dart';
import '../widgets/admin_status_chip.dart';
import '../widgets/admin_ui.dart';

class AdminDriversPage extends StatefulWidget {
  const AdminDriversPage({super.key, required this.controller});

  final AdminController controller;

  @override
  State<AdminDriversPage> createState() => _AdminDriversPageState();
}

class _AdminDriversPageState extends State<AdminDriversPage> {
  AdminVehicleType _type = AdminVehicleType.taxi;
  String _query = '';
  AdminDriverStatus? _status;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final query = _query.trim().toLowerCase();
        final drivers = widget.controller.drivers.where((driver) {
          final matchesType = driver.vehicleType == _type;
          final matchesStatus = _status == null || driver.status == _status;
          final matchesQuery =
              query.isEmpty ||
              driver.fullName.toLowerCase().contains(query) ||
              driver.phone.contains(query) ||
              driver.plate.toLowerCase().contains(query);
          return matchesType && matchesStatus && matchesQuery;
        }).toList();

        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _Header(type: _type, onAdd: () => _openForm(context)),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Taxis'),
                  selected: _type == AdminVehicleType.taxi,
                  onSelected: (_) {
                    setState(() {
                      _type = AdminVehicleType.taxi;
                      _status = null;
                    });
                  },
                ),
                ChoiceChip(
                  label: const Text('Camionetas'),
                  selected: _type == AdminVehicleType.pickup,
                  onSelected: (_) {
                    setState(() {
                      _type = AdminVehicleType.pickup;
                      _status = null;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: 360,
                  child: TextField(
                    onChanged: (value) => setState(() => _query = value),
                    decoration: const InputDecoration(
                      hintText: 'Buscar por nombre, teléfono o placa',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                ),
                DropdownButtonFormField<AdminDriverStatus?>(
                  initialValue: _status,
                  decoration: const InputDecoration(
                    labelText: 'Estado',
                    constraints: BoxConstraints(minWidth: 190),
                  ),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('Todos')),
                    DropdownMenuItem(
                      value: AdminDriverStatus.pending,
                      child: Text('Pendientes'),
                    ),
                    DropdownMenuItem(
                      value: AdminDriverStatus.active,
                      child: Text('Habilitados'),
                    ),
                    DropdownMenuItem(
                      value: AdminDriverStatus.inactive,
                      child: Text('Deshabilitados'),
                    ),
                  ],
                  onChanged: (value) => setState(() => _status = value),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (drivers.isEmpty)
              AdminEmptyState(
                message:
                    'No hay conductores de ${vehicleTypeLabel(_type).toLowerCase()} con esos filtros.',
                action: FilledButton.icon(
                  onPressed: () => _openForm(context),
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: Text(
                    'Registrar ${vehicleTypeLabel(_type).toLowerCase()}',
                  ),
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 980) {
                    return _DriversTable(
                      drivers: drivers,
                      onDetails: (driver) => _showDetails(context, driver),
                      onEdit: (driver) => _openForm(context, driver: driver),
                      onToggle: (driver) => _toggle(context, driver),
                      onDelete: (driver) => _delete(context, driver),
                    );
                  }
                  return Column(
                    children: drivers
                        .map(
                          (driver) => _DriverCard(
                            driver: driver,
                            onDetails: () => _showDetails(context, driver),
                            onEdit: () => _openForm(context, driver: driver),
                            onToggle: () => _toggle(context, driver),
                            onDelete: () => _delete(context, driver),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Future<void> _openForm(BuildContext context, {AdminDriver? driver}) async {
    final result = await showDialog<AdminDriver>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DriverFormDialog(
        driver: driver,
        vehicleType: driver?.vehicleType ?? _type,
      ),
    );
    if (result == null || !context.mounted) return;
    final success = driver == null
        ? await widget.controller.createDriver(result)
        : await widget.controller.updateDriver(result);
    if (!context.mounted) return;
    showAdminSnack(
      context,
      success
          ? driver == null
                ? 'Conductor registrado correctamente.'
                : 'Conductor actualizado correctamente.'
          : widget.controller.error ?? 'No se pudo guardar el conductor.',
      error: !success,
    );
  }

  Future<void> _toggle(BuildContext context, AdminDriver driver) async {
    final status = driver.status == AdminDriverStatus.active
        ? AdminDriverStatus.inactive
        : AdminDriverStatus.active;
    final success = await widget.controller.updateDriver(
      driver.copyWith(status: status),
    );
    if (!context.mounted) return;
    showAdminSnack(
      context,
      success
          ? status == AdminDriverStatus.active
                ? 'Conductor habilitado.'
                : 'Conductor deshabilitado.'
          : widget.controller.error ?? 'No se pudo actualizar el conductor.',
      error: !success,
    );
  }

  Future<void> _delete(BuildContext context, AdminDriver driver) async {
    final confirmed = await showAdminConfirm(
      context,
      title: 'Eliminar conductor',
      message:
          '¿Eliminar a ${driver.fullName}? Esta acción no se puede deshacer.',
      confirmLabel: 'Eliminar',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final success = await widget.controller.deleteDriver(driver.id);
    if (!context.mounted) return;
    showAdminSnack(
      context,
      success
          ? 'Conductor eliminado.'
          : widget.controller.error ?? 'No se pudo eliminar el conductor.',
      error: !success,
    );
  }

  void _showDetails(BuildContext context, AdminDriver driver) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Detalles del conductor'),
        content: SizedBox(
          width: 560,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailRow(label: 'Nombre', value: driver.fullName),
              _DetailRow(label: 'Identificación', value: driver.identification),
              _DetailRow(label: 'Teléfono', value: driver.phone),
              _DetailRow(label: 'Correo', value: driver.email),
              _DetailRow(
                label: 'Vehículo',
                value: vehicleTypeLabel(driver.vehicleType),
              ),
              _DetailRow(
                label: 'Marca y modelo',
                value: '${driver.brand} ${driver.model}',
              ),
              _DetailRow(label: 'Placa', value: driver.plate),
              _DetailRow(
                label: 'Registro',
                value: formatDateTime(driver.registeredAt),
              ),
              _DetailRow(
                label: 'Estado',
                value: driverStatusLabel(driver.status),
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

class _Header extends StatelessWidget {
  const _Header({required this.type, required this.onAdd});

  final AdminVehicleType type;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Conductores de ${vehicleTypeLabel(type).toLowerCase()}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Administración independiente de taxis y camionetas.',
                style: const TextStyle(color: AppColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        FilledButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.person_add_alt_1_rounded),
          label: Text('Nuevo ${vehicleTypeLabel(type).toLowerCase()}'),
        ),
      ],
    );
  }
}

class _DriversTable extends StatelessWidget {
  const _DriversTable({
    required this.drivers,
    required this.onDetails,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  final List<AdminDriver> drivers;
  final ValueChanged<AdminDriver> onDetails;
  final ValueChanged<AdminDriver> onEdit;
  final ValueChanged<AdminDriver> onToggle;
  final ValueChanged<AdminDriver> onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Nombre')),
            DataColumn(label: Text('Identificación')),
            DataColumn(label: Text('Teléfono')),
            DataColumn(label: Text('Correo')),
            DataColumn(label: Text('Vehículo')),
            DataColumn(label: Text('Placa')),
            DataColumn(label: Text('Registro')),
            DataColumn(label: Text('Estado')),
            DataColumn(label: Text('Acciones')),
          ],
          rows: drivers.map((driver) {
            final status = driverStatusLabel(driver.status);
            return DataRow(
              cells: [
                DataCell(Text(driver.fullName)),
                DataCell(Text(driver.identification)),
                DataCell(Text(driver.phone)),
                DataCell(Text(driver.email)),
                DataCell(Text('${driver.brand} ${driver.model}')),
                DataCell(Text(driver.plate)),
                DataCell(Text(formatDate(driver.registeredAt))),
                DataCell(
                  AdminStatusChip(label: status, color: statusColor(status)),
                ),
                DataCell(
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'details':
                          onDetails(driver);
                          break;
                        case 'edit':
                          onEdit(driver);
                          break;
                        case 'toggle':
                          onToggle(driver);
                          break;
                        case 'delete':
                          onDelete(driver);
                          break;
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'details',
                        child: Text('Ver detalles'),
                      ),
                      const PopupMenuItem(value: 'edit', child: Text('Editar')),
                      PopupMenuItem(
                        value: 'toggle',
                        child: Text(
                          driver.status == AdminDriverStatus.active
                              ? 'Deshabilitar'
                              : 'Habilitar',
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Eliminar'),
                      ),
                    ],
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

class _DriverCard extends StatelessWidget {
  const _DriverCard({
    required this.driver,
    required this.onDetails,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  final AdminDriver driver;
  final VoidCallback onDetails;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final status = driverStatusLabel(driver.status);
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
                    driver.fullName,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
                AdminStatusChip(label: status, color: statusColor(status)),
              ],
            ),
            const SizedBox(height: 8),
            Text('${driver.brand} ${driver.model} · ${driver.plate}'),
            Text(driver.phone, style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                TextButton(onPressed: onDetails, child: const Text('Detalles')),
                TextButton(onPressed: onEdit, child: const Text('Editar')),
                TextButton(onPressed: onToggle, child: const Text('Estado')),
                TextButton(onPressed: onDelete, child: const Text('Eliminar')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DriverFormDialog extends StatefulWidget {
  const _DriverFormDialog({required this.vehicleType, this.driver});

  final AdminVehicleType vehicleType;
  final AdminDriver? driver;

  @override
  State<_DriverFormDialog> createState() => _DriverFormDialogState();
}

class _DriverFormDialogState extends State<_DriverFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _identification;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _brand;
  late final TextEditingController _model;
  late final TextEditingController _plate;
  late AdminDriverStatus _status;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.driver?.fullName);
    _identification = TextEditingController(
      text: widget.driver?.identification,
    );
    _phone = TextEditingController(text: widget.driver?.phone);
    _email = TextEditingController(text: widget.driver?.email);
    _brand = TextEditingController(text: widget.driver?.brand);
    _model = TextEditingController(text: widget.driver?.model);
    _plate = TextEditingController(text: widget.driver?.plate);
    _status = widget.driver?.status ?? AdminDriverStatus.pending;
  }

  @override
  void dispose() {
    _name.dispose();
    _identification.dispose();
    _phone.dispose();
    _email.dispose();
    _brand.dispose();
    _model.dispose();
    _plate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.driver == null ? 'Registrar conductor' : 'Editar conductor',
      ),
      content: SizedBox(
        width: 620,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nombres y apellidos',
                  ),
                  validator: _required,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _identification,
                  decoration: const InputDecoration(
                    labelText: 'Identificación',
                  ),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    return text.length < 5
                        ? 'Ingresa una identificación válida.'
                        : null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Teléfono'),
                  validator: (value) {
                    final digits = value?.replaceAll(RegExp(r'\D'), '') ?? '';
                    return digits.length < 7 || digits.length > 15
                        ? 'Ingresa un teléfono válido.'
                        : null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    return RegExp(r'^.+@.+\..+$').hasMatch(email)
                        ? null
                        : 'Ingresa un correo válido.';
                  },
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _brand,
                        decoration: const InputDecoration(labelText: 'Marca'),
                        validator: _required,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _model,
                        decoration: const InputDecoration(labelText: 'Modelo'),
                        validator: _required,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _plate,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(labelText: 'Placa'),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    return text.length < 5 ? 'Ingresa una placa válida.' : null;
                  },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<AdminDriverStatus>(
                  initialValue: _status,
                  decoration: const InputDecoration(labelText: 'Estado'),
                  items: const [
                    DropdownMenuItem(
                      value: AdminDriverStatus.pending,
                      child: Text('Pendiente'),
                    ),
                    DropdownMenuItem(
                      value: AdminDriverStatus.active,
                      child: Text('Habilitado'),
                    ),
                    DropdownMenuItem(
                      value: AdminDriverStatus.inactive,
                      child: Text('Deshabilitado'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _status = value);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Guardar')),
      ],
    );
  }

  String? _required(String? value) {
    return value == null || value.trim().isEmpty
        ? 'Este campo es obligatorio.'
        : null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    Navigator.pop(
      context,
      AdminDriver(
        id: widget.driver?.id ?? 'driver-$now.microsecondsSinceEpoch',
        fullName: _name.text.trim(),
        identification: _identification.text.trim(),
        phone: _phone.text.trim(),
        email: _email.text.trim().toLowerCase(),
        vehicleType: widget.vehicleType,
        brand: _brand.text.trim(),
        model: _model.text.trim(),
        plate: _plate.text.trim().toUpperCase(),
        registeredAt: widget.driver?.registeredAt ?? now,
        status: _status,
      ),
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
