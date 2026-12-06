import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/di/app_services.dart';
import 'core/di/injection.dart';
import 'core/firebase/crash_reporting.dart';
import 'core/firebase/firebase_setup.dart';
import 'core/maps/google_maps_loader.dart';
import 'core/maps/maps_config.dart';
import 'domain/repositories/auth_repository.dart';
import 'presentation/router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Hive хранит файлы в папке документов приложения.
  await Hive.initFlutter();
  // Firebase необязателен: без настроенного проекта приложение работает
  // в гостевом режиме (см. README → неделя 8).
  final firebaseReady = await initFirebase();
  // Неделя 14: отчёты о падениях (только с настроенным Firebase).
  if (firebaseReady) await CrashReporting.init();
  await configureDependencies(firebaseReady: firebaseReady);
  // Неделя 9: Google Maps в браузере (только если передан ключ).
  if (kIsWeb && MapsConfig.backend == MapBackend.google) {
    await loadGoogleMapsScript(MapsConfig.googleMapsApiKey);
  }

  final router = createRouter(auth: getIt<AuthRepository>());
  runApp(HabitStudyTrackerApp(router: router));
  unawaited(startAppServices(openRoute: router.go));
}
