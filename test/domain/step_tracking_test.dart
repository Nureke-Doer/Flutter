import 'package:flutter_test/flutter_test.dart';
import 'package:habit_study_tracker/domain/services/step_tracking.dart';

void main() {
  final morning = DateTime(2026, 9, 9, 8);
  final evening = DateTime(2026, 9, 9, 20);
  final nextDay = DateTime(2026, 9, 10, 9);

  test('первое показание дня — отсчёт с нуля', () {
    final day = updateStepDay(null, 12000, morning);
    expect(day.steps, 0);
    expect(day.baseline, 12000);
  });

  test('шаги за день = показание − показание утром', () {
    final first = updateStepDay(null, 12000, morning);
    final later = updateStepDay(first, 15500, evening);
    expect(later.steps, 3500);
  });

  test('новый день — новый отсчёт', () {
    final today = updateStepDay(
      updateStepDay(null, 100, morning),
      900,
      evening,
    );
    final tomorrow = updateStepDay(today, 950, nextDay);
    expect(tomorrow.steps, 0);
    expect(tomorrow.day, DateTime(2026, 9, 10));
  });

  test('перезагрузка телефона: насчитанное за день сохраняется', () {
    var day = updateStepDay(null, 5000, morning);
    day = updateStepDay(day, 7000, morning.add(const Duration(hours: 2)));
    expect(day.steps, 2000);
    // Перезагрузка — датчик начал с нуля.
    day = updateStepDay(day, 300, evening);
    expect(day.steps, 2300);
    day = updateStepDay(day, 1300, evening.add(const Duration(minutes: 30)));
    expect(day.steps, 3300);
  });

  test('сохранение в JSON и обратно', () {
    final day = updateStepDay(updateStepDay(null, 10, morning), 70, evening);
    expect(StepDay.fromJson(day.toJson()), day);
    expect(StepDay.fromJson({'oops': 1}), isNull);
  });

  test('время экрана больше лимита — срыв', () {
    expect(isScreenTimeOverLimit(121, 120), isTrue);
    expect(isScreenTimeOverLimit(120, 120), isFalse);
  });
}
