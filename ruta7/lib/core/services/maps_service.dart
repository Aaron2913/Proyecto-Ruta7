abstract interface class MapsService {
  Future<void> openMap();
  Future<String?> searchAddress(String query);
}
