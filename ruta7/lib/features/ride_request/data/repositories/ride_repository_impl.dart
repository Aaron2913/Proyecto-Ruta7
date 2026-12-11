import '../../domain/entities/ride_request.dart';
import '../../domain/repositories/ride_repository.dart';
import '../datasources/ride_remote_data_source.dart';
import '../models/ride_request_model.dart';

class RideRepositoryImpl implements RideRepository {
  const RideRepositoryImpl(this._remoteDataSource);

  final RideRemoteDataSource _remoteDataSource;

  @override
  Future<void> createRideRequest(RideRequest request) {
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
    );

    return _remoteDataSource.createRideRequest(model);
  }

  @override
  Future<void> cancelRideRequest(String requestId) {
    return _remoteDataSource.cancelRideRequest(requestId);
  }
}
