import '../../../ride_request/domain/entities/ride_request.dart';

class Vehicle {
  const Vehicle({
    required this.id,
    required this.driverId,
    required this.type,
    required this.plate,
  });

  final String id;
  final String driverId;
  final VehicleType type;
  final String plate;
}
