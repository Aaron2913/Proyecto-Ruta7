import 'package:flutter_test/flutter_test.dart';
import 'package:macara_movilidad/features/ride_request/domain/entities/ride_request.dart';
import 'package:macara_movilidad/features/ride_request/domain/repositories/ride_repository.dart';
import 'package:macara_movilidad/features/ride_request/domain/usecases/request_ride_use_case.dart';

class _RideRepositoryStub implements RideRepository {
  @override
  Future<RideRequest> createRideRequest(RideRequest request) async => request;

  @override
  Future<void> cancelRideRequest(String requestId) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  RideRequest request({
    double latitude = -4.381,
    double longitude = -79.944,
  }) {
    return RideRequest(
      id: 'ride-1',
      customerId: 'client-1',
      vehicleType: VehicleType.taxi,
      pickupLatitude: latitude,
      pickupLongitude: longitude,
      createdAt: DateTime(2026),
    );
  }

  test('RequestRideUseCase rechaza coordenadas inválidas', () {
    final useCase = RequestRideUseCase(_RideRepositoryStub());

    expect(
      () => useCase(request(latitude: 91)),
      throwsArgumentError,
    );
    expect(
      () => useCase(request(latitude: double.nan)),
      throwsArgumentError,
    );
  });

  test('RequestRideUseCase acepta una solicitud válida', () async {
    final useCase = RequestRideUseCase(_RideRepositoryStub());

    await useCase(request());

    expect(request().status, RideStatus.searching);
  });
}
