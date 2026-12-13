import '../../../driver/domain/entities/vehicle.dart';
import '../../../tracking/domain/entities/driver_location.dart';
import '../../domain/entities/ride_request.dart';
import '../models/ride_request_model.dart';
import 'ride_remote_data_source.dart';

class UnsupportedRideDataSource implements RideRemoteDataSource {
  const UnsupportedRideDataSource();

  StateError _configurationError() => StateError(
        'Configura Supabase para solicitar transporte.',
      );

  @override
  Future<RideRequestModel> createRideRequest(RideRequestModel request) async =>
      throw _configurationError();

  @override
  Future<void> cancelRideRequest(String requestId) async =>
      throw _configurationError();

  @override
  Future<RideRequestModel> acceptRideRequest(String requestId) async =>
      throw _configurationError();

  @override
  Future<void> updateRideStatus(String requestId, RideStatus status) async =>
      throw _configurationError();

  @override
  Future<RideRequestModel?> getRideRequest(String requestId) async =>
      throw _configurationError();

  @override
  Future<RideRequestModel?> getActiveRideForUser(
    String userId, {
    required bool asDriver,
  }) async =>
      throw _configurationError();

  @override
  Stream<RideRequestModel> watchRideRequest(String requestId) =>
      Stream.error(_configurationError());

  @override
  Stream<List<RideRequestModel>> watchSearchingRides(VehicleType type) =>
      Stream.error(_configurationError());

  @override
  Stream<DriverLocation> watchDriverLocation(String driverId) =>
      Stream.error(_configurationError());

  @override
  Future<bool> getDriverAvailability(String driverId) async =>
      throw _configurationError();

  @override
  Future<void> setDriverAvailability(String driverId, bool isAvailable) async =>
      throw _configurationError();

  @override
  Future<Vehicle?> getActiveVehicle(String driverId) async =>
      throw _configurationError();

  @override
  Future<void> updateDriverLocation(DriverLocation location) async =>
      throw _configurationError();
}
