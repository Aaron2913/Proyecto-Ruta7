enum AdminClientStatus { active, disabled }

enum AdminDriverStatus { pending, active, inactive }

enum AdminVehicleType { taxi, pickup }

enum AdminRideRequestStatus {
  pending,
  accepted,
  inProgress,
  completed,
  cancelled,
}

class AdminClient {
  const AdminClient({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.registeredAt,
    required this.status,
  });

  final String id;
  final String fullName;
  final String phone;
  final String email;
  final DateTime registeredAt;
  final AdminClientStatus status;

  AdminClient copyWith({
    String? fullName,
    String? phone,
    String? email,
    DateTime? registeredAt,
    AdminClientStatus? status,
  }) {
    return AdminClient(
      id: id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      registeredAt: registeredAt ?? this.registeredAt,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'phone': phone,
    'email': email,
    'registeredAt': registeredAt.toIso8601String(),
    'status': status.name,
  };

  factory AdminClient.fromJson(Map<String, dynamic> json) {
    return AdminClient(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String,
      registeredAt: DateTime.parse(json['registeredAt'] as String),
      status: AdminClientStatus.values.byName(json['status'] as String),
    );
  }
}

class AdminDriver {
  const AdminDriver({
    required this.id,
    required this.fullName,
    required this.identification,
    required this.phone,
    required this.email,
    required this.vehicleType,
    required this.brand,
    required this.model,
    required this.plate,
    required this.registeredAt,
    required this.status,
  });

  final String id;
  final String fullName;
  final String identification;
  final String phone;
  final String email;
  final AdminVehicleType vehicleType;
  final String brand;
  final String model;
  final String plate;
  final DateTime registeredAt;
  final AdminDriverStatus status;

  AdminDriver copyWith({
    String? fullName,
    String? identification,
    String? phone,
    String? email,
    AdminVehicleType? vehicleType,
    String? brand,
    String? model,
    String? plate,
    DateTime? registeredAt,
    AdminDriverStatus? status,
  }) {
    return AdminDriver(
      id: id,
      fullName: fullName ?? this.fullName,
      identification: identification ?? this.identification,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      vehicleType: vehicleType ?? this.vehicleType,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      plate: plate ?? this.plate,
      registeredAt: registeredAt ?? this.registeredAt,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'identification': identification,
    'phone': phone,
    'email': email,
    'vehicleType': vehicleType.name,
    'brand': brand,
    'model': model,
    'plate': plate,
    'registeredAt': registeredAt.toIso8601String(),
    'status': status.name,
  };

  factory AdminDriver.fromJson(Map<String, dynamic> json) {
    return AdminDriver(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      identification: json['identification'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String,
      vehicleType: AdminVehicleType.values.byName(
        json['vehicleType'] as String,
      ),
      brand: json['brand'] as String,
      model: json['model'] as String,
      plate: json['plate'] as String,
      registeredAt: DateTime.parse(json['registeredAt'] as String),
      status: AdminDriverStatus.values.byName(json['status'] as String),
    );
  }
}

class AdminRideRequest {
  const AdminRideRequest({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.driverId,
    required this.driverName,
    required this.vehicleType,
    required this.requestedAt,
    required this.pickup,
    required this.destination,
    required this.status,
  });

  final String id;
  final String clientId;
  final String clientName;
  final String? driverId;
  final String driverName;
  final AdminVehicleType vehicleType;
  final DateTime requestedAt;
  final String pickup;
  final String destination;
  final AdminRideRequestStatus status;

  AdminRideRequest copyWith({AdminRideRequestStatus? status}) {
    return AdminRideRequest(
      id: id,
      clientId: clientId,
      clientName: clientName,
      driverId: driverId,
      driverName: driverName,
      vehicleType: vehicleType,
      requestedAt: requestedAt,
      pickup: pickup,
      destination: destination,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'clientId': clientId,
    'clientName': clientName,
    'driverId': driverId,
    'driverName': driverName,
    'vehicleType': vehicleType.name,
    'requestedAt': requestedAt.toIso8601String(),
    'pickup': pickup,
    'destination': destination,
    'status': status.name,
  };

  factory AdminRideRequest.fromJson(Map<String, dynamic> json) {
    return AdminRideRequest(
      id: json['id'] as String,
      clientId: json['clientId'] as String,
      clientName: json['clientName'] as String,
      driverId: json['driverId'] as String?,
      driverName: json['driverName'] as String,
      vehicleType: AdminVehicleType.values.byName(
        json['vehicleType'] as String,
      ),
      requestedAt: DateTime.parse(json['requestedAt'] as String),
      pickup: json['pickup'] as String,
      destination: json['destination'] as String,
      status: AdminRideRequestStatus.values.byName(json['status'] as String),
    );
  }
}
