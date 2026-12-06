import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/habit_entry.dart';
import '../../../domain/repositories/habit_repository.dart';

class HistoryState extends Equatable {
  const HistoryState({
    this.items = const [],
    this.loading = false,
    this.hasMore = true,
  });

  /// Загруженные отметки, от новых к старым.
  final List<HabitEntry> items;
  final bool loading;

  /// Есть ли ещё страницы.
  final bool hasMore;

  @override
  List<Object?> get props => [items, loading, hasMore];
}

/// История отметок привычки с пагинацией (бесконечная прокрутка).
///
/// Страница загружается из репозитория по курсору — дате последней
/// загруженной отметки, а не по номеру страницы: если в это время появится
/// новая отметка, записи не задвоятся и не пропадут.
class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit({
    required HabitRepository repository,
    required this.habitId,
    this.pageSize = 20,
  }) : _repository = repository,
       super(const HistoryState());

  final HabitRepository _repository;
  final String habitId;
  final int pageSize;

  /// Следующая страница. Повторный вызов во время загрузки игнорируется
  /// (защита от двойной подгрузки при быстрой прокрутке).
  Future<void> loadMore() async {
    if (state.loading || !state.hasMore) return;
    emit(HistoryState(items: state.items, loading: true));
    final page = await _repository.entriesPage(
      habitId,
      before: state.items.isEmpty ? null : state.items.last.date,
      limit: pageSize,
    );
    if (isClosed) return;
    emit(
      HistoryState(
        items: [...state.items, ...page],
        hasMore: page.length == pageSize,
      ),
    );
  }

  /// Перезагрузить уже показанные записи (после изменения отметки).
  Future<void> reload() async {
    final count = state.items.length < pageSize ? pageSize : state.items.length;
    final page = await _repository.entriesPage(habitId, limit: count);
    if (isClosed) return;
    emit(HistoryState(items: page, hasMore: page.length == count));
  }
}
