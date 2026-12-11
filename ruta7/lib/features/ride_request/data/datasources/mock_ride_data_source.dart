import '../models/ride_request_model.dart';
import 'ride_remote_data_source.dart';

class MockRideDataSource implements RideRemoteDataSource {
  const MockRideDataSource();

  @override
  Future<void> createRideRequest(RideRequestModel request) async {}

  @override
  Future<void> cancelRideRequest(String requestId) async {}
}
