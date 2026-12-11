import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/admin_entities.dart';
import '../../domain/repositories/admin_repository.dart';

class LocalAdminRepository implements AdminRepository {
  LocalAdminRepository({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  static const _clientsKey = 'ruta7_admin_clients';
  static const _driversKey = 'ruta7_admin_drivers';
  static const _requestsKey = 'ruta7_admin_requests';

  @override
  Future<List<AdminClient>> getClients() async {
    final json = await _preferences.getString(_clientsKey);
    return _decodeList(json, AdminClient.fromJson);
  }

  @override
  Future<void> saveClient(AdminClient client) async {
    final clients = await getClients();
    final index = clients.indexWhere((item) => item.id == client.id);
    if (index == -1) {
      clients.add(client);
    } else {
      clients[index] = client;
    }
    await _preferences.setString(
      _clientsKey,
      jsonEncode(clients.map((item) => item.toJson()).toList()),
    );
  }

  @override
  Future<void> deleteClient(String id) async {
    final clients = await getClients();
    await _preferences.setString(
      _clientsKey,
      jsonEncode(
        clients
            .where((item) => item.id != id)
            .map((item) => item.toJson())
            .toList(),
      ),
    );
  }

  @override
  Future<List<AdminDriver>> getDrivers() async {
    final json = await _preferences.getString(_driversKey);
    return _decodeList(json, AdminDriver.fromJson);
  }

  @override
  Future<void> saveDriver(AdminDriver driver) async {
    final drivers = await getDrivers();
    final index = drivers.indexWhere((item) => item.id == driver.id);
    if (index == -1) {
      drivers.add(driver);
    } else {
      drivers[index] = driver;
    }
    await _preferences.setString(
      _driversKey,
      jsonEncode(drivers.map((item) => item.toJson()).toList()),
    );
  }

  @override
  Future<void> deleteDriver(String id) async {
    final drivers = await getDrivers();
    await _preferences.setString(
      _driversKey,
      jsonEncode(
        drivers
            .where((item) => item.id != id)
            .map((item) => item.toJson())
            .toList(),
      ),
    );
  }

  @override
  Future<List<AdminRideRequest>> getRideRequests() async {
    final json = await _preferences.getString(_requestsKey);
    return _decodeList(json, AdminRideRequest.fromJson);
  }

  @override
  Future<void> saveRideRequest(AdminRideRequest request) async {
    final requests = await getRideRequests();
    final index = requests.indexWhere((item) => item.id == request.id);
    if (index == -1) {
      requests.add(request);
    } else {
      requests[index] = request;
    }
    await _preferences.setString(
      _requestsKey,
      jsonEncode(requests.map((item) => item.toJson()).toList()),
    );
  }

  List<T> _decodeList<T>(
    String? json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (json == null || json.isEmpty) return [];
    final decoded = jsonDecode(json) as List<dynamic>;
    return decoded
        .map((item) => fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
