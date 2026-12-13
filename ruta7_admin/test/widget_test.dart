import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:macara_admin/features/admin/domain/entities/admin_entities.dart';
import 'package:macara_admin/features/admin/domain/repositories/admin_repository.dart';
import 'package:macara_admin/features/admin/presentation/pages/admin_home_page.dart';
import 'package:macara_admin/features/admin/presentation/providers/admin_controller.dart';
import 'package:macara_admin/features/auth/domain/entities/admin_account.dart';
import 'package:macara_admin/features/auth/domain/repositories/admin_auth_repository.dart';
import 'package:macara_admin/features/auth/presentation/pages/admin_auth_gate.dart';
import 'package:macara_admin/features/auth/presentation/providers/admin_auth_controller.dart';

void main() {
  testWidgets('El panel permite navegar y registrar un cliente', (
    tester,
  ) async {
    final repository = _FakeAdminRepository();
    final controller = AdminController(repository: repository);
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(home: AdminHomePage(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Resumen operativo'), findsOneWidget);

    await tester.tap(find.text('Clientes').last);
    await tester.pumpAndSettle();
    expect(find.text('Administración de clientes'), findsOneWidget);

    await tester.tap(find.text('Nuevo cliente'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Juan Pérez');
    await tester.enterText(fields.at(1), '0991234567');
    await tester.enterText(fields.at(2), 'juan@example.com');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Juan Pérez'), findsOneWidget);
    expect(repository.clients.length, 1);
  });

  testWidgets('La primera cuenta administrativa puede crearse', (tester) async {
    final authRepository = _FakeAdminAuthRepository();
    final adminRepository = _FakeAdminRepository();
    final adminController = AdminController(repository: adminRepository);
    final authController = AdminAuthController(repository: authRepository);
    await authController.load();

    await tester.pumpWidget(
      MaterialApp(
        home: AdminAuthGate(
          controller: authController,
          adminController: adminController,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Crear cuenta administrativa'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Administrador Ruta 7');
    await tester.enterText(fields.at(1), 'admin@example.com');
    await tester.enterText(fields.at(2), 'ClaveSegura123');
    await tester.enterText(fields.at(3), 'ClaveSegura123');
    await tester.ensureVisible(find.text('Crear cuenta'));
    await tester.tap(find.text('Crear cuenta'));
    await tester.pumpAndSettle();

    expect(find.text('Resumen operativo'), findsOneWidget);
    expect(authRepository.account?.email, 'admin@example.com');
  });

  testWidgets('Una cuenta existente puede iniciar sesión', (tester) async {
    final authRepository = _FakeAdminAuthRepository()
      ..account = const AdminAccount(
        id: 'admin-1',
        fullName: 'Administrador Ruta 7',
        email: 'admin@example.com',
      )
      ..password = 'ClaveSegura123';
    final adminController = AdminController(repository: _FakeAdminRepository());
    final authController = AdminAuthController(repository: authRepository);
    await authController.load();

    await tester.pumpWidget(
      MaterialApp(
        home: AdminAuthGate(
          controller: authController,
          adminController: adminController,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Acceso administrativo'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'admin@example.com');
    await tester.enterText(fields.at(1), 'ClaveSegura123');
    await tester.ensureVisible(find.text('Ingresar al panel'));
    await tester.tap(find.text('Ingresar al panel'));
    await tester.pumpAndSettle();

    expect(find.text('Resumen operativo'), findsOneWidget);
  });
}

class _FakeAdminRepository implements AdminRepository {
  final List<AdminClient> clients = [];
  final List<AdminDriver> drivers = [];
  final List<AdminRideRequest> requests = [];

  @override
  Future<List<AdminClient>> getClients() async => List.of(clients);

  @override
  Future<void> saveClient(AdminClient client) async {
    final index = clients.indexWhere((item) => item.id == client.id);
    if (index == -1) {
      clients.add(client);
    } else {
      clients[index] = client;
    }
  }

  @override
  Future<void> deleteClient(String id) async {
    clients.removeWhere((item) => item.id == id);
  }

  @override
  Future<List<AdminDriver>> getDrivers() async => List.of(drivers);

  @override
  Future<void> saveDriver(AdminDriver driver) async {
    final index = drivers.indexWhere((item) => item.id == driver.id);
    if (index == -1) {
      drivers.add(driver);
    } else {
      drivers[index] = driver;
    }
  }

  @override
  Future<void> deleteDriver(String id) async {
    drivers.removeWhere((item) => item.id == id);
  }

  @override
  Future<List<AdminRideRequest>> getRideRequests() async => List.of(requests);

  @override
  Future<void> saveRideRequest(AdminRideRequest request) async {
    final index = requests.indexWhere((item) => item.id == request.id);
    if (index == -1) {
      requests.add(request);
    } else {
      requests[index] = request;
    }
  }
}

class _FakeAdminAuthRepository implements AdminAuthRepository {
  AdminAccount? account;
  AdminAccount? currentAccount;
  String? password;

  @override
  Future<bool> hasAdminAccount() async => account != null;

  @override
  Future<AdminAccount?> getCurrentAccount() async => currentAccount;

  @override
  Future<AdminAccount> createAdminAccount({
    required String fullName,
    required String email,
    required String password,
  }) async {
    account = AdminAccount(id: 'admin-1', fullName: fullName, email: email);
    this.password = password;
    currentAccount = account;
    return account!;
  }

  @override
  Future<AdminAccount> signIn({
    required String email,
    required String password,
  }) async {
    if (account?.email != email || this.password != password) {
      throw Exception('Credenciales incorrectas');
    }
    currentAccount = account;
    return account!;
  }

  @override
  Future<void> signOut() async {
    currentAccount = null;
  }
}
