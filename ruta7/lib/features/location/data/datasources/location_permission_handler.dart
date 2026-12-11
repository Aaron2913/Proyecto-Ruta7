import 'package:geolocator/geolocator.dart';

class LocationPermissionHandler {
  const LocationPermissionHandler();

  Future<bool> ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return false;
    }
    return true;
  }

  Future<LocationPermission> getPermission() =>
      Geolocator.checkPermission();

  Future<bool> openAppSettings() => Geolocator.openAppSettings();
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  Future<bool> isServiceEnabled() =>
      Geolocator.isLocationServiceEnabled();
}
