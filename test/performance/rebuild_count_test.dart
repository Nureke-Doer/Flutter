import 'package:flutter_test/flutter_test.dart';
import 'package:habit_study_tracker/domain/entities/habit.dart';
import 'package:habit_study_tracker/presentation/widgets/habit_tile.dart';

import '../helpers/pump_app.dart';

/// Неделя 10: сколько карточек перестраивается, когда пользователь
/// отмечает ОДНУ привычку из двадцати.
void main() {
  testWidgets('Отметка одной привычки перестраивает только её карточку', (
    tester,
  ) async {
    final created = DateTime.now().subtract(const Duration(days: 5));
    final habits = [
      for (var i = 0; i < 20; i++)
        Habit(
          id: 'h$i',
          title: 'Привычка $i',
          categoryId: 'cat_study',
          createdAt: created,
        ),
    ];
    await tester.pumpRouterApp(habits: habits, screen: TestScreens.tablet);

    HabitTile.debugBuildCount = 0;
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(HabitTile, 'Привычка 0'),
        matching: find.byType(EntryButton),
      ),
    );
    await tester.pumpAndSettle();
    final rebuilt = HabitTile.debugBuildCount;
    // ignore: avoid_print
    print('Перестроено карточек после одной отметки: $rebuilt');
    expect(rebuilt, lessThanOrEqualTo(2));
  });
}
