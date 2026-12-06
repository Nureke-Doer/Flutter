// Неделя 13: сквозной integration-тест — настоящее приложение целиком
// (Hive, DI, GoRouter, BLoC), без подмен экранов.
//
// Сценарий: регистрация → создать привычку → отметить ✔ → увидеть серию.
//
// Запуск:
//   на телефоне / эмуляторе:  flutter test integration_test/app_flow_test.dart
//   на Linux (как в CI):      xvfb-run flutter test integration_test/app_flow_test.dart -d linux
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_study_tracker/app.dart';
import 'package:habit_study_tracker/core/di/injection.dart';
import 'package:habit_study_tracker/domain/repositories/auth_repository.dart';
import 'package:habit_study_tracker/presentation/widgets/habit_tile.dart';
import 'package:hive_ce/hive.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/in_memory_auth.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    // Чистое состояние: свои настройки и отдельная папка Hive.
    SharedPreferences.setMockInitialValues({'settings.language': 'ru'});
    await getIt.reset();
    final dir = await Directory.systemTemp.createTemp('integration_');
    Hive.init(dir.path);
    await configureDependencies();
    // Регистрация «как в Firebase», но без сети.
    getIt
      ..unregister<AuthRepository>()
      ..registerSingleton<AuthRepository>(InMemoryAuthRepository());
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await getIt.reset();
  });

  testWidgets('регистрация → новая привычка → ✔ → серия 1 день', (
    tester,
  ) async {
    await tester.pumpWidget(const HabitStudyTrackerApp());
    await tester.pumpAndSettle();

    // 1. Регистрация (до входа приложение показывает только экран входа).
    expect(find.text('Регистрация'), findsOneWidget);
    await tester.tap(find.text('Регистрация'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('nameField')), 'Нурым');
    await tester.enterText(
      find.byKey(const Key('emailField')),
      'student@almau.edu.kz',
    );
    await tester.enterText(find.byKey(const Key('passwordField')), 'secret1');
    await tester.tap(find.byKey(const Key('submitButton')));
    await tester.pumpAndSettle();

    // После регистрации redirect ведёт на «Сегодня».
    expect(find.text('Сегодня'), findsWidgets);

    // 2. Новая привычка.
    await tester.tap(find.text('Добавить'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('titleField')),
      'Решать задачи по Flutter',
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('saveButton')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();

    // 3. Отмечаем ✔ на «Сегодня».
    final tile = find.widgetWithText(HabitTile, 'Решать задачи по Flutter');
    await tester.scrollUntilVisible(
      tile,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    // Карточка внизу экрана может оказаться под кнопкой «Добавить» —
    // поднимаем её к середине экрана.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: tile, matching: find.byType(EntryButton)),
    );
    await tester.pumpAndSettle();

    // 4. Серия — 1 день: на карточке и в деталях привычки.
    expect(
      find.descendant(of: tile, matching: find.text('1 день')),
      findsOneWidget,
    );
    await tester.tap(find.text('Решать задачи по Flutter'));
    await tester.pumpAndSettle();
    expect(find.text('Текущая серия'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text('Текущая серия'),
        matching: find.byType(Card),
      ),
      findsOneWidget,
    );
    final streakCard = find.ancestor(
      of: find.text('Текущая серия'),
      matching: find.byType(Card),
    );
    expect(
      find.descendant(of: streakCard, matching: find.text('1')),
      findsOneWidget,
    );
  });
}
