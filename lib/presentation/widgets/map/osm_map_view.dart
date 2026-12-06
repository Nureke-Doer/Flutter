import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/geo_point.dart';
import 'habit_map.dart';

/// Карта OpenStreetMap (пакет flutter_map) — запасной вариант, когда
/// ключа Google Maps нет. Информационное окно сделано своей карточкой:
/// нажатие на маркер показывает его над картой.
class OsmMapView extends StatefulWidget {
  const OsmMapView({super.key, required this.map});

  final HabitMap map;

  @override
  State<OsmMapView> createState() => _OsmMapViewState();
}

class _OsmMapViewState extends State<OsmMapView> {
  final _controller = MapController();
  String? _selectedId;

  static LatLng _latLng(GeoPoint p) => LatLng(p.latitude, p.longitude);

  @override
  void didUpdateWidget(OsmMapView old) {
    super.didUpdateWidget(old);
    if (old.map.center != widget.map.center) {
      _controller.move(_latLng(widget.map.center), widget.map.zoom);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final map = widget.map;
    final scheme = Theme.of(context).colorScheme;
    MapMarkerData? selected;
    for (final m in map.markers) {
      if (m.id == _selectedId) selected = m;
    }

    return Stack(
      children: [
        FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: _latLng(map.center),
            initialZoom: map.zoom,
            onTap: (_, _) => setState(() => _selectedId = null),
            onLongPress: map.onLongPress == null
                ? null
                : (_, p) => map.onLongPress!(GeoPoint(p.latitude, p.longitude)),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              // Правила OpenStreetMap требуют указывать приложение.
              userAgentPackageName: 'kz.almau.habit_study_tracker',
            ),
            CircleLayer(
              circles: [
                for (final m in map.markers)
                  if (m.radiusMeters != null)
                    CircleMarker(
                      point: _latLng(m.point),
                      radius: m.radiusMeters!,
                      useRadiusInMeter: true,
                      color: scheme.primary.withValues(alpha: 0.12),
                      borderColor: scheme.primary,
                      borderStrokeWidth: 1,
                    ),
              ],
            ),
            MarkerLayer(
              markers: [
                for (final m in map.markers)
                  Marker(
                    point: _latLng(m.point),
                    width: 44,
                    height: 44,
                    alignment: Alignment.topCenter,
                    child: GestureDetector(
                      key: Key('marker_${m.id}'),
                      onTap: () => setState(() => _selectedId = m.id),
                      child: Icon(
                        Icons.location_on,
                        size: 44,
                        color: m.id == _selectedId
                            ? scheme.tertiary
                            : scheme.error,
                      ),
                    ),
                  ),
                if (map.myLocation != null)
                  Marker(
                    point: _latLng(map.myLocation!),
                    width: 22,
                    height: 22,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                    ),
                  ),
              ],
            ),
            // Правила OpenStreetMap требуют подписи об источнике данных.
            SimpleAttributionLayer(
              builder: (_) => const Text('© OpenStreetMap contributors'),
            ),
          ],
        ),
        if (selected != null)
          Positioned(
            left: Gaps.m,
            right: Gaps.m,
            top: Gaps.m,
            child: _InfoWindow(
              marker: selected,
              onTap: () => map.onInfoTap?.call(selected!.id),
              onClose: () => setState(() => _selectedId = null),
            ),
          ),
      ],
    );
  }
}

/// Информационное окно маркера: название, подпись, нажатие — подробнее.
class _InfoWindow extends StatelessWidget {
  const _InfoWindow({
    required this.marker,
    required this.onTap,
    required this.onClose,
  });

  final MapMarkerData marker;
  final VoidCallback onTap;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: ListTile(
        key: const Key('infoWindow'),
        leading: const Icon(Icons.place),
        title: Text(marker.title),
        subtitle: marker.snippet.isEmpty ? null : Text(marker.snippet),
        onTap: onTap,
        trailing: IconButton(icon: const Icon(Icons.close), onPressed: onClose),
      ),
    );
  }
}
