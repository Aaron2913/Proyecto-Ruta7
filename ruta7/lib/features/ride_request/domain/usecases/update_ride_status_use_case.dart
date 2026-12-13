import '../entities/ride_request.dart';
import '../repositories/ride_repository.dart';

class UpdateRideStatusUseCase {
  const UpdateRideStatusUseCase(this._repository);

  final RideRepository _repository;

  Future<void> call(String rideId, RideStatus status) =>
      _repository.updateRideStatus(rideId, status);
}
