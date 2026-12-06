import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/layout/breakpoints.dart';
import '../../core/maps/maps_config.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/geo_point.dart';
import '../../domain/entities/habit.dart';
import '../../domain/entities/place.dart';
import '../../l10n/generated/app_localizations.dart';
import '../blocs/habits/habits_bloc.dart';
import '../blocs/location/location_cubit.dart';
import '../blocs/places/places_cubit.dart';
import '../router/app_router.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_visuals.dart';
import '../widgets/location_banner.dart';
import '../widgets/map/habit_map.dart';
import '../widgets/place_visuals.dart';

/// Карта мест (неделя 9): спортзал, библиотека, место для учёбы.
///
/// - маркеры мест с информационными окнами и кругом радиуса;
/// - долгое нажатие на карту — новое место;
/// - кнопка «Моё местоположение» (geolocator) с обработкой отказа;
/// - в режиме выбора ([pickMode]) нажатие на место возвращает его id
///   на экран привычки.
class PlacesMapScreen extends StatefulWidget {
  const PlacesMapScreen({super.key, this.pickMode = false, this.focusPlaceId});

  final bool pickMode;

  /// Место, на котором открыть карту.
  final String? focusPlaceId;

  @override
  State<PlacesMapScreen> createState() => _PlacesMapScreenState();
}

class _PlacesMapScreenState extends State<PlacesMapScreen> {
  GeoPoint? _center;

  /// Камера следует за пользователем только после нажатия на кнопку.
  bool _followMe = false;

  GeoPoint _initialCenter(List<Place> places, GeoPoint? me) {
    Place? focus;
    for (final p in places) {
      if (p.id == widget.focusPlaceId) focus = p;
    }
    final target = focus ?? (places.isEmpty ? null : places.first);
    if (target != null) return GeoPoint(target.latitude, target.longitude);
    return me ??
        const GeoPoint(MapsConfig.defaultLatitude, MapsConfig.defaultLongitude);
  }

  Future<void> _locateMe() async {
    _followMe = true;
    await context.read<LocationCubit>().locate();
  }

  Future<void> _addAt(GeoPoint point) async {
    final cubit = context.read<PlacesCubit>();
    final router = GoRouter.of(context);
    final place = await showDialog<Place>(
      context: context,
      builder: (_) => PlaceDialog(
        initial: Place(
          id: '',
          name: '',
          latitude: point.latitude,
          longitude: point.longitude,
        ),
      ),
    );
    if (place == null) return;
    final saved = await cubit.save(place);
    if (widget.pickMode) {
      router.pop(saved.id);
    } else if (mounted) {
      setState(() => _center = point);
    }
  }

  void _open(Place place) {
    if (widget.pickMode) {
      context.pop(place.id);
      return;
    }
    setState(() => _center = GeoPoint(place.latitude, place.longitude));
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => PlaceSheet(place: place),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final places = context.watch<PlacesCubit>().state;
    final location = context.watch<LocationCubit>().state;
    final habits = context.select((HabitsBloc b) => b.state.habits);
    final me = location.status == LocationStatus.found
        ? location.position
        : null;
    final center = _center ?? _initialCenter(places, me);

    List<Habit> habitsAt(Place p) =>
        habits.where((h) => h.placeId == p.id && !h.archived).toList();

    final map = Stack(
      children: [
        HabitMap(
          center: center,
          zoom: 14,
          myLocation: me,
          markers: [
            for (final p in places)
              MapMarkerData(
                id: p.id,
                point: GeoPoint(p.latitude, p.longitude),
                title: p.name,
                snippet: habitsAt(p).map((h) => h.title).join(', '),
                radiusMeters: p.radiusMeters,
              ),
          ],
          onLongPress: _addAt,
          onInfoTap: (id) {
            for (final p in places) {
              if (p.id == id) _open(p);
            }
          },
        ),
        const Positioned(left: 0, right: 0, top: 0, child: LocationBanner()),
      ],
    );

    final list = _PlacesList(
      places: places,
      me: me,
      habitsAt: habitsAt,
      onTap: _open,
      pickMode: widget.pickMode,
    );

    return BlocListener<LocationCubit, LocationState>(
      // Нашли позицию после нажатия на кнопку — переводим камеру.
      listenWhen: (a, b) => b.status == LocationStatus.found && a != b,
      listener: (context, state) {
        if (_followMe) setState(() => _center = state.position);
        _followMe = false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.pickMode ? l10n.placePickTitle : l10n.placesTitle),
          actions: [
            if (widget.pickMode)
              TextButton(
                key: const Key('noPlace'),
                onPressed: () => context.pop(''),
                child: Text(l10n.placeNone),
              ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          key: const Key('myLocation'),
          heroTag: 'placesFab',
          tooltip: l10n.myLocation,
          onPressed: _locateMe,
          child: location.status == LocationStatus.loading
              ? const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.my_location),
        ),
        body: context.windowSize == WindowSize.compact
            ? Column(
                children: [
                  Expanded(child: map),
                  SizedBox(height: 230, child: list),
                ],
              )
            : Row(
                children: [
                  Expanded(child: map),
                  SizedBox(width: 360, child: list),
                ],
              ),
      ),
    );
  }
}

class _PlacesList extends StatelessWidget {
  const _PlacesList({
    required this.places,
    required this.me,
    required this.habitsAt,
    required this.onTap,
    required this.pickMode,
  });

