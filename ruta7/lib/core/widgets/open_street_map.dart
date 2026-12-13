import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class OpenStreetMap extends StatelessWidget {
  const OpenStreetMap({
    super.key,
    required this.controller,
    required this.initialCenter,
    required this.initialZoom,
    this.markers = const [],
    this.showCenterMarker = false,
    this.attributionTop = 8,
    this.onMoveEnd,
    this.onMapReady,
  });

  static const _tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const _userAgentPackageName = 'com.ruta7macara.ruta7_macara';

  final MapController controller;
  final LatLng initialCenter;
  final double initialZoom;
  final List<Marker> markers;
  final bool showCenterMarker;
  final double attributionTop;
  final ValueChanged<LatLng>? onMoveEnd;
  final VoidCallback? onMapReady;

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: initialCenter,
        initialZoom: initialZoom,
        onMapReady: onMapReady,
        onMapEvent: (event) {
          if (event is MapEventMoveEnd) {
            onMoveEnd?.call(event.camera.center);
          }
        },
      ),
      children: [
        TileLayer(
          urlTemplate: _tileUrl,
          userAgentPackageName: _userAgentPackageName,
          maxNativeZoom: 19,
        ),
        if (markers.isNotEmpty) MarkerLayer(markers: markers),
        if (showCenterMarker)
          const Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: Icon(
                  Icons.location_on,
                  color: Color(0xFFE53935),
                  size: 48,
                ),
              ),
            ),
          ),
        Positioned(
          top: attributionTop,
          right: 8,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(Radius.circular(4)),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              child: Text(
                '© OpenStreetMap contributors',
                style: TextStyle(fontSize: 10, color: Color(0xFF333333)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
