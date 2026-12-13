import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/admin_entities.dart';
import '../providers/admin_controller.dart';
import '../widgets/admin_status_chip.dart';
import '../widgets/admin_ui.dart';

class AdminClientsPage extends StatefulWidget {
  const AdminClientsPage({super.key, required this.controller});

  final AdminController controller;

  @override
  State<AdminClientsPage> createState() => _AdminClientsPageState();
}

class _AdminClientsPageState extends State<AdminClientsPage> {
  String _query = '';
  AdminClientStatus? _status;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final query = _query.trim().toLowerCase();
        final clients = widget.controller.clients.where((client) {
          final matchesQuery =
              query.isEmpty ||
              client.fullName.toLowerCase().contains(query) ||
              client.phone.contains(query) ||
              client.email.toLowerCase().contains(query);
          final matchesStatus = _status == null || client.status == _status;
          return matchesQuery && matchesStatus;
        }).toList();

        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _Header(onAdd: () => _openForm(context)),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: 360,
                  child: TextField(
                    onChanged: (value) => setState(() => _query = value),
                    decoration: const InputDecoration(
                      hintText: 'Buscar por nombre, teléfono o correo',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                ),
                DropdownButtonFormField<AdminClientStatus?>(
                  initialValue: _status,
                  decoration: const InputDecoration(
                    labelText: 'Estado',
                    constraints: BoxConstraints(minWidth: 180),
                  ),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('Todos')),
                    DropdownMenuItem(
                      value: AdminClientStatus.active,
                      child: Text('Habilitados'),
                    ),
                    DropdownMenuItem(
                      value: AdminClientStatus.disabled,
                      child: Text('Deshabilitados'),
                    ),
                  ],
                  onChanged: (value) => setState(() => _status = value),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (clients.isEmpty)
              AdminEmptyState(
                message: widget.controller.clients.isEmpty
                    ? 'Todavía no hay clientes registrados.'
                    : 'No se encontraron clientes con esos filtros.',
                action: widget.controller.clients.isEmpty
                    ? FilledButton.icon(
                        onPressed: () => _openForm(context),
                        icon: const Icon(Icons.person_add_alt_1_rounded),
                        label: const Text('Registrar cliente'),
                      )
                    : null,
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 900) {
                    return _ClientsTable(
                      clients: clients,
                      onDetails: (client) => _showDetails(context, client),
                      onEdit: (client) => _openForm(context, client: client),
                      onToggle: (client) => _toggle(context, client),
                      onDelete: (client) => _delete(context, client),
                    );
                  }
                  return Column(
                    children: clients
                        .map(
                          (client) => _ClientCard(
                            client: client,
                            onDetails: () => _showDetails(context, client),
                            onEdit: () => _openForm(context, client: client),
                            onToggle: () => _toggle(context, client),
                            onDelete: () => _delete(context, client),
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

  Future<void> _openForm(BuildContext context, {AdminClient? client}) async {
    final result = await showDialog<AdminClient>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _ClientFormDialog(client: client),
    );
    if (result == null || !context.mounted) return;
    final success = client == null
        ? await widget.controller.createClient(result)
        : await widget.controller.updateClient(result);
    if (!context.mounted) return;
    showAdminSnack(
      context,
      success
          ? client == null
                ? 'Cliente registrado correctamente.'
                : 'Cliente actualizado correctamente.'
          : widget.controller.error ?? 'No se pudo guardar el cliente.',
      error: !success,
    );
  }

  Future<void> _toggle(BuildContext context, AdminClient client) async {
    final status = client.status == AdminClientStatus.active
        ? AdminClientStatus.disabled
        : AdminClientStatus.active;
    final success = await widget.controller.updateClient(
      client.copyWith(status: status),
    );
    if (!context.mounted) return;
    showAdminSnack(
      context,
      success
          ? status == AdminClientStatus.active
                ? 'Cliente habilitado.'
                : 'Cliente deshabilitado.'
          : widget.controller.error ?? 'No se pudo actualizar el cliente.',
      error: !success,
    );
  }

  Future<void> _delete(BuildContext context, AdminClient client) async {
    final confirmed = await showAdminConfirm(
      context,
      title: 'Eliminar cliente',
      message:
          '¿Eliminar a ${client.fullName}? Esta acción no se puede deshacer.',
      confirmLabel: 'Eliminar',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final success = await widget.controller.deleteClient(client.id);
    if (!context.mounted) return;
    showAdminSnack(
      context,
      success
          ? 'Cliente eliminado.'
          : widget.controller.error ?? 'No se pudo eliminar el cliente.',
      error: !success,
    );
  }

  void _showDetails(BuildContext context, AdminClient client) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Detalles del cliente'),
        content: SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailRow(label: 'Nombre', value: client.fullName),
              _DetailRow(label: 'Teléfono', value: client.phone),
              _DetailRow(label: 'Correo', value: client.email),
              _DetailRow(
                label: 'Registro',
                value: formatDateTime(client.registeredAt),
              ),
              _DetailRow(
                label: 'Estado',
                value: clientStatusLabel(client.status),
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
  const _Header({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Administración de clientes',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              SizedBox(height: 5),
              Text(
                'Registra, consulta, actualiza y controla el acceso de clientes.',
                style: TextStyle(color: AppColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        FilledButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.person_add_alt_1_rounded),
          label: const Text('Nuevo cliente'),
        ),
      ],
    );
  }
}

class _ClientsTable extends StatelessWidget {
  const _ClientsTable({
    required this.clients,
    required this.onDetails,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  final List<AdminClient> clients;
  final ValueChanged<AdminClient> onDetails;
  final ValueChanged<AdminClient> onEdit;
  final ValueChanged<AdminClient> onToggle;
  final ValueChanged<AdminClient> onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Nombre')),
            DataColumn(label: Text('Teléfono')),
            DataColumn(label: Text('Correo')),
            DataColumn(label: Text('Registro')),
            DataColumn(label: Text('Estado')),
            DataColumn(label: Text('Acciones')),
          ],
          rows: clients.map((client) {
            final status = clientStatusLabel(client.status);
            return DataRow(
              cells: [
                DataCell(Text(client.fullName)),
                DataCell(Text(client.phone)),
                DataCell(Text(client.email)),
                DataCell(Text(formatDate(client.registeredAt))),
                DataCell(
                  AdminStatusChip(label: status, color: statusColor(status)),
                ),
                DataCell(
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'details':
                          onDetails(client);
                          break;
                        case 'edit':
                          onEdit(client);
                          break;
                        case 'toggle':
                          onToggle(client);
                          break;
                        case 'delete':
                          onDelete(client);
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
                          client.status == AdminClientStatus.active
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

class _ClientCard extends StatelessWidget {
  const _ClientCard({
    required this.client,
    required this.onDetails,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  final AdminClient client;
  final VoidCallback onDetails;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final status = clientStatusLabel(client.status);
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
                    client.fullName,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
                AdminStatusChip(label: status, color: statusColor(status)),
              ],
            ),
            const SizedBox(height: 8),
            Text(client.phone),
            Text(client.email, style: const TextStyle(color: AppColors.muted)),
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

class _ClientFormDialog extends StatefulWidget {
  const _ClientFormDialog({this.client});

  final AdminClient? client;

  @override
  State<_ClientFormDialog> createState() => _ClientFormDialogState();
}

class _ClientFormDialogState extends State<_ClientFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late AdminClientStatus _status;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.client?.fullName);
    _phone = TextEditingController(text: widget.client?.phone);
    _email = TextEditingController(text: widget.client?.email);
    _status = widget.client?.status ?? AdminClientStatus.active;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.client == null ? 'Registrar cliente' : 'Editar cliente',
      ),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nombre completo'),
                validator: (value) => value == null || value.trim().length < 3
                    ? 'Ingresa un nombre válido.'
                    : null,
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
              DropdownButtonFormField<AdminClientStatus>(
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Estado'),
                items: const [
                  DropdownMenuItem(
                    value: AdminClientStatus.active,
                    child: Text('Habilitado'),
                  ),
                  DropdownMenuItem(
                    value: AdminClientStatus.disabled,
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
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Guardar')),
      ],
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    Navigator.pop(
      context,
      AdminClient(
        id: widget.client?.id ?? 'client-$now.microsecondsSinceEpoch',
        fullName: _name.text.trim(),
        phone: _phone.text.trim(),
        email: _email.text.trim().toLowerCase(),
        registeredAt: widget.client?.registeredAt ?? now,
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
            width: 90,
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
