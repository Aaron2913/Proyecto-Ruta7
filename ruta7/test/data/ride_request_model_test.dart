import 'package:flutter_test/flutter_test.dart';
import 'package:macara_movilidad/features/ride_request/data/models/ride_request_model.dart';
import 'package:macara_movilidad/features/ride_request/domain/entities/ride_request.dart';

void main() {
  test('maps database status and vehicle values in both directions', () {
    final request = RideRequestModel.fromJson({
      'id': 'ride-1',
      'customer_id': 'customer-1',
      'driver_id': 'driver-1',
      'vehicle_type': 'pickup',
      'pickup_lat': -4.381,
      'pickup_lng': -79.944,
      'destination': 'Centro',
      'status': 'on_the_way',
      'created_at': '2026-12-12T10:00:00.000Z',
      'driver_name': 'Conductor',
      'driver_phone': '0990000000',
      'vehicle_plate': 'ABC-1234',
      'customer_name': 'Cliente',
    });

    expect(request.vehicleType, VehicleType.pickup);
    expect(request.status, RideStatus.onTheWay);
    expect(request.driverName, 'Conductor');
    expect(request.driverPhone, '0990000000');
    expect(request.vehiclePlate, 'ABC-1234');
    expect(request.customerName, 'Cliente');
    expect(request.toJson(), {
      'id': 'ride-1',
      'customer_id': 'customer-1',
      'driver_id': 'driver-1',
      'vehicle_type': 'pickup',
      'pickup_lat': -4.381,
      'pickup_lng': -79.944,
      'destination': 'Centro',
      'status': 'on_the_way',
    });
  });

  test('rejects unknown database enum values instead of defaulting', () {
    expect(
      () => RideRequestModel.fromJson({
        'id': 'ride-1',
        'customer_id': 'customer-1',
        'vehicle_type': 'bus',
        'pickup_lat': -4.381,
        'pickup_lng': -79.944,
        'status': 'searching',
        'created_at': '2026-12-12T10:00:00.000Z',
      }),
      throwsFormatException,
    );
  });
}
