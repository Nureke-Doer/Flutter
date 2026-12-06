import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/services/nearby_places.dart';
import '../../l10n/generated/app_localizations.dart';
import '../blocs/habits/habits_bloc.dart';
import '../blocs/location/location_cubit.dart';
import '../blocs/places/places_cubit.dart';
import '../router/app_router.dart';

/// Подсказка на «Сегодня»: «Вы рядом со Спортзалом — не забудьте
/// Утреннюю зарядку». Показывается, только если позиция известна,
/// пользователь в радиусе места, а привязанная привычка ещё не выполнена.
class NearbyBanner extends StatelessWidget {
  const NearbyBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final position = context.select(
      (LocationCubit c) =>
          c.state.status == LocationStatus.found ? c.state.position : null,
    );
    if (position == null) return const SizedBox.shrink();
    final places = context.watch<PlacesCubit>().state;
    final habitsState = context.watch<HabitsBloc>().state;
    final today = dateOnly(DateTime.now());
    final nearby = findNearbyPlaces(
      position: position,
      places: places,
      habits: habitsState.habits,
      isDoneToday: (h) => habitsState.historyOf(h.id).isSuccessOn(today),
    );
    if (nearby.isEmpty) return const SizedBox.shrink();
    final first = nearby.first;
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: Gaps.s),
      child: Card(
        key: const Key('nearbyBanner'),
        color: scheme.secondaryContainer,
        child: ListTile(
          leading: Icon(Icons.near_me, color: scheme.onSecondaryContainer),
          title: Text(l10n.nearbyTitle(first.place.name)),
          subtitle: Text(
            l10n.nearbyHabits(first.habits.map((h) => h.title).join(', ')),
          ),
          onTap: () => context.pushNamed(
            AppRoutes.habit,
            pathParameters: {'id': first.habits.first.id},
          ),
        ),
      ),
    );
  }
}
