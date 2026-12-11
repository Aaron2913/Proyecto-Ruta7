import '../models/ride_request_model.dart';

/// Contrato de acceso remoto.
/// En la siguiente fase se implementará usando Supabase y sus políticas RLS.
abstract interface class RideRemoteDataSource {
  Future<void> createRideRequest(RideRequestModel request);
  Future<void> cancelRideRequest(String requestId);
}
