import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_study_tracker/core/utils/date_utils.dart';
import 'package:habit_study_tracker/data/repositories/in_memory_habit_repository.dart';
import 'package:habit_study_tracker/domain/entities/habit.dart';
import 'package:habit_study_tracker/domain/entities/habit_entry.dart';
import 'package:habit_study_tracker/presentation/blocs/history/history_cubit.dart';

import '../helpers/pump_app.dart';

void main() {
  final today = dateOnly(DateTime.now());
  final habit = Habit(
    id: 'h',
    title: 'Чтение',
    categoryId: 'cat_study',
    createdAt: addDays(today, -100),
  );
  // 45 отметок: сегодня, вчера, … 44 дня назад; у другой привычки — 5.
  final entries = [
    for (var i = 0; i < 45; i++)
      HabitEntry(
        habitId: 'h',
        date: addDays(today, -i),
        value: const EntryDone(),
      ),
    for (var i = 0; i < 5; i++)
      HabitEntry(
        habitId: 'x',
        date: addDays(today, -i),
        value: const EntryDone(),
      ),
  ];

  InMemoryHabitRepository repo() =>
      InMemoryHabitRepository(initial: [habit], entries: entries);

  group('HistoryCubit (пагинация по курсору)', () {
    blocTest<HistoryCubit, HistoryState>(
      'страницы по 20: 20 → 40 → 45, затем hasMore = false',
      build: () => HistoryCubit(repository: repo(), habitId: 'h'),
      act: (c) async {
        await c.loadMore();
        await c.loadMore();
        await c.loadMore();
        await c.loadMore(); // лишний вызов — ничего не делает
      },
      verify: (c) {
        expect(c.state.items, hasLength(45));
        expect(c.state.hasMore, isFalse);
        // От новых к старым, без повторов.
        expect(c.state.items.first.date, today);
        expect(c.state.items.map((e) => e.date).toSet(), hasLength(45));
        expect(c.state.items.every((e) => e.habitId == 'h'), isTrue);
      },
    );

    test('повторный вызов во время загрузки игнорируется', () async {
      final cubit = HistoryCubit(repository: repo(), habitId: 'h');
      await Future.wait([cubit.loadMore(), cubit.loadMore()]);
      expect(cubit.state.items, hasLength(20));
      await cubit.close();
    });

    test('reload сохраняет количество показанных записей', () async {
      final repository = repo();
      final cubit = HistoryCubit(repository: repository, habitId: 'h');
      await cubit.loadMore();
      await cubit.loadMore();
      await repository.setEntry('h', today, const EntryFailed());
      await cubit.reload();
      expect(cubit.state.items, hasLength(40));
      expect(cubit.state.items.first.value, const EntryFailed());
      await cubit.close();
    });
  });

  testWidgets('Экран истории: бесконечная прокрутка', (tester) async {
    await tester.pumpRouterApp(
      initialLocation: '/habit/h/history',
      habits: [habit],
      entries: entries,
    );
    expect(find.text('История: Чтение'), findsOneWidget);
    expect(find.byKey(const Key('historyItem_0')), findsOneWidget);

    // Листаем до конца — подгружаются следующие страницы.
    await tester.scrollUntilVisible(
      find.byKey(const Key('historyItem_44')),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('historyItem_44')), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
