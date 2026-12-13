import '../../../driver/domain/entities/vehicle.dart';
import '../../../tracking/domain/entities/driver_location.dart';
import '../../domain/entities/ride_request.dart';
import '../../domain/repositories/ride_repository.dart';
import '../datasources/ride_remote_data_source.dart';
import '../models/ride_request_model.dart';

class RideRepositoryImpl implements RideRepository {
  const RideRepositoryImpl(this._remoteDataSource);

  final RideRemoteDataSource _remoteDataSource;

  @override
  Future<RideRequest> createRideRequest(RideRequest request) async {
    final model = RideRequestModel(
      id: request.id,
      customerId: request.customerId,
      driverId: request.driverId,
      vehicleType: request.vehicleType,
      pickupLatitude: request.pickupLatitude,
      pickupLongitude: request.pickupLongitude,
      destination: request.destination,
      status: request.status,
      createdAt: request.createdAt,
      driverName: request.driverName,
      driverPhone: request.driverPhone,
      vehiclePlate: request.vehiclePlate,
      customerName: request.customerName,
    );

    return _remoteDataSource.createRideRequest(model);
  }

  @override
  Future<void> cancelRideRequest(String requestId) {
    return _remoteDataSource.cancelRideRequest(requestId);
  }

  @override
  Future<RideRequest> acceptRideRequest(String requestId) =>
      _remoteDataSource.acceptRideRequest(requestId);

  @override
  Future<void> updateRideStatus(String requestId, RideStatus status) =>
      _remoteDataSource.updateRideStatus(requestId, status);

  @override
  Future<RideRequest?> getRideRequest(String requestId) =>
      _remoteDataSource.getRideRequest(requestId);

  @override
  Future<RideRequest?> getActiveRideForUser(
    String userId, {
    required bool asDriver,
  }) =>
      _remoteDataSource.getActiveRideForUser(userId, asDriver: asDriver);

  @override
  Stream<RideRequest> watchRideRequest(String requestId) =>
      _remoteDataSource.watchRideRequest(requestId);

  @override
  Stream<List<RideRequest>> watchSearchingRides(VehicleType type) =>
      _remoteDataSource.watchSearchingRides(type);

  @override
  Stream<DriverLocation> watchDriverLocation(String driverId) =>
      _remoteDataSource.watchDriverLocation(driverId);

  @override
  Future<bool> getDriverAvailability(String driverId) =>
      _remoteDataSource.getDriverAvailability(driverId);

  @override
  Future<void> setDriverAvailability(String driverId, bool isAvailable) =>
      _remoteDataSource.setDriverAvailability(driverId, isAvailable);

  @override
  Future<Vehicle?> getActiveVehicle(String driverId) =>
      _remoteDataSource.getActiveVehicle(driverId);

  @override
  Future<void> updateDriverLocation(DriverLocation location) =>
      _remoteDataSource.updateDriverLocation(location);
}
