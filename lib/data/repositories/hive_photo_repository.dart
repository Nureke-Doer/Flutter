import 'dart:convert';
import 'dart:typed_data';

import '../../core/utils/date_utils.dart';
import '../../domain/entities/habit_photo.dart';
import '../../domain/repositories/photo_repository.dart';
import '../datasources/local/local_collection.dart';

/// Фото в Hive: JPEG хранится строкой base64 (картинки сжаты до ~1280 px,
/// это 100–300 КБ на фото).
class HivePhotoRepository implements PhotoRepository {
  HivePhotoRepository(this._collection, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final LocalCollection _collection;
  final DateTime Function() _clock;

  static HabitPhoto? _parse(Map<String, dynamic> json) {
    try {
      return HabitPhoto(
        id: json['id'] as String,
        habitId: json['habitId'] as String,
        date: parseDay(json['date'] as String),
        bytes: base64Decode(json['data'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
    } on Object {
      return null;
    }
  }

  @override
  Stream<List<HabitPhoto>> watchPhotos(String habitId) =>
      _collection.watch().map(
        (raw) =>
            [
              for (final json in raw)
                if (json['habitId'] == habitId) ?_parse(json),
            ]..sort((a, b) {
              final byDate = b.date.compareTo(a.date);
              return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
            }),
      );

  @override
  Future<HabitPhoto> addPhoto(
    String habitId,
    DateTime date,
    Uint8List bytes,
  ) async {
    final now = _clock();
    final photo = HabitPhoto(
      id: 'photo_${now.microsecondsSinceEpoch}',
      habitId: habitId,
      date: date,
      bytes: bytes,
      createdAt: now,
    );
    await _collection.put(photo.id, {
      'id': photo.id,
      'habitId': habitId,
      'date': formatDay(photo.date),
      'data': base64Encode(bytes),
      'createdAt': now.toIso8601String(),
    });
    return photo;
  }

  @override
  Future<void> deletePhoto(String id) => _collection.delete(id);
}
