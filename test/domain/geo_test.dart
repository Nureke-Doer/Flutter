import 'package:flutter_test/flutter_test.dart';
import 'package:habit_study_tracker/domain/entities/geo_point.dart';
import 'package:habit_study_tracker/domain/entities/habit.dart';
import 'package:habit_study_tracker/domain/entities/place.dart';
import 'package:habit_study_tracker/domain/services/nearby_places.dart';

void main() {
  const almaty = GeoPoint(43.2380, 76.9450);

  group('distanceTo', () {
    test('до самой себя — 0', () {
      expect(almaty.distanceTo(almaty), 0);
    });

    test('0,01° по широте ≈ 1,11 км', () {
      const north = GeoPoint(43.2480, 76.9450);
      expect(almaty.distanceTo(north), closeTo(1112, 5));
    });

    test('Алматы — Астана ≈ 970 км', () {
      const astana = GeoPoint(51.1694, 71.4491);
      expect(almaty.distanceTo(astana) / 1000, closeTo(970, 15));
    });
  });

  group('findNearbyPlaces', () {
    const gym = Place(
      id: 'gym',
      name: 'Спортзал',
      latitude: 43.2380,
      longitude: 76.9450,
      radiusMeters: 200,
    );
    const library = Place(
      id: 'lib',
      name: 'Библиотека',
      latitude: 43.2480, // ~1,1 км
      longitude: 76.9450,
    );
    final created = DateTime(2026, 9, 1);
    final workout = Habit(
      id: 'w',
      title: 'Тренировка',
      placeId: 'gym',
      createdAt: created,
    );
    final reading = Habit(
      id: 'r',
      title: 'Чтение',
      placeId: 'lib',
      createdAt: created,
    );

    List<NearbyPlace> find(GeoPoint me, {Set<String> done = const {}}) =>
        findNearbyPlaces(
          position: me,
          places: const [gym, library],
          habits: [workout, reading],
          isDoneToday: (h) => done.contains(h.id),
        );

    test('находит место в радиусе с невыполненной привычкой', () {
      final result = find(const GeoPoint(43.2385, 76.9450)); // ~55 м
      expect(result.single.place.id, 'gym');
      expect(result.single.habits.single.title, 'Тренировка');
      expect(result.single.distanceMeters, closeTo(56, 3));
    });

    test('вне радиуса — ничего', () {
      expect(find(const GeoPoint(43.2420, 76.9450)), isEmpty); // ~450 м
    });

    test('привычка уже выполнена — подсказка не нужна', () {
      expect(find(almaty, done: {'w'}), isEmpty);
    });

    test('архивные привычки и места без привычек не показываются', () {
      final result = findNearbyPlaces(
        position: almaty,
        places: const [gym],
        habits: [workout.copyWith(archived: true)],
        isDoneToday: (_) => false,
      );
      expect(result, isEmpty);
    });
  });
}
