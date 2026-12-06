import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../../core/utils/date_utils.dart';

/// Фото-подтверждение выполнения привычки (фотодневник, неделя 11).
class HabitPhoto extends Equatable {
  HabitPhoto({
    required this.id,
    required this.habitId,
    required DateTime date,
    required this.bytes,
    required this.createdAt,
  }) : date = dateOnly(date);

  final String id;
  final String habitId;
  final DateTime date;

  /// Сжатое JPEG-изображение.
  final Uint8List bytes;
  final DateTime createdAt;

  // Байты в сравнение не входят: сравнивать мегабайты при каждом
  // обновлении состояния дорого, а id однозначно определяет фото.
  @override
  List<Object?> get props => [id, habitId, date, createdAt];
}
