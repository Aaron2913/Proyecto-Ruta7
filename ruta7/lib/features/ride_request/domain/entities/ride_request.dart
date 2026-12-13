enum VehicleType { taxi, pickup }

enum RideStatus {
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
    this.status = RideStatus.searching,
    required this.createdAt,
    this.driverName,
    this.driverPhone,
    this.vehiclePlate,
    this.customerName,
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
  final String? driverName;
  final String? driverPhone;
  final String? vehiclePlate;
  final String? customerName;
}
