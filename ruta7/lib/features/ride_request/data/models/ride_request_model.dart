import '../../domain/entities/ride_request.dart';

class RideRequestModel extends RideRequest {
  const RideRequestModel({
    required super.id,
    required super.customerId,
    required super.vehicleType,
    required super.pickupLatitude,
    required super.pickupLongitude,
    super.destination,
    super.driverId,
    super.status,
    required super.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'driver_id': driverId,
      'vehicle_type': vehicleType.name,
      'pickup_latitude': pickupLatitude,
      'pickup_longitude': pickupLongitude,
      'destination': destination,
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
