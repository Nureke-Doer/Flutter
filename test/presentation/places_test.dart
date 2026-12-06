import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_study_tracker/domain/entities/geo_point.dart';
import 'package:habit_study_tracker/domain/entities/habit.dart';
import 'package:habit_study_tracker/domain/entities/location_result.dart';
import 'package:habit_study_tracker/domain/entities/place.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_app.dart';

void main() {
  final created = DateTime.now().subtract(const Duration(days: 2));
  final habits = [
    Habit(
      id: 'w',
      title: 'Тренировка',
      placeId: 'gym',
      categoryId: 'cat_sport',
      createdAt: created,
    ),
    Habit(
      id: 'r',
      title: 'Чтение',
      categoryId: 'cat_study',
      createdAt: created,
    ),
  ];
  const gym = Place(
    id: 'gym',
    name: 'Спортзал',
    latitude: 43.2380,
    longitude: 76.9450,
    kind: PlaceKind.gym,
  );

  testWidgets('Карта: маркеры, место и его привычки', (tester) async {
    await tester.pumpRouterApp(
      initialLocation: '/profile/places',
      habits: habits,
      places: FakePlaceRepository([gym]),
    );
    expect(find.text('Места на карте'), findsOneWidget);
    expect(find.byKey(const Key('marker_gym')), findsOneWidget);

    await tester.tap(find.byKey(const Key('placeTile_gym')));
    await tester.pumpAndSettle();
    expect(find.text('Привычки в этом месте'), findsOneWidget);
    expect(find.text('Тренировка'), findsWidgets);
  });

  testWidgets('Долгое нажатие на карту добавляет место', (tester) async {
    final places = FakePlaceRepository();
    await tester.pumpRouterApp(
      initialLocation: '/profile/places',
      habits: habits,
      places: places,
    );
    expect(find.text('Мест пока нет'), findsOneWidget);

    await tester.tap(find.byKey(const Key('fakeMapLongPress')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('placeName')), 'Коворкинг');
    await tester.tap(find.byKey(const Key('placeSave')));
    await tester.pumpAndSettle();

    expect(find.text('Коворкинг'), findsWidgets);
    expect(find.text('Мест пока нет'), findsNothing);
  });

  testWidgets('Отказ в разрешении: плашка и повторный запрос', (tester) async {
    final location = FakeLocationRepository(const LocationPermissionDenied());
    await tester.pumpRouterApp(
      initialLocation: '/profile/places',
      location: location,
    );
    await tester.tap(find.byKey(const Key('myLocation')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('locationBanner')), findsOneWidget);
    expect(find.textContaining('Нет доступа к геопозиции'), findsOneWidget);

    location.result = const LocationFound(GeoPoint(43.2, 76.9));
    await tester.tap(find.byKey(const Key('locationAction')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('locationBanner')), findsNothing);
    expect(find.byKey(const Key('fakeMyLocation')), findsOneWidget);
  });

  testWidgets('Отказ «навсегда» — кнопка открывает настройки', (tester) async {
    final location = FakeLocationRepository(
      const LocationPermissionDeniedForever(),
    );
    await tester.pumpRouterApp(
      initialLocation: '/profile/places',
      location: location,
    );
    await tester.tap(find.byKey(const Key('myLocation')));
    await tester.pumpAndSettle();
    expect(find.textContaining('в настройках приложения'), findsOneWidget);
    await tester.tap(find.byKey(const Key('locationAction')));
    expect(location.settingsOpened, 1);
  });

  testWidgets('Геолокация выключена — кнопка «Включить»', (tester) async {
    final location = FakeLocationRepository(const LocationServiceDisabled());
    await tester.pumpRouterApp(
      initialLocation: '/profile/places',
      location: location,
    );
    await tester.tap(find.byKey(const Key('myLocation')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('locationAction')));
    expect(location.locationSettingsOpened, 1);
  });

  testWidgets('Выбор места в настройках привычки', (tester) async {
    final router = await tester.pumpRouterApp(
      initialLocation: '/habit/r/edit',
      habits: habits,
      places: FakePlaceRepository([gym]),
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('placeField')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Не выбрано'), findsOneWidget);
    await tester.tap(find.byKey(const Key('placeField')));
    await tester.pumpAndSettle();
    expect(find.text('Выберите место'), findsOneWidget);

    await tester.tap(find.byKey(const Key('placeTile_gym')));
    await tester.pumpAndSettle();
    expect(find.text('Спортзал'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('saveButton')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();
    // Вернулись на детали привычки — там показано выбранное место.
    expect(locationOf(router), '/habit/r');
    await tester.scrollUntilVisible(
      find.byKey(const Key('habitPlace')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('habitPlace')), findsOneWidget);
  });

  testWidgets('«Сегодня»: подсказка, когда пользователь рядом с местом', (
    tester,
  ) async {
    final location = FakeLocationRepository(
      const LocationFound(GeoPoint(43.2382, 76.9451)),
    );
    await tester.pumpRouterApp(
      habits: habits,
      places: FakePlaceRepository([gym]),
      location: location,
    );
    // Позиция ещё не запрашивалась — подсказки нет.
    expect(find.byKey(const Key('nearbyBanner')), findsNothing);

    await tester.tap(find.text('Профиль'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('placesTile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('myLocation')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Сегодня'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('nearbyBanner')), findsOneWidget);
    expect(find.text('Вы рядом: Спортзал'), findsOneWidget);
  });
}
