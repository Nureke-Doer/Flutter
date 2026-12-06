import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:habit_study_tracker/data/datasources/local/hive_storage.dart';
import 'package:habit_study_tracker/data/repositories/hive_photo_repository.dart';

import '../helpers/hive_test_utils.dart';

void main() {
  setUp(setUpTestHive);
  tearDown(tearDownTestHive);

  test(
    'фото сохраняются (base64), фильтруются по привычке и удаляются',
    () async {
      var tick = 0;
      final repo = HivePhotoRepository(
        testCollection(HiveBoxes.photos),
        clock: () => DateTime(2026, 9, 9, 10, tick++),
      );
      final bytes = Uint8List.fromList([1, 2, 3, 255]);
      final first = await repo.addPhoto('a', DateTime(2026, 9, 8), bytes);
      await repo.addPhoto('a', DateTime(2026, 9, 9), bytes);
      await repo.addPhoto('b', DateTime(2026, 9, 9), bytes);

      final photos = await repo.watchPhotos('a').first;
      expect(photos, hasLength(2));
      expect(photos.first.date, DateTime(2026, 9, 9)); // новые первыми
      expect(photos.last.bytes, bytes);

      await repo.deletePhoto(first.id);
      expect(await repo.watchPhotos('a').first, hasLength(1));
    },
  );
}
