import '../entities/location_entity.dart';
import '../repositories/location_repository.dart';

class GetCurrentLocationUseCase {
  const GetCurrentLocationUseCase(this._repository);

  final LocationRepository _repository;

  Future<LocationEntity> call() async {
    if (!await _repository.isServiceEnabled()) {
      throw StateError('El GPS está desactivado.');
    }
    if (!await _repository.ensurePermission()) {
      throw StateError('Se necesita permiso de ubicación.');
    }
    return _repository.getCurrentLocation();
  }
}
