import 'package:flutter/foundation.dart';

import '../../domain/entities/admin_entities.dart';
import '../../domain/repositories/admin_repository.dart';

class AdminController extends ChangeNotifier {
  AdminController({required AdminRepository repository})
    : _repository = repository;

  final AdminRepository _repository;

  List<AdminClient> clients = [];
  List<AdminDriver> drivers = [];
  List<AdminRideRequest> requests = [];
  bool isLoading = true;
  String? error;

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _repository.getClients(),
        _repository.getDrivers(),
        _repository.getRideRequests(),
      ]);
      clients = results[0] as List<AdminClient>;
      drivers = results[1] as List<AdminDriver>;
      requests = results[2] as List<AdminRideRequest>;
    } catch (e) {
      error = 'No se pudieron cargar los datos.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createClient(AdminClient client) async {
    final normalizedEmail = client.email.trim().toLowerCase();
    final duplicate = clients.any(
      (item) =>
          item.email.toLowerCase() == normalizedEmail ||
          item.phone == client.phone,
    );
    if (duplicate) {
      error = 'Ya existe un cliente con ese correo o teléfono.';
      notifyListeners();
      return false;
    }
    return _saveClient(client);
  }

  Future<bool> updateClient(AdminClient client) async {
    final normalizedEmail = client.email.trim().toLowerCase();
    final duplicate = clients.any(
      (item) =>
          item.id != client.id &&
          (item.email.toLowerCase() == normalizedEmail ||
              item.phone == client.phone),
    );
    if (duplicate) {
      error = 'Ya existe otro cliente con ese correo o teléfono.';
      notifyListeners();
      return false;
    }
    return _saveClient(client);
  }

  Future<bool> deleteClient(String id) async {
    if (requests.any((item) => item.clientId == id)) {
      error =
          'No se puede eliminar el cliente porque tiene solicitudes asociadas.';
      notifyListeners();
      return false;
    }
    try {
      await _repository.deleteClient(id);
      clients = clients.where((item) => item.id != id).toList();
      error = null;
      notifyListeners();
      return true;
    } catch (_) {
      error = 'No se pudo eliminar el cliente.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> createDriver(AdminDriver driver) async {
    final duplicate = drivers.any(
      (item) =>
          item.identification == driver.identification ||
          item.plate.toLowerCase() == driver.plate.toLowerCase() ||
          item.email.toLowerCase() == driver.email.toLowerCase(),
    );
    if (duplicate) {
      error = 'Ya existe un conductor con esa identificación, placa o correo.';
      notifyListeners();
      return false;
    }
    return _saveDriver(driver);
  }

  Future<bool> updateDriver(AdminDriver driver) async {
    final duplicate = drivers.any(
      (item) =>
          item.id != driver.id &&
          (item.identification == driver.identification ||
              item.plate.toLowerCase() == driver.plate.toLowerCase() ||
              item.email.toLowerCase() == driver.email.toLowerCase()),
    );
    if (duplicate) {
      error =
          'Ya existe otro conductor con esa identificación, placa o correo.';
      notifyListeners();
      return false;
    }
    return _saveDriver(driver);
  }

  Future<bool> deleteDriver(String id) async {
    if (requests.any((item) => item.driverId == id)) {
      error =
          'No se puede eliminar el conductor porque tiene carreras asociadas.';
      notifyListeners();
      return false;
    }
    try {
      await _repository.deleteDriver(id);
      drivers = drivers.where((item) => item.id != id).toList();
      error = null;
      notifyListeners();
      return true;
    } catch (_) {
      error = 'No se pudo eliminar el conductor.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateRideRequestStatus(
    String id,
    AdminRideRequestStatus status,
  ) async {
    final index = requests.indexWhere((item) => item.id == id);
    if (index == -1) return false;
    final updated = requests[index].copyWith(status: status);
    try {
      await _repository.saveRideRequest(updated);
      requests[index] = updated;
      error = null;
      notifyListeners();
      return true;
    } catch (_) {
      error = 'No se pudo actualizar la solicitud.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> _saveClient(AdminClient client) async {
    try {
      await _repository.saveClient(client);
      final index = clients.indexWhere((item) => item.id == client.id);
      if (index == -1) {
        clients = [...clients, client];
      } else {
        clients = [...clients]..[index] = client;
      }
      error = null;
      notifyListeners();
      return true;
    } catch (_) {
      error = 'No se pudo guardar el cliente.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> _saveDriver(AdminDriver driver) async {
    try {
      await _repository.saveDriver(driver);
      final index = drivers.indexWhere((item) => item.id == driver.id);
      if (index == -1) {
        drivers = [...drivers, driver];
      } else {
        drivers = [...drivers]..[index] = driver;
      }
      error = null;
      notifyListeners();
      return true;
    } catch (_) {
      error = 'No se pudo guardar el conductor.';
      notifyListeners();
      return false;
    }
  }
}
