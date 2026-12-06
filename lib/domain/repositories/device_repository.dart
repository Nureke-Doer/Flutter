import '../entities/device_info.dart';

/// Возможности устройства (неделя 11): заряд, модель, время экрана, шагомер.
/// Реализация — собственный Platform Channel на Kotlin.
abstract interface class DeviceRepository {
  /// Работает ли нативная часть на этой платформе (только Android).
  bool get isSupported;

  /// Заряд батареи в процентах (`null` — недоступно).
  Future<int?> batteryLevel();

  Future<DeviceInfo?> deviceInfo();

  Future<ScreenTimeResult> screenTimeToday();

  Future<void> openUsageAccessSettings();

  /// Есть ли датчик шагов и выдано ли разрешение «Физическая активность».
  Future<bool> requestStepsPermission();

  /// Показания шагомера: шаги с момента включения телефона.
  Stream<int> stepCounter();
}
