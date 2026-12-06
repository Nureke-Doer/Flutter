import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../../domain/entities/geo_point.dart';
import '../../domain/entities/location_result.dart';
import '../../domain/repositories/location_repository.dart';

/// Геопозиция через пакет geolocator (Android, iOS, браузер).
///
/// Порядок проверок важен: сначала включена ли геолокация на телефоне,
/// потом разрешение, и только потом запрос координат.
class GeolocatorLocationRepository implements LocationRepository {
  @override
  Future<LocationResult> currentPosition({bool request = true}) async {
    try {
      // В браузере службы «геолокация выключена» нет — сразу к разрешению.
      if (!kIsWeb && !await Geolocator.isLocationServiceEnabled()) {
        return const LocationServiceDisabled();
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && request) {
        permission = await Geolocator.requestPermission();
      }
      switch (permission) {
        case LocationPermission.denied:
        case LocationPermission.unableToDetermine:
          return const LocationPermissionDenied();
        case LocationPermission.deniedForever:
          return const LocationPermissionDeniedForever();
        case LocationPermission.whileInUse:
        case LocationPermission.always:
          break;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return LocationFound(GeoPoint(position.latitude, position.longitude));
    } on Object catch (e) {
      return LocationFailed(e.toString());
    }
  }

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}
