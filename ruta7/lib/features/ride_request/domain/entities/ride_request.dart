enum VehicleType { taxi, pickup }

enum RideStatus {
  requested,
  searching,
  accepted,
  onTheWay,
  arrived,
  completed,
  cancelled,
}

class RideRequest {
  const RideRequest({
    required this.id,
    required this.customerId,
    required this.vehicleType,
    required this.pickupLatitude,
    required this.pickupLongitude,
    this.destination,
    this.driverId,
    this.status = RideStatus.requested,
    required this.createdAt,
  });

  final String id;
  final String customerId;
  final String? driverId;
  final VehicleType vehicleType;
  final double pickupLatitude;
  final double pickupLongitude;
  final String? destination;
  final RideStatus status;
  final DateTime createdAt;
}
