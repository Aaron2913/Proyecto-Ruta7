import '../entities/ride_request.dart';
import '../repositories/ride_repository.dart';

class WatchRideUseCase {
  const WatchRideUseCase(this._repository);

  final RideRepository _repository;

  Stream<RideRequest> call(String rideId) =>
      _repository.watchRideRequest(rideId);
}
