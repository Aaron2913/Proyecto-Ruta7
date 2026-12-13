import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart' as osm;

import '../../../../core/config/google_maps_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/widgets/map_preview.dart';
import '../../../../core/widgets/open_street_map.dart';
import '../../../ride_request/domain/entities/ride_request.dart';
import '../../../ride_request/presentation/providers/client_ride_controller.dart';
import '../../domain/entities/driver_location.dart';

class TrackingPage extends ConsumerStatefulWidget {
  const TrackingPage({super.key, required this.rideId});

  final String rideId;

  @override
  ConsumerState<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends ConsumerState<TrackingPage> {
  GoogleMapController? _mapController;
  final fm.MapController _osmMapController = fm.MapController();
  bool _osmMapReady = false;
  String? _centeredDriverId;
  DateTime? _lastAnimatedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(clientRideControllerProvider.notifier)
          .watchRequest(widget.rideId);
    });
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  void _animateToDriver(DriverLocation location) {
    if (kIsWeb) {
      if (!_osmMapReady) return;
      final now = DateTime.now();
      final isNewDriver =
          _centeredDriverId != location.driverId || _lastAnimatedAt == null;
      if (!isNewDriver &&
          now.difference(_lastAnimatedAt!) < const Duration(seconds: 1)) {
        return;
      }
      _centeredDriverId = location.driverId;
      _lastAnimatedAt = now;
      _osmMapController.move(
        osm.LatLng(location.latitude, location.longitude),
        isNewDriver ? 16 : _osmMapController.camera.zoom,
      );
      return;
    }

    final controller = _mapController;
    if (controller == null) return;
    final now = DateTime.now();
    if (_centeredDriverId != location.driverId || _lastAnimatedAt == null) {
      _centeredDriverId = location.driverId;
      _lastAnimatedAt = now;
      controller.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(location.latitude, location.longitude),
          16,
        ),
      );
      return;
    }
    if (now.difference(_lastAnimatedAt!) < const Duration(seconds: 1)) return;
    _lastAnimatedAt = now;
    controller.animateCamera(
      CameraUpdate.newLatLng(LatLng(location.latitude, location.longitude)),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ClientRideState>(clientRideControllerProvider, (previous, next) {
      final location = next.driverLocation;
      if (location != null && location != previous?.driverLocation) {
        _animateToDriver(location);
      }
      final request = next.request;
      if (request?.id == widget.rideId &&
          request?.status == RideStatus.cancelled) {
        context.go('/client/home');
      }
    });
    final state = ref.watch(clientRideControllerProvider);
    final request = state.request?.id == widget.rideId ? state.request : null;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: request == null
                ? const MapPreview()
                : kIsWeb
                    ? OpenStreetMap(
                        controller: _osmMapController,
                        initialCenter: osm.LatLng(
                          state.driverLocation?.latitude ??
                              request.pickupLatitude,
                          state.driverLocation?.longitude ??
                              request.pickupLongitude,
                        ),
                        initialZoom: 15,
                        markers: _osmMarkers(request, state.driverLocation),
                        attributionTop: 52,
                        onMapReady: () {
                          _osmMapReady = true;
                          final location = state.driverLocation;
                          if (location != null) _animateToDriver(location);
                        },
                      )
                    : GoogleMapsConfig.isConfigured
                        ? GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: LatLng(
                                state.driverLocation?.latitude ??
                                    request.pickupLatitude,
                                state.driverLocation?.longitude ??
                                    request.pickupLongitude,
                              ),
                              zoom: 15,
                            ),
                            markers: _markers(request, state.driverLocation),
                            myLocationButtonEnabled: false,
                            onMapCreated: (controller) {
                              _mapController = controller;
                              final location = state.driverLocation;
                              if (location != null) _animateToDriver(location);
                            },
                          )
                        : const MapPreview(),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.topLeft,
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  child: IconButton(
                    onPressed: () => context.go('/client/home'),
                    icon: const Icon(Icons.arrow_back, color: AppColors.text),
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 26),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x18000000),
                    blurRadius: 18,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: request == null
                    ? _waitingContent(state.errorMessage)
                    : _rideContent(context, request, state),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _waitingContent(String? error) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 14),
          Text(error ?? 'Cargando los datos de tu servicio...'),
        ],
      );

  Widget _rideContent(
    BuildContext context,
    RideRequest request,
    ClientRideState state,
  ) {
    final completed = request.status == RideStatus.completed;
    final canCancel = request.status == RideStatus.searching ||
        request.status == RideStatus.accepted;
    final vehicleName =
        request.vehicleType == VehicleType.taxi ? 'Taxi' : 'Camioneta';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.greenLight,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, color: AppColors.green, size: 16),
              const SizedBox(width: 6),
              Text(
                _statusLabel(request.status),
                style: const TextStyle(
                  color: AppColors.green,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          completed
              ? 'Servicio completado'
              : request.status == RideStatus.accepted
                  ? 'Tu conductor aceptó el servicio'
                  : request.status == RideStatus.searching
                      ? 'Buscando conductor...'
                      : 'Tu conductor está en camino',
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const CircleAvatar(
              radius: 25,
              backgroundColor: AppColors.greenLight,
              child: Icon(Icons.person, color: AppColors.green, size: 29),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request.driverName ?? 'Datos del conductor pendientes',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    request.vehiclePlate == null
                        ? vehicleName
                        : '$vehicleName · ${request.vehiclePlate}',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                  if (request.driverPhone != null)
                    Text(
                      request.driverPhone!,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
            const Icon(Icons.verified_user_outlined, color: AppColors.green),
          ],
        ),
        const SizedBox(height: 14),
        _RideProgress(status: request.status),
        if (state.errorMessage != null) ...[
          const SizedBox(height: 8),
          Text(
            state.errorMessage!,
            style: const TextStyle(color: AppColors.red, fontSize: 12),
          ),
        ],
        if (canCancel) ...[
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: state.isLoading
                  ? null
                  : () async {
                      try {
                        await ref
                            .read(clientRideControllerProvider.notifier)
                            .cancelRequest(request.id);
                        if (context.mounted) context.go('/client/home');
                      } catch (_) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ref
                                      .read(clientRideControllerProvider)
                                      .errorMessage ??
                                  'No se pudo cancelar el servicio.',
                            ),
                          ),
                        );
                      }
                    },
              child: const Text('Cancelar servicio'),
            ),
          ),
        ],
        if (completed)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => context.go('/client/home'),
              child: const Text('Volver al inicio'),
            ),
          ),
      ],
    );
  }

  Set<Marker> _markers(RideRequest request, DriverLocation? location) {
    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('pickup'),
        position: LatLng(request.pickupLatitude, request.pickupLongitude),
        infoWindow: const InfoWindow(title: 'Punto de recogida'),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          BitmapDescriptor.hueGreen,
        ),
      ),
    };
    if (location != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('driver'),
          position: LatLng(location.latitude, location.longitude),
          infoWindow: const InfoWindow(title: 'Conductor'),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure,
          ),
        ),
      );
    }
    return markers;
  }

  List<fm.Marker> _osmMarkers(
    RideRequest request,
    DriverLocation? location,
  ) {
    return [
      fm.Marker(
        point: osm.LatLng(request.pickupLatitude, request.pickupLongitude),
        width: 40,
        height: 40,
        child: const Icon(
          Icons.location_on,
          color: AppColors.green,
          size: 36,
        ),
      ),
      if (location != null)
        fm.Marker(
          point: osm.LatLng(location.latitude, location.longitude),
          width: 40,
          height: 40,
          child: const Icon(
            Icons.local_taxi,
            color: AppColors.red,
            size: 32,
          ),
        ),
    ];
  }

  String _statusLabel(RideStatus status) => switch (status) {
        RideStatus.searching => 'Buscando conductor',
        RideStatus.accepted => 'Conductor asignado',
        RideStatus.onTheWay => 'En camino',
        RideStatus.arrived => 'Conductor llegó',
        RideStatus.completed => 'Completado',
        RideStatus.cancelled => 'Cancelado',
      };
}

