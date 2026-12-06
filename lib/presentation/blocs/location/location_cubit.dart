import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/geo_point.dart';
import '../../../domain/entities/location_result.dart';
import '../../../domain/repositories/location_repository.dart';

enum LocationStatus {
  /// Ещё не запрашивали.
  idle,
  loading,
  found,
  serviceDisabled,
  denied,
  deniedForever,
  failed,
}

class LocationState extends Equatable {
  const LocationState({this.status = LocationStatus.idle, this.position});

  final LocationStatus status;

  /// Последняя известная позиция (остаётся и после неудачного запроса).
  final GeoPoint? position;

  @override
  List<Object?> get props => [status, position];
}

/// Текущая геопозиция пользователя и обработка отказов.
class LocationCubit extends Cubit<LocationState> {
  LocationCubit({required LocationRepository repository})
    : _repository = repository,
      super(const LocationState());

  final LocationRepository _repository;

  /// Определить позицию. [request] = false — не показывать системный
  /// диалог разрешения (используется при запуске для подсказки «вы рядом»).
  Future<void> locate({bool request = true}) async {
    emit(
      LocationState(status: LocationStatus.loading, position: state.position),
    );
    final result = await _repository.currentPosition(request: request);
    emit(switch (result) {
      LocationFound(:final point) => LocationState(
        status: LocationStatus.found,
        position: point,
      ),
      LocationServiceDisabled() => LocationState(
        status: LocationStatus.serviceDisabled,
        position: state.position,
      ),
      LocationPermissionDenied() => LocationState(
        status: LocationStatus.denied,
        position: state.position,
      ),
      LocationPermissionDeniedForever() => LocationState(
        status: LocationStatus.deniedForever,
        position: state.position,
      ),
      LocationFailed() => LocationState(
        status: LocationStatus.failed,
        position: state.position,
      ),
    });
  }

  /// Тихая проверка при запуске: без диалога и без плашек об отказе.
  /// Если разрешение уже есть — запоминаем позицию для подсказки «вы рядом».
  Future<void> locateSilently() async {
    final result = await _repository.currentPosition(request: false);
    if (result is LocationFound && !isClosed) {
      emit(LocationState(status: LocationStatus.found, position: result.point));
    }
  }

  Future<void> openAppSettings() => _repository.openAppSettings();

  Future<void> openLocationSettings() => _repository.openLocationSettings();
}
