import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Firebase Crashlytics (неделя 14): отчёты о падениях приложения.
///
/// Включается, только если Firebase настроен (`flutterfire configure`)
/// и это не браузер (в web Crashlytics нет). В debug-сборке отчёты не
/// отправляются, чтобы не засорять консоль ошибками разработки.
abstract final class CrashReporting {
  static bool _enabled = false;

  static bool get isEnabled => _enabled;

  static Future<void> init() async {
    if (kIsWeb) return;
    final crashlytics = FirebaseCrashlytics.instance;
    await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
    // Ошибки фреймворка Flutter (build, layout, paint).
    FlutterError.onError = crashlytics.recordFlutterFatalError;
    // Остальные необработанные ошибки (асинхронный код, платформа).
    PlatformDispatcher.instance.onError = (error, stack) {
      crashlytics.recordError(error, stack, fatal: true);
      return true;
    };
    _enabled = true;
  }

  /// Привязать отчёты к пользователю (id, без email и имени).
  static Future<void> setUser(String? uid) async {
    if (!_enabled) return;
    await FirebaseCrashlytics.instance.setUserIdentifier(uid ?? '');
  }

  /// Проверка: отправить нефатальную ошибку (приложение не падает).
  static Future<void> sendTestReport() =>
      FirebaseCrashlytics.instance.recordError(
        StateError('Тестовый отчёт Crashlytics (неделя 14)'),
        StackTrace.current,
        reason: 'Кнопка «Отправить тестовый отчёт» в настройках',
      );

  /// Проверка: аварийно завершить приложение. Отчёт уйдёт в консоль
  /// Firebase при следующем запуске.
  static void testCrash() => FirebaseCrashlytics.instance.crash();
}
