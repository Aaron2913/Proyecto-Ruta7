import 'package:flutter/material.dart';

import '../../../admin/presentation/providers/admin_controller.dart';
import '../../../admin/presentation/pages/admin_home_page.dart';
import '../../data/repositories/local_admin_auth_repository.dart';
import '../providers/admin_auth_controller.dart';
import 'admin_login_page.dart';

class AdminAuthGate extends StatefulWidget {
  const AdminAuthGate({super.key, this.controller, this.adminController});

  final AdminAuthController? controller;
  final AdminController? adminController;

  @override
  State<AdminAuthGate> createState() => _AdminAuthGateState();
}

class _AdminAuthGateState extends State<AdminAuthGate> {
  late final AdminAuthController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ??
        AdminAuthController(repository: LocalAdminAuthRepository());
    _controller.load();
  }

  @override
  void dispose() {
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        if (_controller.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (_controller.account == null) {
          return AdminLoginPage(controller: _controller);
        }
        return AdminHomePage(
          controller: widget.adminController,
          onLogout: _controller.signOut,
        );
      },
    );
  }
}
