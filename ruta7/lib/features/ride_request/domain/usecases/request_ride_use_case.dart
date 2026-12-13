import '../entities/ride_request.dart';
import '../repositories/ride_repository.dart';

class RequestRideUseCase {
  const RequestRideUseCase(this._repository);

  final RideRepository _repository;

  Future<RideRequest> call(RideRequest request) {
    if (request.customerId.trim().isEmpty) {
      throw ArgumentError('La solicitud debe tener un cliente.');
    }

    if (!request.pickupLatitude.isFinite ||
        request.pickupLatitude < -90 ||
        request.pickupLatitude > 90) {
      throw ArgumentError('La latitud no es válida.');
    }

    if (!request.pickupLongitude.isFinite ||
        request.pickupLongitude < -180 ||
        request.pickupLongitude > 180) {
      throw ArgumentError('La longitud no es válida.');
    }

    return _repository.createRideRequest(request);
  }
}
