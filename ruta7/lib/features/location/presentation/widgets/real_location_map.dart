import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:latlong2/latlong.dart' as osm;

import '../../../../core/config/google_maps_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_mode_notifier.dart';
import '../../../../core/widgets/open_street_map.dart';
import '../../domain/entities/location_entity.dart';
import '../providers/location_provider.dart';

class RealLocationMap extends ConsumerStatefulWidget {
  const RealLocationMap({
    super.key,
    this.onPickupChanged,
  });

  final ValueChanged<LocationEntity>? onPickupChanged;

  @override
  ConsumerState<RealLocationMap> createState() => _RealLocationMapState();
}

class _RealLocationMapState extends ConsumerState<RealLocationMap> {
  GoogleMapController? _controller;
  final fm.MapController _osmController = fm.MapController();
  LatLng? _pickup;
  LatLng? _cameraTarget;
  bool _mapCreated = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb || GoogleMapsConfig.isConfigured) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(locationProvider.notifier).getCurrentLocation();
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _centerLocation() async {
    await ref.read(locationProvider.notifier).getCurrentLocation();
    final location = ref.read(locationProvider).location;
    if (location == null) return;
    if (kIsWeb) {
      _osmController.move(
        osm.LatLng(location.latitude, location.longitude),
        16,
      );
      return;
    }
    if (_controller == null) return;
    await _controller!.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(location.latitude, location.longitude),
        16,
      ),
    );
  }

  void _setPickup(LatLng target) {
    final pickup = LocationEntity(
      latitude: target.latitude,
      longitude: target.longitude,
    );
    setState(() => _pickup = target);
    widget.onPickupChanged?.call(pickup);
  }

  @override
  Widget build(BuildContext context) {
    final locationState = ref.watch(locationProvider);
    final location = locationState.location;
    if (!kIsWeb && !GoogleMapsConfig.isConfigured) {
      return const _MapConfigurationPending();
    }

    final themeMode = ref.watch(themeModeNotifierProvider);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    if (location != null && _mapCreated) {
      final target = LatLng(location.latitude, location.longitude);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pickup == null) {
          _setPickup(target);
          if (kIsWeb) {
            _osmController.move(
              osm.LatLng(location.latitude, location.longitude),
              16,
            );
          } else {
            _controller?.animateCamera(
              CameraUpdate.newLatLngZoom(target, 16),
            );
          }
        }
      });
    }

    final markers = <Marker>{};
    if (location != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('current_location'),
          position: LatLng(location.latitude, location.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
          infoWindow: const InfoWindow(title: 'Tu ubicación'),
        ),
      );
    }
    if (_pickup != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('pickup_location'),
          position: _pickup!,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueRed,
          ),
          infoWindow: const InfoWindow(title: 'Punto de recogida'),
        ),
      );
    }

    final initial = location == null
        ? const CameraPosition(target: LatLng(-4.381, -79.944), zoom: 14)
        : CameraPosition(
            target: LatLng(location.latitude, location.longitude),
            zoom: 16,
          );

    return Stack(
      children: [
        Positioned.fill(
          child: kIsWeb
              ? OpenStreetMap(
                  controller: _osmController,
                  initialCenter: location == null
                      ? const osm.LatLng(-4.381, -79.944)
                      : osm.LatLng(location.latitude, location.longitude),
                  initialZoom: location == null ? 14 : 16,
                  markers: _osmMarkers(location),
                  showCenterMarker: true,
                  attributionTop: 72,
                  onMapReady: () {
                    _mapCreated = true;
                    if (location != null && _pickup == null) {
                      final target =
                          osm.LatLng(location.latitude, location.longitude);
                      _setPickup(LatLng(target.latitude, target.longitude));
                      _osmController.move(target, 16);
                    }
                  },
                  onMoveEnd: (target) => _setPickup(
                    LatLng(target.latitude, target.longitude),
                  ),
                )
              : GoogleMap(
                  initialCameraPosition: initial,
                  style: isDark ? _darkMapStyle : null,
                  markers: markers,
                  myLocationEnabled: false,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: true,
                  compassEnabled: true,
                  onMapCreated: (controller) {
                    _controller = controller;
                    _mapCreated = true;
                  },
                  onCameraMove: (position) => _cameraTarget = position.target,
                  onCameraIdle: () {
                    if (_cameraTarget != null) {
                      _setPickup(_cameraTarget!);
                    }
                  },
                ),
        ),
        if (!kIsWeb)
          const Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Center(
                child: Icon(
                  Icons.location_on,
                  color: AppColors.red,
                  size: 48,
                ),
              ),
            ),
          ),
        Positioned(
          right: 18,
          bottom: 310,
          child: Material(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(15),
            elevation: 3,
            child: IconButton(
              onPressed: locationState.isLoading ? null : _centerLocation,
              tooltip: 'Centrar ubicación',
              icon: const Icon(Icons.my_location),
              color: AppColors.green,
            ),
          ),
        ),
        if (locationState.errorMessage != null)
          Positioned(
            left: 18,
            right: 18,
            bottom: 370,
            child: _LocationErrorCard(
              message: locationState.errorMessage!,
              state: locationState,
              onSettings: () async {
                final notifier = ref.read(locationProvider.notifier);
                if (!locationState.isServiceEnabled) {
                  await notifier.openLocationSettings();
                } else {
                  await notifier.openAppSettings();
                }
              },
            ),
          ),
      ],
    );
  }

  List<fm.Marker> _osmMarkers(LocationEntity? location) {
    if (location == null) return const [];
    return [
      fm.Marker(
        point: osm.LatLng(location.latitude, location.longitude),
        width: 36,
        height: 36,
        child: const Icon(
          Icons.my_location,
          color: AppColors.green,
          size: 26,
        ),
      ),
    ];
  }

  static const _darkMapStyle = '''
[
  {"elementType":"geometry","stylers":[{"color":"#101B16"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#B0BDB4"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#101B16"}]},
  {"featureType":"road","elementType":"geometry","stylers":[{"color":"#304137"}]},
  {"featureType":"road","elementType":"geometry.stroke","stylers":[{"color":"#192720"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#192720"}]},
  {"featureType":"poi","elementType":"geometry","stylers":[{"color":"#192720"}]}
]
''';
}

class _MapConfigurationPending extends StatelessWidget {
  const _MapConfigurationPending();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.map_outlined, size: 64),
          SizedBox(height: 16),
          Text(
            'Google Maps no está configurado',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 8),
          Text(
            'Agrega GOOGLE_MAPS_API_KEY mediante una configuración local segura.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _LocationErrorCard extends StatelessWidget {
  const _LocationErrorCard({
    required this.message,
    required this.state,
    required this.onSettings,
  });

  final String message;
  final LocationState state;
  final Future<void> Function() onSettings;

  @override
  Widget build(BuildContext context) {
    final permission = state.permission;
    final showSettings =
        permission?.name.contains('denied') == true || !state.isServiceEnabled;
    return Material(
      color: Theme.of(context).colorScheme.errorContainer,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(child: Text(message)),
            if (showSettings)
              TextButton(
                onPressed: () {
                  if (!state.isServiceEnabled) {
                    onSettings();
                  } else {
                    onSettings();
                  }
                },
                child: const Text('Abrir ajustes'),
              ),
          ],
        ),
      ),
    );
  }
}
