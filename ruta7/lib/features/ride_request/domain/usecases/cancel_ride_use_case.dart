import '../repositories/ride_repository.dart';

class CancelRideUseCase {
  const CancelRideUseCase(this._repository);

  final RideRepository _repository;

  Future<void> call(String rideId) => _repository.cancelRideRequest(rideId);
}
