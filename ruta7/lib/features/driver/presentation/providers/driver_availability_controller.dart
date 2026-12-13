import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_providers.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../ride_request/domain/repositories/ride_repository.dart';
import '../../../tracking/domain/entities/driver_location.dart';
import '../../../location/presentation/providers/location_provider.dart';

class DriverAvailabilityController extends StateNotifier<bool> {
  DriverAvailabilityController(this._ref, this._repository) : super(false) {
    _ref.listen<AuthState>(authControllerProvider, (previous, next) {
      if (previous?.user != null && next.user == null) {
        state = false;
        _hasActiveRide = false;
        unawaited(_stopLocationUpdates());
      }
    });
  }

  final Ref _ref;
  final RideRepository _repository;
  String? _driverId;
  Timer? _locationTimer;
  bool _hasActiveRide = false;
  Future<void> initialize(String driverId) async {
    _driverId = driverId;
    try {
      final available = await _repository.getDriverAvailability(driverId);
      state = available;
      if (available || _hasActiveRide) await _startLocationUpdates();
    } catch (error) {
      _setError(_messageFor(error));
      if (state) {
        try {
          await _repository.setDriverAvailability(driverId, false);
          state = false;
          await _stopLocationUpdates();
        } catch (rollbackError) {
          _setError(
            '${_messageFor(error)} No se pudo desactivar: $rollbackError',
          );
        }
      }
    }
  }

  Future<void> setAvailable(bool value) async {
    final driverId = _driverId;
    if (driverId == null) {
      _setError('No se encontró la sesión del conductor.');
      return;
    }

    _setError(null);
    try {
      await _repository.setDriverAvailability(driverId, value);
      if (value) {
        try {
          await _startLocationUpdates();
          state = true;
        } catch (locationError) {
          try {
            await _repository.setDriverAvailability(driverId, false);
            state = false;
            await _stopLocationUpdates();
          } catch (rollbackError) {
            state = true;
            throw StateError(
              '${_messageFor(locationError)} No se pudo revertir la disponibilidad: $rollbackError',
            );
          }
          rethrow;
        }
      } else {
        state = false;
        if (_hasActiveRide) {
          await _startLocationUpdates();
        } else {
          await _stopLocationUpdates();
        }
      }
    } catch (error) {
      _setError(_messageFor(error));
      rethrow;
    }
  }

  Future<void> setRideActive(bool hasActiveRide) async {
    _hasActiveRide = hasActiveRide;
    try {
      if (state || hasActiveRide) {
        await _startLocationUpdates();
      } else {
        await _stopLocationUpdates();
      }
    } catch (error) {
      _setError(_messageFor(error));
    }
  }

  void _setError(String? message) {
    _ref.read(driverAvailabilityErrorProvider.notifier).state = message;
  }

  Future<void> _startLocationUpdates() async {
    final driverId = _driverId;
    if (driverId == null) return;
    final locationNotifier = _ref.read(locationProvider.notifier);
    await locationNotifier.getCurrentLocation();
    await locationNotifier.startWatching();
    if (!_ref.read(locationProvider).isWatching) {
      throw StateError(
        _ref.read(locationProvider).errorMessage ??
            'No se pudo iniciar la ubicación.',
      );
    }
    _locationTimer ??= Timer.periodic(
      const Duration(seconds: 10),
      (_) => _publishLocation(driverId),
    );
    await _publishLocation(driverId);
  }

  Future<void> _publishLocation(String driverId) async {
    final location = _ref.read(locationProvider).location;
    if (location == null) return;
    try {
      await _repository.updateDriverLocation(
        DriverLocation(
          driverId: driverId,
          latitude: location.latitude,
          longitude: location.longitude,
          accuracy: location.accuracy,
          updatedAt: DateTime.now().toUtc(),
        ),
      );
      _setError(null);
    } catch (error) {
      _setError(_messageFor(error));
    }
  }

  Future<void> _stopLocationUpdates() async {
    _locationTimer?.cancel();
    _locationTimer = null;
    await _ref.read(locationProvider.notifier).stopWatching();
  }

  static String _messageFor(Object error) =>
      'No se pudo actualizar la disponibilidad o ubicación. ${error.toString()}';

  @override
  void dispose() {
    _locationTimer?.cancel();
    _ref.read(locationProvider.notifier).stopWatching();
    super.dispose();
  }
}

final driverAvailabilityProvider =
    StateNotifierProvider<DriverAvailabilityController, bool>(
  (ref) => DriverAvailabilityController(ref, ref.watch(rideRepositoryProvider)),
);

final driverAvailabilityErrorProvider = StateProvider<String?>((ref) => null);
