/// Какая карта используется.
enum MapBackend {
  /// Google Maps (нужен API-ключ).
  google,

  /// OpenStreetMap через flutter_map — работает без ключа.
  openStreetMap,

  /// Простая заглушка без карты — для widget-тестов.
  fake,
}

/// Настройки карты.
///
/// Ключ Google Maps передаётся при запуске:
/// `flutter run --dart-define=MAPS_API_KEY=ваш_ключ`
/// (для Android его также нужно указать в `android/local.properties`,
/// см. README → неделя 9). Без ключа приложение показывает карту
/// OpenStreetMap — всё остальное работает так же.
abstract final class MapsConfig {
  static const googleMapsApiKey = String.fromEnvironment('MAPS_API_KEY');

  /// Можно переопределить в тестах (`MapsConfig.backend = MapBackend.fake`).
  static MapBackend backend = googleMapsApiKey.isEmpty
      ? MapBackend.openStreetMap
      : MapBackend.google;

  /// Центр карты по умолчанию — Алматы.
  static const defaultLatitude = 43.2380;
  static const defaultLongitude = 76.9450;
}
