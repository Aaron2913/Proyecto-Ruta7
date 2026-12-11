class DriverLocation {
  const DriverLocation({
    required this.driverId,
    required this.latitude,
    required this.longitude,
    required this.updatedAt,
  });

  final String driverId;
  final double latitude;
  final double longitude;
  final DateTime updatedAt;
}
