import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/presentation/pages/admin_auth_gate.dart';

void main() {
  runApp(const MacaraAdminApp());
}

class MacaraAdminApp extends StatelessWidget {
  const MacaraAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Macará Movilidad · Administración',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AdminAuthGate(),
    );
  }
}
