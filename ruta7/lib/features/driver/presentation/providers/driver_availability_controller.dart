import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../location/presentation/providers/location_provider.dart';

class DriverAvailabilityController extends StateNotifier<bool> {
  DriverAvailabilityController(this._ref) : super(false);

  final Ref _ref;

  Future<void> setAvailable(bool value) async {
    if (!value) {
      await _ref.read(locationProvider.notifier).stopWatching();
      state = false;
      return;
    }

    await _ref.read(locationProvider.notifier).startWatching();
    final locationState = _ref.read(locationProvider);
    state = locationState.isWatching;
  }

  @override
  void dispose() {
    _ref.read(locationProvider.notifier).stopWatching();
    super.dispose();
  }
}

final driverAvailabilityProvider =
    StateNotifierProvider<DriverAvailabilityController, bool>(
  (ref) => DriverAvailabilityController(ref),
);

final demoRideAcceptedProvider = StateProvider<bool>((ref) => false);
