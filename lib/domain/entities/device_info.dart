import 'package:equatable/equatable.dart';

/// Сведения об устройстве из собственного Platform Channel (Kotlin).
class DeviceInfo extends Equatable {
  const DeviceInfo({
    required this.manufacturer,
    required this.model,
    required this.androidVersion,
    required this.sdkInt,
  });

  final String manufacturer;
  final String model;
  final String androidVersion;
  final int sdkInt;

  @override
  List<Object?> get props => [manufacturer, model, androidVersion, sdkInt];
}

/// Время экрана за сегодня.
sealed class ScreenTimeResult {
  const ScreenTimeResult();
}

final class ScreenTimeMinutes extends ScreenTimeResult {
  const ScreenTimeMinutes(this.minutes);

  final int minutes;
}

/// Нужен доступ «Статистика использования» (выдаётся в настройках).
final class ScreenTimeNoPermission extends ScreenTimeResult {
  const ScreenTimeNoPermission();
}

/// Платформа не поддерживает (браузер, iOS).
final class ScreenTimeUnsupported extends ScreenTimeResult {
  const ScreenTimeUnsupported();
}
