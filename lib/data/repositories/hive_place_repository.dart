import '../../domain/entities/place.dart';
import '../../domain/repositories/place_repository.dart';
import '../datasources/local/local_collection.dart';
import '../models/place_model.dart';

/// Места в Hive (коллекция `places`, синхронизируется с Firestore).
class HivePlaceRepository implements PlaceRepository {
  HivePlaceRepository(this._collection);

  final LocalCollection _collection;

  static List<Place> _map(List<Map<String, dynamic>> raw) {
    final list = <Place>[];
    for (final json in raw) {
      try {
        list.add(PlaceModel.fromJson(json).toEntity());
      } on Object {
        continue;
      }
    }
    list.sort((a, b) => a.name.compareTo(b.name));
    return List.unmodifiable(list);
  }

  @override
  Stream<List<Place>> watchPlaces() => _collection.watch().map(_map);

  @override
  Future<void> savePlace(Place place) =>
      _collection.put(place.id, PlaceModel.fromEntity(place).toJson());

  @override
  Future<void> deletePlace(String id) => _collection.delete(id);
}
