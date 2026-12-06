import '../entities/geo_point.dart';
import '../entities/habit.dart';
import '../entities/place.dart';

/// Место рядом с пользователем и привязанные к нему привычки.
class NearbyPlace {
  const NearbyPlace({
    required this.place,
    required this.distanceMeters,
    required this.habits,
  });

  final Place place;
  final double distanceMeters;
  final List<Habit> habits;
}

/// Места, в радиусе которых находится [position], с привычками, которые
/// к ним привязаны и ещё не выполнены сегодня. Ближайшие — первыми.
List<NearbyPlace> findNearbyPlaces({
  required GeoPoint position,
  required List<Place> places,
  required List<Habit> habits,
  required bool Function(Habit habit) isDoneToday,
}) {
  final result = <NearbyPlace>[];
  for (final place in places) {
    final distance = position.distanceTo(
      GeoPoint(place.latitude, place.longitude),
    );
    if (distance > place.radiusMeters) continue;
    final linked = habits
        .where((h) => !h.archived && h.placeId == place.id && !isDoneToday(h))
        .toList();
    if (linked.isEmpty) continue;
    result.add(
      NearbyPlace(place: place, distanceMeters: distance, habits: linked),
    );
  }
  result.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
  return result;
}
