import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_providers.dart';
import '../../../tracking/domain/entities/driver_location.dart';
import '../../domain/entities/ride_request.dart';
import '../../domain/repositories/ride_repository.dart';
import '../../domain/usecases/request_ride_use_case.dart';

class ClientRideState {
  const ClientRideState({
    this.request,
    this.driverLocation,
    this.isLoading = false,
    this.errorMessage,
  });

  final RideRequest? request;
  final DriverLocation? driverLocation;
  final bool isLoading;
  final String? errorMessage;

  ClientRideState copyWith({
    RideRequest? request,
    DriverLocation? driverLocation,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool clearDriverLocation = false,
    bool clearRequest = false,
  }) {
    return ClientRideState(
      request: clearRequest ? null : request ?? this.request,
      driverLocation:
          clearDriverLocation ? null : driverLocation ?? this.driverLocation,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class ClientRideController extends StateNotifier<ClientRideState> {
  ClientRideController(this._repository, this._requestRide)
      : super(const ClientRideState());

  final RideRepository _repository;
  final RequestRideUseCase _requestRide;
  StreamSubscription<RideRequest>? _rideSubscription;
  StreamSubscription<DriverLocation>? _locationSubscription;

  Future<RideRequest> createRequest({
    required String customerId,
    required VehicleType vehicleType,
    required double latitude,
    required double longitude,
    String? destination,
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearRequest: true,
      clearDriverLocation: true,
    );
    try {
      final request = await _requestRide(
        RideRequest(
          id: '',
          customerId: customerId,
          vehicleType: vehicleType,
          pickupLatitude: latitude,
          pickupLongitude: longitude,
          destination: destination,
          createdAt: DateTime.now(),
        ),
      );
      state = state.copyWith(
        request: request,
        isLoading: false,
        clearDriverLocation: true,
      );
      watchRequest(request.id);
      return request;
    } catch (error) {
      state =
          state.copyWith(isLoading: false, errorMessage: _messageFor(error));
      rethrow;
    }
  }

  Future<RideRequest?> restoreActiveRequest(String customerId) async {
    try {
      final request = await _repository.getActiveRideForUser(
        customerId,
        asDriver: false,
      );
      if (request != null) {
        state = state.copyWith(
          request: request,
          clearError: true,
          clearDriverLocation: state.request?.driverId != request.driverId,
        );
        watchRequest(request.id);
      } else {
        state = state.copyWith(
          clearRequest: true,
          clearDriverLocation: true,
          clearError: true,
        );
      }
      return request;
    } catch (error) {
      state = state.copyWith(
        clearRequest: true,
        clearDriverLocation: true,
        errorMessage: _messageFor(error),
      );
      return null;
    }
  }

  void watchRequest(String rideId) {
    _rideSubscription?.cancel();
    _locationSubscription?.cancel();
    _locationSubscription = null;
    _rideSubscription = _repository.watchRideRequest(rideId).listen(
      (request) {
        final clearLocation = state.request?.driverId != request.driverId ||
            request.driverId == null ||
            request.status == RideStatus.completed ||
            request.status == RideStatus.cancelled;
        state = state.copyWith(
          request: request,
          clearError: true,
          clearDriverLocation: clearLocation,
        );
        if (request.driverId != null &&
            request.status != RideStatus.completed &&
            request.status != RideStatus.cancelled) {
          _watchLocation(request.driverId!);
        } else {
          _locationSubscription?.cancel();
          _locationSubscription = null;
        }
      },
      onError: (Object error) {
        state = state.copyWith(errorMessage: _messageFor(error));
      },
    );
  }

  Future<void> cancelRequest(String rideId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repository.cancelRideRequest(rideId);
      state = state.copyWith(isLoading: false);
    } catch (error) {
      state =
          state.copyWith(isLoading: false, errorMessage: _messageFor(error));
      rethrow;
    }
  }

  void _watchLocation(String driverId) {
    if (state.driverLocation?.driverId == driverId &&
        _locationSubscription != null) {
      return;
    }
    _locationSubscription?.cancel();
    _locationSubscription = _repository.watchDriverLocation(driverId).listen(
      (location) {
        state = state.copyWith(driverLocation: location);
      },
      onError: (Object error) {
        state = state.copyWith(errorMessage: _messageFor(error));
      },
    );
  }

  static String _messageFor(Object error) {
    final message = error.toString();
    if (message.contains('Configura Supabase')) {
      return 'Configura Supabase para solicitar transporte.';
    }
    if (message.contains('Solicitud') || message.contains('transición')) {
      return message.replaceFirst('Exception: ', '');
    }
    return 'No se pudo completar la operación. Revisa tu conexión e inténtalo nuevamente.';
  }

  @override
  void dispose() {
    _rideSubscription?.cancel();
    _locationSubscription?.cancel();
    super.dispose();
  }
}

final clientRideControllerProvider =
    StateNotifierProvider<ClientRideController, ClientRideState>(
  (ref) => ClientRideController(
    ref.watch(rideRepositoryProvider),
    ref.watch(requestRideUseCaseProvider),
  ),
);
