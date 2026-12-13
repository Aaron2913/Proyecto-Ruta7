import '../entities/ride_request.dart';
import '../repositories/ride_repository.dart';

class WatchSearchingRidesUseCase {
  const WatchSearchingRidesUseCase(this._repository);

  final RideRepository _repository;

  Stream<List<RideRequest>> call(VehicleType type) =>
      _repository.watchSearchingRides(type);
}
