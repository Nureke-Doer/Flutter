import 'package:equatable/equatable.dart';

import '../../core/utils/date_utils.dart';

/// Состояние подсчёта шагов за день (хранится между запусками).
///
/// Датчик Android отдаёт шаги с момента включения телефона, поэтому шаги
/// за день = текущее показание − показание в начале дня ([baseline]).
/// После перезагрузки датчик начинает с нуля: уже насчитанное за день
/// переносится в [carried].
class StepDay extends Equatable {
  const StepDay({
    required this.day,
    required this.baseline,
    this.carried = 0,
    this.lastReading = 0,
  });

  final DateTime day;
  final int baseline;
  final int carried;
  final int lastReading;

  int get steps => carried + (lastReading - baseline);

  Map<String, Object> toJson() => {
    'day': formatDay(day),
    'baseline': baseline,
    'carried': carried,
    'lastReading': lastReading,
  };

  static StepDay? fromJson(Map<String, dynamic> json) {
    try {
      return StepDay(
        day: parseDay(json['day'] as String),
        baseline: json['baseline'] as int,
        carried: json['carried'] as int? ?? 0,
        lastReading: json['lastReading'] as int? ?? 0,
      );
    } on Object {
      return null;
    }
  }

  @override
  List<Object?> get props => [day, baseline, carried, lastReading];
}

/// Обновляет [StepDay] новым показанием датчика [reading].
///
/// - новый день (или первый запуск) — отсчёт с текущего показания;
/// - показание меньше прошлого — телефон перезагружали: переносим
///   насчитанное и считаем от нуля.
StepDay updateStepDay(StepDay? previous, int reading, DateTime now) {
  final today = dateOnly(now);
  if (previous == null || !isSameDay(previous.day, today)) {
    return StepDay(day: today, baseline: reading, lastReading: reading);
  }
  if (reading < previous.lastReading) {
    return StepDay(
      day: today,
      baseline: 0,
      carried: previous.steps,
      lastReading: reading,
    );
  }
  return StepDay(
    day: today,
    baseline: previous.baseline,
    carried: previous.carried,
    lastReading: reading,
  );
}

/// Привычка «меньше телефона»: время экрана больше лимита — срыв (✘).
/// Пока лимит не превышен, день не отмечается (он ещё не закончился).
bool isScreenTimeOverLimit(int minutes, double limitMinutes) =>
    minutes > limitMinutes;
