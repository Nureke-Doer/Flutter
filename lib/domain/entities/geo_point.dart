import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// Точка на карте (широта и долгота в градусах).
class GeoPoint extends Equatable {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  /// Расстояние до [other] в метрах по формуле гаверсинусов
  /// (Земля считается шаром радиусом 6 371 км; ошибка < 0,5 %).
  double distanceTo(GeoPoint other) {
    const earthRadius = 6371000.0;
    double rad(double deg) => deg * math.pi / 180;
    final dLat = rad(other.latitude - latitude);
    final dLon = rad(other.longitude - longitude);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(latitude)) *
            math.cos(rad(other.latitude)) *
            math.pow(math.sin(dLon / 2), 2);
    return 2 * earthRadius * math.asin(math.sqrt(a));
  }

  @override
  List<Object?> get props => [latitude, longitude];
}
