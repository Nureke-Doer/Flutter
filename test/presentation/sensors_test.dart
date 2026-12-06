import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_study_tracker/core/utils/date_utils.dart';
import 'package:habit_study_tracker/data/repositories/in_memory_habit_repository.dart';
import 'package:habit_study_tracker/domain/entities/device_info.dart';
import 'package:habit_study_tracker/domain/entities/habit.dart';
import 'package:habit_study_tracker/domain/entities/habit_entry.dart';
import 'package:habit_study_tracker/presentation/services/sensors_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_app.dart';

void main() {
  final created = DateTime.now().subtract(const Duration(days: 3));
  final stepsHabit = Habit(
    id: 'steps',
    title: 'Шаги',
    kind: HabitKind.numeric,
    unit: 'шагов',
    target: 8000,
    autoSource: HabitAutoSource.steps,
    categoryId: 'cat_sport',
    createdAt: created,
  );
  final phoneHabit = Habit(
    id: 'phone',
    title: 'Меньше телефона',
    kind: HabitKind.quit,
    target: 120,
    autoSource: HabitAutoSource.screenTime,
    categoryId: 'cat_quit',
    createdAt: created,
  );

  group('SensorsController', () {
    late InMemoryHabitRepository habits;
    late FakeDeviceRepository device;
    late SensorsController sensors;
    final now = DateTime(2026, 9, 9, 12);

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      habits = InMemoryHabitRepository(initial: [stepsHabit, phoneHabit]);
      device = FakeDeviceRepository(screenTime: const ScreenTimeMinutes(60));
      sensors = SensorsController(
        device: device,
        habits: habits,
        prefs: await SharedPreferences.getInstance(),
        clock: () => now,
      );
      await sensors.start();
    });

    tearDown(() => sensors.dispose());

    Future<EntryValue?> valueOf(String id) async {
      final entries = await habits.watchEntries().first;
      for (final e in entries) {
        if (e.habitId == id && e.date == dateOnly(now)) return e.value;
      }
      return null;
    }

    test('шаги с датчика записываются в привычку «Шаги»', () async {
      expect(await sensors.enableSteps(), isTrue);
      await sensors.onReading(10000);
      await sensors.onReading(14200);
      expect(sensors.stepsToday.value, 4200);
      expect(await valueOf('steps'), const EntryAmount(4200));
    });

    test('без разрешения шагомер не включается', () async {
      device.stepsGranted = false;
      expect(await sensors.enableSteps(), isFalse);
      expect(sensors.stepsError.value, isNotNull);
      expect(sensors.stepsEnabled, isFalse);
    });

    test('время экрана в пределах лимита — день не отмечается', () async {
      expect(await valueOf('phone'), isNull);
    });

    test('время экрана больше лимита — ✘', () async {
      device.screenTime = const ScreenTimeMinutes(185);
      await sensors.checkScreenTime();
      expect(await valueOf('phone'), const EntryFailed());
    });
  });

  testWidgets('Экран «Устройство»: заряд, модель, шагомер, время экрана', (
    tester,
  ) async {
    final device = FakeDeviceRepository(
      screenTime: const ScreenTimeNoPermission(),
    );
    await tester.pumpRouterApp(
      initialLocation: '/profile/device',
      habits: [stepsHabit],
      device: device,
    );
    expect(find.text('87%'), findsOneWidget);
    expect(find.textContaining('Pixel 8'), findsOneWidget);
    expect(
      find.text('Нужен доступ «Статистика использования»'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('grantUsageAccess')));
    expect(device.usageSettingsOpened, 1);

    await tester.tap(find.byKey(const Key('enableSteps')));
    await tester.pumpAndSettle();
    device.steps.add(5000);
    await tester.pumpAndSettle();
    device.steps.add(5321);
    await tester.pumpAndSettle();
    expect(find.text('321'), findsOneWidget);
  });

  testWidgets('В браузере / на iOS — понятное сообщение', (tester) async {
    await tester.pumpRouterApp(
      initialLocation: '/profile/device',
      device: FakeDeviceRepository(
        isSupported: false,
        battery: null,
        screenTime: const ScreenTimeUnsupported(),
      ),
    );
    expect(find.byKey(const Key('deviceUnsupported')), findsOneWidget);
    expect(find.byKey(const Key('enableSteps')), findsNothing);
  });

  testWidgets('Форма: числовая привычка с шагомером', (tester) async {
    await tester.pumpRouterApp(
      initialLocation: '/habit/steps/edit',
      habits: [stepsHabit.copyWith(autoSource: HabitAutoSource.none)],
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('autoSteps')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('autoSteps')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('saveButton')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();
    // Снова открываем форму — переключатель включён.
    await tester.tap(find.byTooltip('Изменить'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('autoSteps')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      tester.widget<SwitchListTile>(find.byKey(const Key('autoSteps'))).value,
      isTrue,
    );
  });
}