class _RideProgress extends StatelessWidget {
  const _RideProgress({required this.status});

  final RideStatus status;

  @override
  Widget build(BuildContext context) {
    final activeStep = switch (status) {
      RideStatus.searching => 0,
      RideStatus.accepted => 1,
      RideStatus.onTheWay => 2,
      RideStatus.arrived => 3,
      RideStatus.completed => 4,
      RideStatus.cancelled => -1,
    };
    const labels = ['Aceptado', 'En camino', 'Llegó', 'Completado'];
    final colorScheme = Theme.of(context).colorScheme;
    final completedSegments =
        (activeStep - 1).clamp(0, labels.length - 1).toDouble();
    final progress = completedSegments / (labels.length - 1);

    return LayoutBuilder(
      builder: (context, constraints) {
        const markerSize = 22.0;
        final trackWidth = constraints.maxWidth - markerSize;
        return Column(
          children: [
            SizedBox(
              height: markerSize,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Positioned(
                    left: markerSize / 2,
                    right: markerSize / 2,
                    child: Container(
                      height: 2,
                      color: colorScheme.outlineVariant,
                    ),
                  ),
                  Positioned(
                    left: markerSize / 2,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: progress),
                      duration:
                          AppMotion.durationFor(context, AppMotion.medium),
                      curve: AppMotion.easeInOut,
                      builder: (context, value, child) => SizedBox(
                        width: trackWidth * value,
                        child: child,
                      ),
                      child: const ColoredBox(
                        color: AppColors.green,
                        child: SizedBox(height: 2),
                      ),
                    ),
                  ),
                  for (var index = 0; index < labels.length; index++)
                    Positioned(
                      left: trackWidth * index / (labels.length - 1),
                      child: _ProgressMarker(
                        active: activeStep >= index + 1,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: labels
                  .map(
                    (label) => Expanded(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        );
      },
    );
  }
}

class _ProgressMarker extends StatelessWidget {
  const _ProgressMarker({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: AppMotion.durationFor(context, AppMotion.base),
      curve: AppMotion.easeOut,
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: active ? colorScheme.primary : colorScheme.surface,
        shape: BoxShape.circle,
        border: Border.all(
          color: active ? colorScheme.primary : colorScheme.outlineVariant,
        ),
      ),
      child: AnimatedSwitcher(
        duration: AppMotion.durationFor(context, AppMotion.fast),
        child: Icon(
          active ? Icons.check_rounded : Icons.circle,
          key: ValueKey(active),
          color: active ? colorScheme.onPrimary : colorScheme.outlineVariant,
          size: active ? 16 : 8,
        ),
      ),
    );
  }
}
