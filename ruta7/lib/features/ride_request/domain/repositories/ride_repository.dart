import '../entities/ride_request.dart';

abstract interface class RideRepository {
  Future<void> createRideRequest(RideRequest request);
  Future<void> cancelRideRequest(String requestId);
}
