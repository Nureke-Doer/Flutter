import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/date_utils.dart';
import '../../domain/entities/device_info.dart';
import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_entry.dart';
import '../../domain/repositories/device_repository.dart';
import '../../domain/repositories/habit_repository.dart';
import '../../domain/services/step_tracking.dart';

/// Автоматические отметки с датчиков телефона (неделя 11).
///
/// - **Шагомер**: показания датчика превращаются в шаги за сегодня
///   (`updateStepDay`) и записываются в числовые привычки с источником
///   «Шагомер».
/// - **Время экрана**: если за сегодня больше лимита — привычка
///   «меньше телефона» отмечается ✘.
class SensorsController {
  SensorsController({
    required DeviceRepository device,
    required HabitRepository habits,
    required SharedPreferences prefs,
    DateTime Function()? clock,
  }) : _device = device,
       _habitsRepo = habits,
       _prefs = prefs,
       _clock = clock ?? DateTime.now;

  static const stepsEnabledKey = 'steps.enabled';
  static const stepDayKey = 'steps.day';

  final DeviceRepository _device;
  final HabitRepository _habitsRepo;
  final SharedPreferences _prefs;
  final DateTime Function() _clock;

  /// Шаги за сегодня (`null` — шагомер не включён).
  final stepsToday = ValueNotifier<int?>(null);

  /// Ошибка шагомера (нет датчика / нет разрешения).
  final stepsError = ValueNotifier<String?>(null);
  final screenTime = ValueNotifier<ScreenTimeResult?>(null);

  StreamSubscription<int>? _stepsSub;
  StreamSubscription<List<Habit>>? _habitsSub;
  List<Habit> _habits = const [];
  int? _lastWritten;

  bool get stepsEnabled => _prefs.getBool(stepsEnabledKey) ?? false;

  /// Запуск при старте приложения: шагомер — только если пользователь
  /// уже включал его (без неожиданных запросов разрешений).
  Future<void> start() async {
    if (!_device.isSupported) return;
    _habits = await _habitsRepo.watchHabits().first;
    _habitsSub = _habitsRepo.watchHabits().listen((h) => _habits = h);
    if (stepsEnabled) _listenSteps();
    await checkScreenTime();
  }

  /// Кнопка «Включить шагомер»: разрешение + подписка на датчик.
  Future<bool> enableSteps() async {
    final granted = await _device.requestStepsPermission();
    if (!granted) {
      stepsError.value = 'denied';
      return false;
    }
    await _prefs.setBool(stepsEnabledKey, true);
    stepsError.value = null;
    _listenSteps();
    return true;
  }

  void _listenSteps() {
    _stepsSub ??= _device.stepCounter().listen(
      onReading,
      onError: (Object e) => stepsError.value = e.toString(),
    );
  }

  /// Новое показание датчика (публичный — для тестов).
  @visibleForTesting
  Future<void> onReading(int reading) async {
    final raw = _prefs.getString(stepDayKey);
    final previous = raw == null
        ? null
        : StepDay.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    final day = updateStepDay(previous, reading, _clock());
    await _prefs.setString(stepDayKey, jsonEncode(day.toJson()));
    stepsToday.value = day.steps;

    // Пишем не чаще, чем раз в 10 шагов: датчик присылает каждый шаг.
    if (_lastWritten != null && (day.steps - _lastWritten!).abs() < 10) {
      return;
    }
    _lastWritten = day.steps;
    for (final habit in _habits) {
      if (habit.archived || habit.autoSource != HabitAutoSource.steps) continue;
      await _habitsRepo.setEntry(
        habit.id,
        day.day,
        EntryAmount(day.steps.toDouble()),
      );
    }
  }

  /// Время экрана: обновить показание и отметить срыв, если лимит превышен.
  Future<void> checkScreenTime() async {
    final result = await _device.screenTimeToday();
    screenTime.value = result;
    if (result is! ScreenTimeMinutes) return;
    final today = dateOnly(_clock());
    for (final habit in _habits) {
      final limit = habit.target;
      if (habit.archived ||
          habit.autoSource != HabitAutoSource.screenTime ||
          limit == null) {
        continue;
      }
      if (isScreenTimeOverLimit(result.minutes, limit)) {
        await _habitsRepo.setEntry(habit.id, today, const EntryFailed());
      }
    }
  }

  Future<void> dispose() async {
    await _stepsSub?.cancel();
    await _habitsSub?.cancel();
  }
}
