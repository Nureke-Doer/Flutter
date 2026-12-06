import 'geo_point.dart';

/// Результат запроса текущей геопозиции.
///
/// `sealed`: экран обязан обработать каждый вариант — в том числе отказ
/// в разрешении и выключенную геолокацию.
sealed class LocationResult {
  const LocationResult();
}

final class LocationFound extends LocationResult {
  const LocationFound(this.point);

  final GeoPoint point;
}

/// Геолокация выключена в настройках телефона.
final class LocationServiceDisabled extends LocationResult {
  const LocationServiceDisabled();
}

/// Пользователь отказал в разрешении (можно спросить ещё раз).
final class LocationPermissionDenied extends LocationResult {
  const LocationPermissionDenied();
}

/// Отказ «навсегда»: спросить снова нельзя, только через настройки.
final class LocationPermissionDeniedForever extends LocationResult {
  const LocationPermissionDeniedForever();
}

/// Другая ошибка (таймаут, нет сигнала).
final class LocationFailed extends LocationResult {
  const LocationFailed(this.message);

  final String message;
}
