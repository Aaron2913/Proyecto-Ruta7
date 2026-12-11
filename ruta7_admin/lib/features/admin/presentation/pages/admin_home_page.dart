import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/repositories/local_admin_repository.dart';
import '../providers/admin_controller.dart';
import 'admin_clients_page.dart';
import 'admin_dashboard_page.dart';
import 'admin_drivers_page.dart';
import 'admin_requests_page.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key, this.controller, this.onLogout});

  final AdminController? controller;
  final VoidCallback? onLogout;

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  int _selectedIndex = 0;
  late final AdminController _controller;
  late final bool _ownsController;

  static const _titles = ['Resumen', 'Taxistas', 'Clientes', 'Solicitudes'];

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ??
        AdminController(repository: LocalAdminRepository());
    _controller.load();
  }

  @override
  void dispose() {
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      AdminDashboardPage(controller: _controller, onNavigate: _selectTab),
      AdminDriversPage(controller: _controller),
      AdminClientsPage(controller: _controller),
      AdminRequestsPage(controller: _controller),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              _titles[_selectedIndex],
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              if (widget.onLogout != null)
                IconButton(
                  tooltip: 'Cerrar sesión',
                  onPressed: widget.onLogout,
                  icon: const Icon(Icons.logout_rounded),
                ),
            ],
          ),
          body: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              if (_controller.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              return Row(
                children: [
                  if (isDesktop)
                    NavigationRail(
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: _selectTab,
                      labelType: NavigationRailLabelType.all,
                      indicatorColor: AppColors.greenLight,
                      leading: const Padding(
                        padding: EdgeInsets.only(bottom: 20),
                        child: Icon(
                          Icons.admin_panel_settings_rounded,
                          color: AppColors.green,
                          size: 34,
                        ),
                      ),
                      destinations: const [
                        NavigationRailDestination(
                          icon: Icon(Icons.dashboard_outlined),
                          selectedIcon: Icon(Icons.dashboard_rounded),
                          label: Text('Resumen'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.local_taxi_outlined),
                          selectedIcon: Icon(Icons.local_taxi_rounded),
                          label: Text('Taxistas'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.people_outline_rounded),
                          selectedIcon: Icon(Icons.people_rounded),
                          label: Text('Clientes'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.assignment_outlined),
                          selectedIcon: Icon(Icons.assignment_rounded),
                          label: Text('Solicitudes'),
                        ),
                      ],
                    ),
                  Expanded(
                    child: IndexedStack(index: _selectedIndex, children: pages),
                  ),
                ],
              );
            },
          ),
          bottomNavigationBar: isDesktop
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _selectTab,
                  indicatorColor: AppColors.greenLight,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(Icons.dashboard_rounded),
                      label: 'Resumen',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.local_taxi_outlined),
                      selectedIcon: Icon(Icons.local_taxi_rounded),
                      label: 'Taxistas',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.people_outline_rounded),
                      selectedIcon: Icon(Icons.people_rounded),
                      label: 'Clientes',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.assignment_outlined),
                      selectedIcon: Icon(Icons.assignment_rounded),
                      label: 'Solicitudes',
                    ),
                  ],
                ),
        );
      },
    );
  }
}
