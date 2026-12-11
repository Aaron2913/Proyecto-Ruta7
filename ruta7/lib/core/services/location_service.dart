abstract interface class LocationService {
  Future<void> ensurePermission();
  Future<void> startLocationUpdates();
  Future<void> stopLocationUpdates();
}
