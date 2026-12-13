import '../models/ride_request_model.dart';
import 'ride_remote_data_source.dart';
import '../../../tracking/domain/entities/driver_location.dart';
import '../../../driver/domain/entities/vehicle.dart';
import '../../domain/entities/ride_request.dart';

class MockRideDataSource implements RideRemoteDataSource {
  const MockRideDataSource();

  Never _unsupported() => throw UnsupportedError(
        'MockRideDataSource solo está disponible para pruebas.',
      );

  @override
  Future<RideRequestModel> createRideRequest(RideRequestModel request) async =>
      _unsupported();

  @override
  Future<void> cancelRideRequest(String requestId) async => _unsupported();

  @override
  Future<RideRequestModel> acceptRideRequest(String requestId) async =>
      _unsupported();

  @override
  Future<void> updateRideStatus(String requestId, RideStatus status) async =>
      _unsupported();

  @override
  Future<RideRequestModel?> getRideRequest(String requestId) async =>
      _unsupported();

  @override
  Future<RideRequestModel?> getActiveRideForUser(
    String userId, {
    required bool asDriver,
  }) async =>
      _unsupported();

  @override
  Stream<RideRequestModel> watchRideRequest(String requestId) =>
      Stream.error(UnsupportedError('MockRideDataSource solo está disponible para pruebas.'));

  @override
  Stream<List<RideRequestModel>> watchSearchingRides(VehicleType type) =>
      Stream.error(UnsupportedError('MockRideDataSource solo está disponible para pruebas.'));

  @override
  Stream<DriverLocation> watchDriverLocation(String driverId) =>
      Stream.error(UnsupportedError('MockRideDataSource solo está disponible para pruebas.'));

  @override
  Future<bool> getDriverAvailability(String driverId) async => _unsupported();

  @override
  Future<void> setDriverAvailability(String driverId, bool isAvailable) async =>
      _unsupported();

  @override
  Future<Vehicle?> getActiveVehicle(String driverId) async => _unsupported();

  @override
  Future<void> updateDriverLocation(DriverLocation location) async =>
      _unsupported();
}
