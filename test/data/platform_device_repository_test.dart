import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_study_tracker/data/services/platform_device_repository.dart';
import 'package:habit_study_tracker/domain/entities/device_info.dart';

/// Платформенный канал проверяется без телефона: нативная сторона
/// подменяется обработчиком сообщений (так же отвечал бы Kotlin-код).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const methods = MethodChannel(PlatformDeviceRepository.methodChannelName);
  const steps = EventChannel(PlatformDeviceRepository.stepsChannelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  final calls = <String>[];
  var usageAccess = true;

  setUp(() {
    calls.clear();
    usageAccess = true;
    messenger.setMockMethodCallHandler(methods, (call) async {
      calls.add(call.method);
      switch (call.method) {
        case 'getBatteryLevel':
          return 76;
        case 'getDeviceInfo':
          return {
            'manufacturer': 'Samsung',
            'model': 'A54',
            'androidVersion': '15',
            'sdkInt': 35,
          };
        case 'getScreenTimeMinutes':
          if (!usageAccess) {
            throw PlatformException(code: 'NO_PERMISSION');
          }
          return 95;
        case 'hasStepSensor':
          return true;
        case 'requestActivityPermission':
          return true;
        case 'openUsageAccessSettings':
          return null;
      }
      throw MissingPluginException();
    });
  });

  tearDown(() => messenger.setMockMethodCallHandler(methods, null));

  PlatformDeviceRepository repo({bool supported = true}) =>
      PlatformDeviceRepository(
        supported: supported,
        requestActivityPermission: () async => true,
      );

  test('заряд и сведения об устройстве', () async {
    expect(await repo().batteryLevel(), 76);
    expect(
      await repo().deviceInfo(),
      const DeviceInfo(
        manufacturer: 'Samsung',
        model: 'A54',
        androidVersion: '15',
        sdkInt: 35,
      ),
    );
  });

  test('время экрана и отсутствие доступа', () async {
    expect((await repo().screenTimeToday() as ScreenTimeMinutes).minutes, 95);
    usageAccess = false;
    expect(await repo().screenTimeToday(), isA<ScreenTimeNoPermission>());
    await repo().openUsageAccessSettings();
    expect(calls, contains('openUsageAccessSettings'));
  });

  test(
    'не Android (браузер, iOS) — «недоступно», канал не вызывается',
    () async {
      final r = repo(supported: false);
      expect(await r.batteryLevel(), isNull);
      expect(await r.screenTimeToday(), isA<ScreenTimeUnsupported>());
      expect(await r.stepCounter().toList(), isEmpty);
      expect(calls, isEmpty);
    },
  );

  test('неизвестный метод — null, приложение не падает', () async {
    messenger.setMockMethodCallHandler(
      methods,
      (_) async => throw MissingPluginException(),
    );
    expect(await repo().batteryLevel(), isNull);
  });

  test('разрешение шагомера: есть датчик и разрешение', () async {
    expect(await repo().requestStepsPermission(), isTrue);
  });

  test('разрешение запрашивается через свой канал', () async {
    final r = PlatformDeviceRepository(supported: true);
    expect(await r.requestStepsPermission(), isTrue);
    expect(calls, ['hasStepSensor', 'requestActivityPermission']);
  });

  test('шагомер: поток показаний из EventChannel', () async {
    messenger.setMockStreamHandler(
      steps,
      MockStreamHandler.inline(
        onListen: (_, sink) {
          sink.success(1200);
          sink.success(1205);
          sink.endOfStream();
        },
      ),
    );
    expect(await repo().stepCounter().toList(), [1200, 1205]);
    messenger.setMockStreamHandler(steps, null);
  });
}
