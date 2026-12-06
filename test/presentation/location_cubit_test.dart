import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_study_tracker/domain/entities/geo_point.dart';
import 'package:habit_study_tracker/domain/entities/location_result.dart';
import 'package:habit_study_tracker/presentation/blocs/location/location_cubit.dart';

import '../helpers/fakes.dart';

void main() {
  const point = GeoPoint(43.24, 76.95);

  blocTest<LocationCubit, LocationState>(
    'позиция найдена',
    build: () => LocationCubit(
      repository: FakeLocationRepository(const LocationFound(point)),
    ),
    act: (c) => c.locate(),
    expect: () => const [
      LocationState(status: LocationStatus.loading),
      LocationState(status: LocationStatus.found, position: point),
    ],
  );

  final cases = {
    const LocationPermissionDenied(): LocationStatus.denied,
    const LocationPermissionDeniedForever(): LocationStatus.deniedForever,
    const LocationServiceDisabled(): LocationStatus.serviceDisabled,
    const LocationFailed('timeout'): LocationStatus.failed,
  };
  for (final MapEntry(key: result, value: status) in cases.entries) {
    blocTest<LocationCubit, LocationState>(
      'отказ / ошибка: ${result.runtimeType} → $status',
      build: () => LocationCubit(repository: FakeLocationRepository(result)),
      act: (c) => c.locate(),
      expect: () => [
        const LocationState(status: LocationStatus.loading),
        LocationState(status: status),
      ],
    );
  }

  test(
    'тихая проверка не спрашивает разрешение и не показывает отказ',
    () async {
      final repo = FakeLocationRepository(const LocationPermissionDenied());
      final cubit = LocationCubit(repository: repo);
      await cubit.locateSilently();
      expect(repo.requests, [false]);
      expect(cubit.state.status, LocationStatus.idle);

      repo.result = const LocationFound(point);
      await cubit.locateSilently();
      expect(cubit.state.position, point);
      await cubit.close();
    },
  );

  test('после отказа последняя позиция сохраняется', () async {
    final repo = FakeLocationRepository(const LocationFound(point));
    final cubit = LocationCubit(repository: repo);
    await cubit.locate();
    repo.result = const LocationServiceDisabled();
    await cubit.locate();
    expect(cubit.state.status, LocationStatus.serviceDisabled);
    expect(cubit.state.position, point);
    await cubit.close();
  });
}
