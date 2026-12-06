import 'package:flutter/material.dart';

import '../../../core/maps/maps_config.dart';
import '../../../domain/entities/geo_point.dart';
import 'fake_map_view.dart';
import 'google_map_view.dart';
import 'osm_map_view.dart';

/// Маркер на карте.
class MapMarkerData {
  const MapMarkerData({
    required this.id,
    required this.point,
    required this.title,
    this.snippet = '',
    this.radiusMeters,
  });

  final String id;
  final GeoPoint point;

  /// Заголовок и подпись информационного окна.
  final String title;
  final String snippet;

  /// Если задан — вокруг маркера рисуется круг этого радиуса.
  final double? radiusMeters;
}

/// Карта приложения. Экраны работают только с этим виджетом и не знают,
/// какая карта под ним: Google Maps (если есть API-ключ) или
/// OpenStreetMap. Это тот же приём, что и Repository, только для UI.
class HabitMap extends StatelessWidget {
  const HabitMap({
    super.key,
    required this.markers,
    required this.center,
    this.zoom = 13,
    this.myLocation,
    this.onLongPress,
    this.onInfoTap,
  });

  final List<MapMarkerData> markers;

  /// Куда смотрит камера. При изменении карта плавно перемещается.
  final GeoPoint center;
  final double zoom;

  /// Текущая позиция пользователя (синий маркер).
  final GeoPoint? myLocation;

  /// Долгое нажатие на карту — например, добавить место.
  final ValueChanged<GeoPoint>? onLongPress;

  /// Нажатие на информационное окно маркера.
  final ValueChanged<String>? onInfoTap;

  @override
  Widget build(BuildContext context) {
    return switch (MapsConfig.backend) {
      MapBackend.google => GoogleMapView(map: this),
      MapBackend.openStreetMap => OsmMapView(map: this),
      MapBackend.fake => FakeMapView(map: this),
    };
  }
}
