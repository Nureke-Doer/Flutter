import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/place.dart';
import '../../../domain/repositories/place_repository.dart';

/// Места пользователя: список, добавление, изменение, удаление.
class PlacesCubit extends Cubit<List<Place>> {
  PlacesCubit({required PlaceRepository repository})
    : _repository = repository,
      super(const []) {
    _subscription = _repository.watchPlaces().listen(emit);
  }

  final PlaceRepository _repository;
  late final StreamSubscription<List<Place>> _subscription;

  Place? byId(String? id) {
    for (final p in state) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Сохраняет место и возвращает его (новому месту выдаётся id).
  Future<Place> save(Place place) async {
    final saved = place.id.isEmpty
        ? Place(
            id: 'place_${DateTime.now().microsecondsSinceEpoch}',
            name: place.name,
            latitude: place.latitude,
            longitude: place.longitude,
            kind: place.kind,
            radiusMeters: place.radiusMeters,
            note: place.note,
          )
        : place;
    await _repository.savePlace(saved);
    return saved;
  }

  Future<void> delete(String id) => _repository.deletePlace(id);

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