  final List<Place> places;
  final GeoPoint? me;
  final List<Habit> Function(Place) habitsAt;
  final ValueChanged<Place> onTap;
  final bool pickMode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Gaps.m, Gaps.s, Gaps.m, 0),
            child: Text(
              l10n.placesHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: places.isEmpty
                ? EmptyState(
                    icon: Icons.place_outlined,
                    title: l10n.placesEmpty,
                  )
                : ListView.builder(
                    itemCount: places.length,
                    itemBuilder: (context, i) {
                      final p = places[i];
                      final linked = habitsAt(p);
                      final distance = me?.distanceTo(
                        GeoPoint(p.latitude, p.longitude),
                      );
                      return ListTile(
                        key: Key('placeTile_${p.id}'),
                        leading: CircleAvatar(child: Icon(p.kind.iconData)),
                        title: Text(p.name),
                        subtitle: Text(
                          [
                            if (distance != null)
                              formatDistance(distance, l10n),
                            linked.isEmpty
                                ? p.kind.label(l10n)
                                : linked.map((h) => h.title).join(', '),
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Icon(
                          pickMode
                              ? Icons.check_circle_outline
                              : Icons.chevron_right,
                        ),
                        onTap: () => onTap(p),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Нижний лист с информацией о месте и привязанными привычками.
class PlaceSheet extends StatelessWidget {
  const PlaceSheet({super.key, required this.place});

  final Place place;

  Future<void> _edit(BuildContext context) async {
    final cubit = context.read<PlacesCubit>();
    final navigator = Navigator.of(context);
    final updated = await showDialog<Place>(
      context: context,
      builder: (_) => PlaceDialog(initial: place),
    );
    if (updated == null) return;
    await cubit.save(updated);
    navigator.pop();
  }

  Future<void> _delete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<PlacesCubit>();
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteConfirmTitle(place.name)),
        content: Text(l10n.placeDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('confirmDeletePlace'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await cubit.delete(place.id);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final me = context.select((LocationCubit c) => c.state.position);
    final habits = context
        .select((HabitsBloc b) => b.state.habits)
        .where((h) => h.placeId == place.id)
        .toList();
    final distance = me?.distanceTo(GeoPoint(place.latitude, place.longitude));

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Gaps.m, 0, Gaps.m, Gaps.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(place.kind.iconData, color: theme.colorScheme.primary),
                const SizedBox(width: Gaps.s),
                Expanded(
                  child: Text(place.name, style: theme.textTheme.titleLarge),
                ),
                IconButton(
                  tooltip: l10n.edit,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _edit(context),
                ),
                IconButton(
                  key: const Key('deletePlace'),
                  tooltip: l10n.delete,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(context),
                ),
              ],
            ),
            Text(
              [
                place.kind.label(l10n),
                l10n.placeRadius(place.radiusMeters.round()),
                if (distance != null)
                  l10n.placeDistanceFromYou(formatDistance(distance, l10n)),
              ].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
            if (place.note.isNotEmpty) ...[
              const SizedBox(height: Gaps.s),
              Text(place.note),
            ],
            const SizedBox(height: Gaps.m),
            Text(l10n.placeHabits, style: theme.textTheme.titleSmall),
            if (habits.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Gaps.s),
                child: Text(
                  l10n.placeNoHabits,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            for (final h in habits)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(h.icon.iconData, color: h.color),
                title: Text(h.title),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).pop();
                  context.pushNamed(
                    AppRoutes.habit,
                    pathParameters: {'id': h.id},
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// Диалог создания / редактирования места.
class PlaceDialog extends StatefulWidget {
  const PlaceDialog({super.key, required this.initial});

  final Place initial;

  @override
  State<PlaceDialog> createState() => _PlaceDialogState();
}

class _PlaceDialogState extends State<PlaceDialog> {
  late final _name = TextEditingController(text: widget.initial.name);
  late final _note = TextEditingController(text: widget.initial.note);
  late PlaceKind _kind = widget.initial.kind;
  late double _radius = widget.initial.radiusMeters;

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    Navigator.pop(
      context,
      widget.initial.copyWith(
        name: name,
        note: _note.text.trim(),
        kind: _kind,
        radiusMeters: _radius,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.initial.id.isEmpty ? l10n.placeNew : l10n.placeEdit),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('placeName'),
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.editFieldTitle,
                hintText: l10n.placeNameHint,
              ),
            ),
            const SizedBox(height: Gaps.m),
            Wrap(
              spacing: Gaps.s,
              runSpacing: Gaps.s,
              children: [
                for (final kind in PlaceKind.values)
                  ChoiceChip(
                    avatar: Icon(kind.iconData, size: 18),
                    label: Text(kind.label(l10n)),
                    showCheckmark: false,
                    selected: kind == _kind,
                    onSelected: (_) => setState(() => _kind = kind),
                  ),
              ],
            ),
            const SizedBox(height: Gaps.m),
            Text(l10n.placeRadius(_radius.round())),
            Slider(
              value: _radius,
              min: 50,
              max: 1000,
              divisions: 19,
              label: formatDistance(_radius, l10n),
              onChanged: (v) => setState(() => _radius = v),
            ),
            TextField(
              controller: _note,
              decoration: InputDecoration(labelText: l10n.editFieldDescription),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('placeSave'),
          onPressed: _submit,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
