import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../driver/domain/entities/vehicle.dart';
import '../../../tracking/domain/entities/driver_location.dart';
import '../../domain/entities/ride_request.dart';
import '../models/ride_request_model.dart';
import 'ride_remote_data_source.dart';

class SupabaseRideRemoteDataSource implements RideRemoteDataSource {
  const SupabaseRideRemoteDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<RideRequestModel> createRideRequest(RideRequestModel request) async {
    final json = await _client
        .from('ride_requests')
        .insert(request.toJson())
        .select()
        .single();
    return RideRequestModel.fromJson(json);
  }

  @override
  Future<void> cancelRideRequest(String requestId) async {
    await _client.rpc('cancel_ride_request', params: {'p_ride_id': requestId});
  }

  @override
  Future<RideRequestModel> acceptRideRequest(String requestId) async {
    final json = await _client.rpc(
      'accept_ride_request',
      params: {'p_ride_id': requestId},
    );
    return RideRequestModel.fromJson(Map<String, dynamic>.from(json as Map));
  }

  @override
  Future<void> updateRideStatus(String requestId, RideStatus status) async {
    await _client.rpc(
      'update_ride_status',
      params: {
        'p_ride_id': requestId,
        'p_status': status.toDatabaseValue(),
      },
    );
  }

  @override
  Future<RideRequestModel?> getRideRequest(String requestId) async {
    final json = await _client
        .from('ride_details')
        .select()
        .eq('id', requestId)
        .maybeSingle();
    return json == null ? null : RideRequestModel.fromJson(json);
  }

  @override
  Future<RideRequestModel?> getActiveRideForUser(
    String userId, {
    required bool asDriver,
  }) async {
    final json = await _client
        .from('ride_details')
        .select()
        .eq(asDriver ? 'driver_id' : 'customer_id', userId)
        .inFilter(
          'status',
          asDriver
              ? ['accepted', 'on_the_way', 'arrived']
              : ['searching', 'accepted', 'on_the_way', 'arrived'],
        )
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    return json == null ? null : RideRequestModel.fromJson(json);
  }

  @override
  Stream<RideRequestModel> watchRideRequest(String requestId) {
    return _client
        .from('ride_requests')
        .stream(primaryKey: ['id'])
        .eq('id', requestId)
        .asyncMap((rows) async {
          if (rows.isEmpty) return null;
          return getRideRequest(requestId);
        })
        .where((request) => request != null)
        .cast<RideRequestModel>();
  }

  @override
  Stream<List<RideRequestModel>> watchSearchingRides(VehicleType type) {
    return _client
        .from('ride_requests')
        .stream(primaryKey: ['id'])
        .eq('vehicle_type', type.toDatabaseValue())
        .eq('status', RideStatus.searching.toDatabaseValue())
        .map(
          (rows) => rows.map(RideRequestModel.fromJson).toList(growable: false),
        );
  }

  @override
  Stream<DriverLocation> watchDriverLocation(String driverId) {
    return _client
        .from('driver_locations')
        .stream(primaryKey: ['driver_id'])
        .eq('driver_id', driverId)
        .where((rows) => rows.isNotEmpty)
        .map((rows) {
          final row = rows.first;
          return DriverLocation(
            driverId: row['driver_id'] as String,
            latitude: (row['lat'] as num).toDouble(),
            longitude: (row['lng'] as num).toDouble(),
            accuracy: (row['accuracy'] as num?)?.toDouble(),
            heading: (row['heading'] as num?)?.toDouble(),
            updatedAt: DateTime.parse(row['updated_at'] as String),
          );
        });
  }

  @override
  Future<bool> getDriverAvailability(String driverId) async {
    final row = await _client
        .from('driver_profiles')
        .select('is_available')
        .eq('user_id', driverId)
        .maybeSingle();
    return row?['is_available'] as bool? ?? false;
  }

  @override
  Future<void> setDriverAvailability(String driverId, bool isAvailable) async {
    if (_client.auth.currentUser?.id != driverId) {
      throw StateError('No puedes cambiar la disponibilidad de otra cuenta.');
    }
    await _client.rpc(
      'set_driver_availability',
      params: {'p_is_available': isAvailable},
    );
  }

  @override
  Future<Vehicle?> getActiveVehicle(String driverId) async {
    final row = await _client
        .from('vehicles')
        .select('id, driver_id, plate, type')
        .eq('driver_id', driverId)
        .eq('is_active', true)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    if (row == null) return null;
    return Vehicle(
      id: row['id'] as String,
      driverId: row['driver_id'] as String,
      plate: row['plate'] as String,
      type: switch (row['type']) {
        'taxi' => VehicleType.taxi,
        'pickup' => VehicleType.pickup,
        final value =>
          throw FormatException('Tipo de vehículo no válido: $value'),
      },
    );
  }

  @override
  Future<void> updateDriverLocation(DriverLocation location) async {
    await _client.from('driver_locations').upsert({
      'driver_id': location.driverId,
      'lat': location.latitude,
      'lng': location.longitude,
      'accuracy': location.accuracy,
      'heading': location.heading,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }
}
