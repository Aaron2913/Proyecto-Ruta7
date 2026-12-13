import '../entities/ride_request.dart';
import '../repositories/ride_repository.dart';

class AcceptRideUseCase {
  const AcceptRideUseCase(this._repository);

  final RideRepository _repository;

  Future<RideRequest> call(String rideId) =>
      _repository.acceptRideRequest(rideId);
}
