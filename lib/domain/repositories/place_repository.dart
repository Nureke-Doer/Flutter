import '../entities/place.dart';

/// Места пользователя (хранятся локально и синхронизируются, как привычки).
abstract interface class PlaceRepository {
  Stream<List<Place>> watchPlaces();

  Future<void> savePlace(Place place);

  Future<void> deletePlace(String id);
}
