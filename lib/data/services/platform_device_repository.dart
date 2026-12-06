import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/device_info.dart';
import '../../domain/repositories/device_repository.dart';

/// Dart-сторона собственного Platform Channel (неделя 11).
///
/// Нативный код — `android/app/src/main/kotlin/.../MainActivity.kt`.
/// MethodChannel — запрос/ответ (`invokeMethod`), EventChannel — поток
/// событий (шагомер). Ошибки платформы (`PlatformException`) и отсутствие
/// нативной части (`MissingPluginException` — браузер, iOS) превращаются
/// в «недоступно», приложение не падает.
class PlatformDeviceRepository implements DeviceRepository {
  PlatformDeviceRepository({
    MethodChannel? methods,
    EventChannel? steps,
    bool? supported,
    Future<bool> Function()? requestActivityPermission,
  }) : _methods = methods ?? const MethodChannel(methodChannelName),
       _steps = steps ?? const EventChannel(stepsChannelName),
       _supported =
           supported ??
           (!kIsWeb && defaultTargetPlatform == TargetPlatform.android),
       _requestActivityPermission = requestActivityPermission;

  static const methodChannelName = 'kz.almau.habit_study_tracker/device';
  static const stepsChannelName = 'kz.almau.habit_study_tracker/steps';

  final MethodChannel _methods;
  final EventChannel _steps;
  final bool _supported;

  /// Для тестов; по умолчанию — метод `requestActivityPermission` канала.
  final Future<bool> Function()? _requestActivityPermission;

  @override
  bool get isSupported => _supported;

  Future<T?> _call<T>(String method) async {
    if (!_supported) return null;
    try {
      return await _methods.invokeMethod<T>(method);
    } on PlatformException catch (e) {
      debugPrint('$method: ${e.code} ${e.message}');
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<int?> batteryLevel() => _call<int>('getBatteryLevel');

  @override
  Future<DeviceInfo?> deviceInfo() async {
    final map = await _call<Map<Object?, Object?>>('getDeviceInfo');
    if (map == null) return null;
    return DeviceInfo(
      manufacturer: map['manufacturer'] as String? ?? '',
      model: map['model'] as String? ?? '',
      androidVersion: map['androidVersion'] as String? ?? '',
      sdkInt: map['sdkInt'] as int? ?? 0,
    );
  }

  @override
  Future<ScreenTimeResult> screenTimeToday() async {
    if (!_supported) return const ScreenTimeUnsupported();
    try {
      final minutes = await _methods.invokeMethod<int>('getScreenTimeMinutes');
      return minutes == null
          ? const ScreenTimeUnsupported()
          : ScreenTimeMinutes(minutes);
    } on PlatformException catch (e) {
      return e.code == 'NO_PERMISSION'
          ? const ScreenTimeNoPermission()
          : const ScreenTimeUnsupported();
    } on MissingPluginException {
      return const ScreenTimeUnsupported();
    }
  }

  @override
  Future<void> openUsageAccessSettings() =>
      _call<void>('openUsageAccessSettings');

  @override
  Future<bool> requestStepsPermission() async {
    final hasSensor = await _call<bool>('hasStepSensor') ?? false;
    if (!hasSensor) return false;
    // Разрешение «Физическая активность» запрашивает Kotlin-код
    // (requestPermissions), ответ приходит после выбора пользователя.
    final request = _requestActivityPermission;
    if (request != null) return request();
    return await _call<bool>('requestActivityPermission') ?? false;
  }

  @override
  Stream<int> stepCounter() => _supported
      ? _steps.receiveBroadcastStream().map((e) => (e as num).toInt())
      : const Stream.empty();
}
