abstract interface class RideService {
  Future<void> requestRide();
  Future<void> cancelRide(String rideId);
  Future<void> acceptRide(String rideId);
  Future<void> rejectRide(String rideId);
}
