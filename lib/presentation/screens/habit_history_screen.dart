import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/repositories/habit_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../blocs/habits/habits_bloc.dart';
import '../blocs/history/history_cubit.dart';
import '../widgets/empty_state.dart';
import '../widgets/entry_actions.dart';
import '../widgets/habit_tile.dart';
import '../widgets/habit_visuals.dart';

/// Вся история отметок привычки (неделя 10): `ListView.builder`
/// + бесконечная прокрутка.
///
/// Последний элемент списка — индикатор загрузки. `ListView.builder` строит
/// элементы, только когда они подходят к экрану, поэтому построение
/// индикатора и есть сигнал «долистали до конца — грузим следующую
/// страницу». Это работает и на большом экране, где прокрутки нет вовсе.
class HabitHistoryScreen extends StatelessWidget {
  const HabitHistoryScreen({super.key, required this.habitId});

  final String habitId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HistoryCubit(
        // Репозиторий раздаётся дереву через RepositoryProvider (app.dart),
        // поэтому в тестах его легко заменить реализацией в памяти.
        repository: context.read<HabitRepository>(),
        habitId: habitId,
      )..loadMore(),
      child: _HistoryView(habitId: habitId),
    );
  }
}

class _HistoryView extends StatelessWidget {
  const _HistoryView({required this.habitId});

  final String habitId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final habit = context.select((HabitsBloc b) => b.state.byId(habitId));
    final state = context.watch<HistoryCubit>().state;
    if (habit == null) return const Scaffold();

    return BlocListener<HabitsBloc, HabitsState>(
      // Отметку изменили (здесь или на другом экране) — обновляем список.
      listenWhen: (a, b) => a.historyOf(habitId) != b.historyOf(habitId),
      listener: (context, _) => context.read<HistoryCubit>().reload(),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.historyTitle(habit.title))),
        body: state.items.isEmpty && !state.loading
            ? EmptyState(icon: Icons.history, title: l10n.historyEmpty)
            : ListView.builder(
                key: const Key('historyList'),
                padding: const EdgeInsets.symmetric(vertical: Gaps.s),
                itemCount: state.items.length + (state.hasMore ? 1 : 0),
                itemBuilder: (context, i) {
                  if (i == state.items.length) {
                    final cubit = context.read<HistoryCubit>();
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => cubit.loadMore(),
                    );
                    return const Padding(
                      padding: EdgeInsets.all(Gaps.m),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final entry = state.items[i];
                  final title = DateFormat.yMMMMEEEEd(
                    locale,
                  ).format(entry.date);
                  return ListTile(
                    key: Key('historyItem_$i'),
                    leading: EntryButton(
                      value: entry.value,
                      color: habit.color,
                      size: 32,
                    ),
                    title: Text(title[0].toUpperCase() + title.substring(1)),
                    subtitle: Text(habit.valueLabel(entry.value, l10n)),
                    trailing: const Icon(Icons.edit_outlined, size: 20),
                    onTap: () => editEntry(context, habit, entry.date),
                  );
                },
              ),
      ),
    );
  }
}
