import '../entities/admin_entities.dart';

abstract interface class AdminRepository {
  Future<List<AdminClient>> getClients();
  Future<void> saveClient(AdminClient client);
  Future<void> deleteClient(String id);

  Future<List<AdminDriver>> getDrivers();
  Future<void> saveDriver(AdminDriver driver);
  Future<void> deleteDriver(String id);

  Future<List<AdminRideRequest>> getRideRequests();
  Future<void> saveRideRequest(AdminRideRequest request);
}
