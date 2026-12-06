import '../entities/location_result.dart';

/// Доступ к геопозиции устройства (реализация — пакет geolocator).
abstract interface class LocationRepository {
  /// Текущая позиция. Если разрешения ещё нет — [request]: спросить
  /// пользователя (`true`) или только проверить без диалога (`false`).
  Future<LocationResult> currentPosition({bool request = true});

  /// Открыть настройки приложения (после отказа «навсегда»).
  Future<void> openAppSettings();

  /// Открыть настройки геолокации телефона.
  Future<void> openLocationSettings();
}
