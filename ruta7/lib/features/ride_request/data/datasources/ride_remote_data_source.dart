import '../models/ride_request_model.dart';
import '../../../tracking/domain/entities/driver_location.dart';
import '../../../driver/domain/entities/vehicle.dart';
import '../../domain/entities/ride_request.dart';

abstract interface class RideRemoteDataSource {
  Future<RideRequestModel> createRideRequest(RideRequestModel request);
  Future<void> cancelRideRequest(String requestId);
  Future<RideRequestModel> acceptRideRequest(String requestId);
  Future<void> updateRideStatus(String requestId, RideStatus status);
  Future<RideRequestModel?> getRideRequest(String requestId);
  Future<RideRequestModel?> getActiveRideForUser(
    String userId, {
    required bool asDriver,
  });
  Stream<RideRequestModel> watchRideRequest(String requestId);
  Stream<List<RideRequestModel>> watchSearchingRides(VehicleType type);
  Stream<DriverLocation> watchDriverLocation(String driverId);
  Future<bool> getDriverAvailability(String driverId);
  Future<void> setDriverAvailability(String driverId, bool isAvailable);
  Future<Vehicle?> getActiveVehicle(String driverId);
  Future<void> updateDriverLocation(DriverLocation location);
}
