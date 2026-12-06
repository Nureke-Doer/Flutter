import 'dart:typed_data';

import '../entities/habit_photo.dart';

/// Фотодневник привычек. Фото хранятся только на устройстве
/// (в облако не синхронизируются — это мегабайты на каждое фото).
abstract interface class PhotoRepository {
  /// Фото привычки, новые — первыми.
  Stream<List<HabitPhoto>> watchPhotos(String habitId);

  Future<HabitPhoto> addPhoto(String habitId, DateTime date, Uint8List bytes);

  Future<void> deletePhoto(String id);
}

/// Источник фото: камера или галерея (реализация — image_picker).
abstract interface class PhotoPicker {
  /// `null` — пользователь отменил выбор.
  Future<Uint8List?> pick({required bool fromCamera});
}
