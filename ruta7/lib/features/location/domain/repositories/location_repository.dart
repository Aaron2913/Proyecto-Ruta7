import '../entities/location_entity.dart';

abstract interface class LocationRepository {
  Future<bool> ensurePermission();
  Future<bool> isServiceEnabled();
  Future<LocationEntity> getCurrentLocation();
  Stream<LocationEntity> watchLocation();
  Future<void> stopWatching();
}
