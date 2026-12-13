import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_providers.dart';
import '../../../ride_request/domain/entities/ride_request.dart';
import '../../../ride_request/domain/repositories/ride_repository.dart';
import '../../domain/entities/vehicle.dart';

class DriverRideState {
  const DriverRideState({
    this.requests = const [],
    this.vehicle,
    this.activeRide,
    this.isLoading = false,
    this.errorMessage,
    this.hiddenRideIds = const {},
  });

  final List<RideRequest> requests;
  final Vehicle? vehicle;
  final RideRequest? activeRide;
  final bool isLoading;
  final String? errorMessage;
  final Set<String> hiddenRideIds;

  List<RideRequest> get visibleRequests =>
      requests.where((ride) => !hiddenRideIds.contains(ride.id)).toList();

  DriverRideState copyWith({
    List<RideRequest>? requests,
    Vehicle? vehicle,
    bool clearVehicle = false,
    RideRequest? activeRide,
    bool clearActiveRide = false,
    bool? isLoading,
    String? errorMessage,
    Set<String>? hiddenRideIds,
    bool clearError = false,
  }) {
    return DriverRideState(
      requests: requests ?? this.requests,
      vehicle: clearVehicle ? null : vehicle ?? this.vehicle,
      activeRide: clearActiveRide ? null : activeRide ?? this.activeRide,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      hiddenRideIds: hiddenRideIds ?? this.hiddenRideIds,
    );
  }
}

class DriverRideController extends StateNotifier<DriverRideState> {
  DriverRideController(this._repository) : super(const DriverRideState());

  final RideRepository _repository;
  StreamSubscription<List<RideRequest>>? _requestsSubscription;
  StreamSubscription<RideRequest>? _activeRideSubscription;
  bool _isAvailable = false;

  Future<void> initialize(String driverId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final vehicle = await _repository.getActiveVehicle(driverId);
      final activeRide = await _repository.getActiveRideForUser(
        driverId,
        asDriver: true,
      );
      state = state.copyWith(
        vehicle: vehicle,
        clearVehicle: vehicle == null,
        activeRide: activeRide,
        clearActiveRide: activeRide == null,
        isLoading: false,
      );
      if (activeRide != null) _watchActiveRide(activeRide.id);
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFor(error),
      );
    }
  }

  void setAvailable(bool available) {
    _isAvailable = available;
    _requestsSubscription?.cancel();
    _requestsSubscription = null;
    if (available) _watchSearchingRides();
  }

  void _watchSearchingRides() {
    final vehicle = state.vehicle;
    if (!_isAvailable || vehicle == null || state.activeRide != null) return;
    _requestsSubscription?.cancel();
    _requestsSubscription =
        _repository.watchSearchingRides(vehicle.type).listen(
      (requests) => state = state.copyWith(requests: requests),
      onError: (Object error) {
        state = state.copyWith(errorMessage: _messageFor(error));
      },
    );
  }

  Future<void> acceptRequest(String rideId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final request = await _repository.acceptRideRequest(rideId);
      _requestsSubscription?.cancel();
      state = state.copyWith(
        activeRide: request,
        isLoading: false,
        requests: state.requests.where((ride) => ride.id != rideId).toList(),
      );
      _watchActiveRide(request.id);
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFor(error),
      );
      _watchSearchingRides();
      rethrow;
    }
  }

  void hideRequest(String rideId) {
    state = state.copyWith(
      hiddenRideIds: {...state.hiddenRideIds, rideId},
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  Future<void> advanceActiveRide() async {
    final ride = state.activeRide;
    if (ride == null) return;
    final nextStatus = switch (ride.status) {
      RideStatus.accepted => RideStatus.onTheWay,
      RideStatus.onTheWay => RideStatus.arrived,
      RideStatus.arrived => RideStatus.completed,
      _ => null,
    };
    if (nextStatus == null) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repository.updateRideStatus(ride.id, nextStatus);
      state = state.copyWith(isLoading: false);
      if (nextStatus == RideStatus.completed) {
        _activeRideSubscription?.cancel();
        state = state.copyWith(clearActiveRide: true);
        _watchSearchingRides();
      }
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFor(error),
      );
      rethrow;
    }
  }

  void _watchActiveRide(String rideId) {
    _activeRideSubscription?.cancel();
    _activeRideSubscription = _repository.watchRideRequest(rideId).listen(
      (ride) {
        state = state.copyWith(
          activeRide: ride.status == RideStatus.completed ||
                  ride.status == RideStatus.cancelled
              ? null
              : ride,
        );
        if (ride.status == RideStatus.completed ||
            ride.status == RideStatus.cancelled) {
          _activeRideSubscription?.cancel();
          _activeRideSubscription = null;
          _watchSearchingRides();
        }
      },
      onError: (Object error) {
        state = state.copyWith(errorMessage: _messageFor(error));
      },
    );
  }

  static String _messageFor(Object error) {
    final message = error.toString();
    if (message.contains('ya no está disponible')) {
      return 'Otro conductor aceptó esta solicitud. La lista se actualizó.';
    }
    return 'No se pudo completar la operación. Revisa tu conexión e inténtalo nuevamente.';
  }

  @override
  void dispose() {
    _requestsSubscription?.cancel();
    _activeRideSubscription?.cancel();
    super.dispose();
  }
}

final driverRideControllerProvider =
    StateNotifierProvider<DriverRideController, DriverRideState>(
  (ref) => DriverRideController(ref.watch(rideRepositoryProvider)),
);
