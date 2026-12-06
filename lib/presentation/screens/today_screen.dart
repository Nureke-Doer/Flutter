import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/layout/breakpoints.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/entities/habit.dart';
import '../../l10n/generated/app_localizations.dart';
import '../blocs/categories/categories_cubit.dart';
import '../blocs/habits/habits_bloc.dart';
import '../router/app_router.dart';
import '../widgets/category_grouping.dart';
import '../widgets/day_progress_header.dart';
import '../widgets/empty_state.dart';
import '../widgets/entry_actions.dart';
import '../widgets/habit_tile.dart';
import '../widgets/metrics_strip.dart';
import '../widgets/nearby_banner.dart';
import '../widgets/quote_card.dart';
import '../widgets/section_header.dart';

/// Экран «Сегодня»: привычки, запланированные на текущий день,
/// сгруппированные по категориям.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  /// Форма сама сохраняет привычку (см. `HabitEditScreen._save`).
  void _openEditor(BuildContext context) =>
      context.pushNamed(AppRoutes.habitNew);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final today = dateOnly(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.todayTitle),
            Text(
              DateFormat.MMMMEEEEd(locale).format(today),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'todayFab',
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.add),
        label: Text(l10n.addHabit),
      ),
      // Неделя 10: экран подписан только на статус загрузки, а не на всё
      // состояние — отметка привычки не перестраивает весь экран.
      body: BlocSelector<HabitsBloc, HabitsState, HabitsStatus>(
        selector: (state) => state.status,
        builder: (context, status) {
          switch (status) {
            case HabitsStatus.initial:
            case HabitsStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case HabitsStatus.failure:
              return EmptyState(
                icon: Icons.error_outline,
                title: l10n.errorLoading,
                action: FilledButton(
                  onPressed: () => context.read<HabitsBloc>().add(
                    const HabitsSubscriptionRequested(),
                  ),
                  child: Text(l10n.retry),
                ),
              );
            case HabitsStatus.success:
              return _TodayList(today: today);
          }
        },
      ),
    );
  }
}

/// Элемент списка «Сегодня»: заголовок категории или id привычки.
sealed class _Item {
  const _Item();
}

class _SectionItem extends _Item {
  const _SectionItem(this.title, this.color);

  final String title;
  final Color? color;
}

class _HabitItem extends _Item {
  const _HabitItem(this.habitId);

  final String habitId;
}

/// Список привычек на сегодня.
///
/// Неделя 10 (оптимизация):
/// - подписка через `context.select` только на список привычек: при
///   отметке он не меняется (тот же объект), поэтому список не
///   перестраивается — перестраивается одна карточка;
/// - `ListView.builder` строит только видимые элементы.
class _TodayList extends StatelessWidget {
  const _TodayList({required this.today});

  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = context.watch<CategoriesCubit>().state;
    final habits = context.select((HabitsBloc b) => b.state.habits);
    final planned = habits
        .where((h) => !h.archived && h.isScheduledOn(today))
        .toList();
    if (planned.isEmpty) {
      return EmptyState(
        icon: Icons.event_available_outlined,
        title: l10n.todayEmpty,
        message: l10n.todayEmptyHint,
      );
    }

    final header = [
      _DayProgress(planned: planned, today: today),
      const MetricsStrip(),
      const NearbyBanner(),
      const QuoteCard(),
    ];
    final items = <_Item>[
      for (final group in groupByCategory(planned, categories)) ...[
        _SectionItem(
          group.category?.name ?? l10n.noCategory,
          group.category == null ? null : Color(group.category!.colorValue),
        ),
        for (final h in group.habits) _HabitItem(h.id),
      ],
    ];

    Widget buildItem(BuildContext context, int i) => switch (items[i]) {
      _SectionItem(:final title, :final color) => SectionHeader(
        title,
        icon: Icons.label_outline,
        color: color,
      ),
      _HabitItem(:final habitId) => _TodayHabitTile(
        key: ValueKey(habitId),
        habitId: habitId,
        today: today,
      ),
    };

    // Телефон в портрете — одна колонка. Альбомная ориентация и планшет —
    // прогресс дня слева, список справа: так больше привычек на экране.
    if (context.windowSize == WindowSize.compact) {
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(Gaps.m, Gaps.s, Gaps.m, 96),
        itemCount: header.length + items.length,
        itemBuilder: (context, i) => i < header.length
            ? header[i]
            : buildItem(context, i - header.length),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 340,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Gaps.m, Gaps.s, 0, Gaps.m),
            children: header,
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(Gaps.m, 0, Gaps.m, 96),
            itemCount: items.length,
            itemBuilder: buildItem,
          ),
        ),
      ],
    );
  }
}

/// Прогресс дня — отдельный виджет: при отметке перестраивается только он
/// (и карточка привычки), а не весь список.
class _DayProgress extends StatelessWidget {
  const _DayProgress({required this.planned, required this.today});

  final List<Habit> planned;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final done = context.select(
      (HabitsBloc b) => planned
          .where((h) => b.state.historyOf(h.id).isSuccessOn(today))
          .length,
    );
    return DayProgressHeader(done: done, total: planned.length);
  }
}

/// Карточка подписана только на свою привычку и её историю: `context.select`
/// перестраивает виджет, лишь когда изменилось выбранное значение
/// (сравнение через `==`, у `HabitHistory` — по значению, Equatable).
class _TodayHabitTile extends StatelessWidget {
  const _TodayHabitTile({
    super.key,
    required this.habitId,
    required this.today,
  });

  final String habitId;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final habit = context.select((HabitsBloc b) => b.state.byId(habitId));
    final history = context.select(
      (HabitsBloc b) => b.state.historyOf(habitId),
    );
    if (habit == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: Gaps.s),
      child: HabitTile(
        habit: habit,
        history: history,
        today: today,
        onToggle: () => quickMark(context, habit, today),
        onLongPress: () => editEntry(context, habit, today),
        onTap: () => context.pushNamed(
          AppRoutes.habit,
          pathParameters: {'id': habit.id},
        ),
      ),
    );
  }
}
