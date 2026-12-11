import '../entities/location_entity.dart';
import '../repositories/location_repository.dart';

class WatchLocationUseCase {
  const WatchLocationUseCase(this._repository);

  final LocationRepository _repository;

  Stream<LocationEntity> call() {
    return _repository.watchLocation();
  }
}
