import '../entities/ride_request.dart';
import '../../../tracking/domain/entities/driver_location.dart';
import '../../../driver/domain/entities/vehicle.dart';

abstract interface class RideRepository {
  Future<RideRequest> createRideRequest(RideRequest request);
  Future<void> cancelRideRequest(String requestId);
  Future<RideRequest> acceptRideRequest(String requestId);
  Future<void> updateRideStatus(String requestId, RideStatus status);
  Future<RideRequest?> getRideRequest(String requestId);
  Future<RideRequest?> getActiveRideForUser(
    String userId, {
    required bool asDriver,
  });
  Stream<RideRequest> watchRideRequest(String requestId);
  Stream<List<RideRequest>> watchSearchingRides(VehicleType type);
  Stream<DriverLocation> watchDriverLocation(String driverId);
  Future<bool> getDriverAvailability(String driverId);
  Future<void> setDriverAvailability(String driverId, bool isAvailable);
  Future<Vehicle?> getActiveVehicle(String driverId);
  Future<void> updateDriverLocation(DriverLocation location);
}
