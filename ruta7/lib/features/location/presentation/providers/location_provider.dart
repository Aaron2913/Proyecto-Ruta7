import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../data/datasources/location_permission_handler.dart';
import '../../data/datasources/location_remote_data_source.dart';
import '../../data/repositories/location_repository_impl.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/location_repository.dart';
import '../../domain/usecases/get_current_location_use_case.dart';
import '../../domain/usecases/watch_location_use_case.dart';

class LocationState {
  const LocationState({
    this.location,
    this.isLoading = false,
    this.isWatching = false,
    this.permission,
    this.isServiceEnabled = true,
    this.errorMessage,
  });

  final LocationEntity? location;
  final bool isLoading;
  final bool isWatching;
  final LocationPermission? permission;
  final bool isServiceEnabled;
  final String? errorMessage;

  bool get hasUsableLocation =>
      location != null &&
      !isLoading &&
      errorMessage == null &&
      isServiceEnabled &&
      (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always);

  LocationState copyWith({
    LocationEntity? location,
    bool? isLoading,
    bool? isWatching,
    LocationPermission? permission,
    bool? isServiceEnabled,
    String? errorMessage,
  }) {
    return LocationState(
      location: location ?? this.location,
      isLoading: isLoading ?? this.isLoading,
      isWatching: isWatching ?? this.isWatching,
      permission: permission ?? this.permission,
      isServiceEnabled:
          isServiceEnabled ?? this.isServiceEnabled,
      errorMessage: errorMessage,
    );
  }
}

class LocationNotifier extends StateNotifier<LocationState> {
  LocationNotifier(
    this._getCurrent,
    this._watch,
    this._permissionHandler,
  )
      : super(const LocationState());

  final GetCurrentLocationUseCase _getCurrent;
  final WatchLocationUseCase _watch;
  final LocationPermissionHandler _permissionHandler;
  StreamSubscription<LocationEntity>? _subscription;

  Future<void> getCurrentLocation() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final location = await _getCurrent();
      final permission = await _permissionHandler.getPermission();
      final serviceEnabled = await _permissionHandler.isServiceEnabled();
      state = state.copyWith(
        location: location,
        isLoading: false,
        permission: permission,
        isServiceEnabled: serviceEnabled,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> startWatching() async {
    await stopWatching();
    final permitted = await _permissionHandler.ensurePermission();
    final serviceEnabled = await _permissionHandler.isServiceEnabled();
    final permission = await _permissionHandler.getPermission();
    if (!serviceEnabled) {
      state = state.copyWith(
        isWatching: false,
        isServiceEnabled: false,
        permission: permission,
        errorMessage: 'El GPS está desactivado.',
      );
      return;
    }
    if (!permitted ||
        permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      state = state.copyWith(
        isWatching: false,
        permission: permission,
        errorMessage: permission == LocationPermission.deniedForever
            ? 'El permiso fue denegado permanentemente.'
            : 'Se requiere permiso de ubicación.',
      );
      return;
    }
    state = state.copyWith(isWatching: true, errorMessage: null);
    try {
      _subscription = _watch().listen(
        (location) {
          state = state.copyWith(location: location);
        },
        onError: (Object error) {
          state = state.copyWith(
            isWatching: false,
            errorMessage: error.toString(),
          );
        },
      );
    } catch (error) {
      state = state.copyWith(
        isWatching: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> stopWatching() async {
    await _subscription?.cancel();
    _subscription = null;
    state = state.copyWith(isWatching: false);
  }

  Future<void> refreshStatus() async {
    final permission = await _permissionHandler.getPermission();
    final serviceEnabled = await _permissionHandler.isServiceEnabled();
    state = state.copyWith(
      permission: permission,
      isServiceEnabled: serviceEnabled,
    );
  }

  Future<bool> openAppSettings() =>
      _permissionHandler.openAppSettings();

  Future<bool> openLocationSettings() =>
      _permissionHandler.openLocationSettings();

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final locationPermissionHandlerProvider =
    Provider<LocationPermissionHandler>(
  (ref) => const LocationPermissionHandler(),
);

final locationRemoteDataSourceProvider =
    Provider<LocationRemoteDataSource>(
  (ref) => const LocationRemoteDataSource(),
);

final locationRepositoryProvider = Provider<LocationRepository>(
  (ref) => LocationRepositoryImpl(
    ref.watch(locationRemoteDataSourceProvider),
    ref.watch(locationPermissionHandlerProvider),
  ),
);

final getCurrentLocationUseCaseProvider =
    Provider<GetCurrentLocationUseCase>(
  (ref) => GetCurrentLocationUseCase(ref.watch(locationRepositoryProvider)),
);

final watchLocationUseCaseProvider = Provider<WatchLocationUseCase>(
  (ref) => WatchLocationUseCase(ref.watch(locationRepositoryProvider)),
);

final locationPermissionProvider =
    FutureProvider<LocationPermission>(
  (ref) => ref.watch(locationPermissionHandlerProvider).getPermission(),
);

final locationProvider =
    StateNotifierProvider<LocationNotifier, LocationState>(
  (ref) => LocationNotifier(
    ref.watch(getCurrentLocationUseCaseProvider),
    ref.watch(watchLocationUseCaseProvider),
    ref.watch(locationPermissionHandlerProvider),
  ),
);
