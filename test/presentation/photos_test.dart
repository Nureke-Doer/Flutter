import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_study_tracker/domain/entities/habit.dart';
import 'package:habit_study_tracker/presentation/widgets/habit_tile.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_app.dart';

void main() {
  final habit = Habit(
    id: 'gym',
    title: 'Тренировка',
    categoryId: 'cat_sport',
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
  );

  testWidgets('Фото-подтверждение: фото в фотодневнике, день отмечен ✔', (
    tester,
  ) async {
    final picker = FakePhotoPicker();
    final router = await tester.pumpRouterApp(
      initialLocation: '/habit/gym',
      habits: [habit],
      photoPicker: picker,
    );

    await tester.scrollUntilVisible(
      find.byKey(const Key('photoProofButton')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('photoProofButton')));
    await tester.pumpAndSettle();
    // Выбор источника: камера.
    await tester.tap(find.byKey(const Key('photoFromCamera')));
    await tester.pumpAndSettle();
    expect(picker.calls, [true]);
    expect(find.text('Фото сохранено в фотодневник'), findsOneWidget);

    await tester.tap(find.byKey(const Key('photoDiaryButton')));
    await tester.pumpAndSettle();
    expect(locationOf(router), '/habit/gym/photos');
    expect(find.byKey(const Key('photo_p0')), findsOneWidget);

    // Полноэкранный просмотр и удаление.
    await tester.tap(find.byKey(const Key('photo_p0')));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await tester.tap(find.byKey(const Key('deletePhoto')));
    await tester.pumpAndSettle();
    expect(find.text('Фото пока нет'), findsOneWidget);

    // День отмечен выполненным.
    router.go('/today');
    await tester.pumpAndSettle();
    final button = tester.widget<EntryButton>(find.byType(EntryButton).first);
    expect(button.value?.isSuccess, isTrue);
  });

  testWidgets('Отмена выбора фото — ничего не сохраняется', (tester) async {
    await tester.pumpRouterApp(
      initialLocation: '/habit/gym/photos',
      habits: [habit],
      photoPicker: FakePhotoPicker()..bytes = null,
    );
    await tester.tap(find.byKey(const Key('addPhoto')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('photoFromGallery')));
    await tester.pumpAndSettle();
    expect(find.text('Фото пока нет'), findsOneWidget);
  });
}
