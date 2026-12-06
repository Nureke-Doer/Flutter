import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../domain/entities/geo_point.dart';
import 'habit_map.dart';

/// Google Maps: маркеры с информационными окнами, круги радиусов,
/// долгое нажатие и перемещение камеры.
class GoogleMapView extends StatefulWidget {
  const GoogleMapView({super.key, required this.map});

  final HabitMap map;

  @override
  State<GoogleMapView> createState() => _GoogleMapViewState();
}

class _GoogleMapViewState extends State<GoogleMapView> {
  GoogleMapController? _controller;

  static LatLng _latLng(GeoPoint p) => LatLng(p.latitude, p.longitude);

  @override
  void didUpdateWidget(GoogleMapView old) {
    super.didUpdateWidget(old);
    if (old.map.center != widget.map.center) {
      _controller?.animateCamera(
        CameraUpdate.newLatLngZoom(_latLng(widget.map.center), widget.map.zoom),
      );
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final map = widget.map;
    final primary = Theme.of(context).colorScheme.primary;
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: _latLng(map.center),
        zoom: map.zoom,
      ),
      onMapCreated: (controller) => _controller = controller,
      onLongPress: map.onLongPress == null
          ? null
          : (p) => map.onLongPress!(GeoPoint(p.latitude, p.longitude)),
      myLocationButtonEnabled: false,
      markers: {
        for (final m in map.markers)
          Marker(
            markerId: MarkerId(m.id),
            position: _latLng(m.point),
            infoWindow: InfoWindow(
              title: m.title,
              snippet: m.snippet,
              onTap: () => map.onInfoTap?.call(m.id),
            ),
          ),
        if (map.myLocation != null)
          Marker(
            markerId: const MarkerId('__me__'),
            position: _latLng(map.myLocation!),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueAzure,
            ),
            zIndexInt: 1,
          ),
      },
      circles: {
        for (final m in map.markers)
          if (m.radiusMeters != null)
            Circle(
              circleId: CircleId(m.id),
              center: _latLng(m.point),
              radius: m.radiusMeters!,
              strokeWidth: 1,
              strokeColor: primary,
              fillColor: primary.withValues(alpha: 0.12),
            ),
      },
    );
  }
}
