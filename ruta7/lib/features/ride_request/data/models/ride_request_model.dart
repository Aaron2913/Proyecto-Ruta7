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
    super.driverName,
    super.driverPhone,
    super.vehiclePlate,
    super.customerName,
  });

  factory RideRequestModel.fromJson(Map<String, dynamic> json) {
    return RideRequestModel(
      id: _requiredString(json, 'id'),
      customerId: _requiredString(json, 'customer_id'),
      driverId: json['driver_id'] as String?,
      vehicleType: _vehicleTypeFromJson(json['vehicle_type']),
      pickupLatitude: _requiredDouble(json, 'pickup_lat'),
      pickupLongitude: _requiredDouble(json, 'pickup_lng'),
      destination: json['destination'] as String?,
      status: _rideStatusFromJson(json['status']),
      createdAt: DateTime.parse(_requiredString(json, 'created_at')),
      driverName: json['driver_name'] as String?,
      driverPhone: json['driver_phone'] as String?,
      vehiclePlate: json['vehicle_plate'] as String?,
      customerName: json['customer_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'customer_id': customerId,
      'driver_id': driverId,
      'vehicle_type': vehicleType.toDatabaseValue(),
      'pickup_lat': pickupLatitude,
      'pickup_lng': pickupLongitude,
      'destination': destination,
      'status': status.toDatabaseValue(),
    };
    if (id.isNotEmpty) json['id'] = id;
    return json;
  }

  static VehicleType _vehicleTypeFromJson(Object? value) {
    return switch (value) {
      'taxi' => VehicleType.taxi,
      'pickup' => VehicleType.pickup,
      _ => throw FormatException('Tipo de vehículo no válido: $value'),
    };
  }

  static RideStatus _rideStatusFromJson(Object? value) {
    return switch (value) {
      'searching' => RideStatus.searching,
      'accepted' => RideStatus.accepted,
      'on_the_way' => RideStatus.onTheWay,
      'arrived' => RideStatus.arrived,
      'completed' => RideStatus.completed,
      'cancelled' => RideStatus.cancelled,
      _ => throw FormatException('Estado de viaje no válido: $value'),
    };
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is String && value.isNotEmpty) return value;
    throw FormatException('Falta el campo $key.');
  }

  static double _requiredDouble(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is num) return value.toDouble();
    throw FormatException('El campo $key no es numérico.');
  }
}

extension DatabaseRideValues on VehicleType {
  String toDatabaseValue() => name;
}

extension DatabaseRideStatusValues on RideStatus {
  String toDatabaseValue() => switch (this) {
        RideStatus.searching => 'searching',
        RideStatus.accepted => 'accepted',
        RideStatus.onTheWay => 'on_the_way',
        RideStatus.arrived => 'arrived',
        RideStatus.completed => 'completed',
        RideStatus.cancelled => 'cancelled',
      };
}
