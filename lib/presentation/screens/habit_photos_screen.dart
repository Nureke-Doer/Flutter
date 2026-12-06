import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_entry.dart';
import '../../domain/entities/habit_photo.dart';
import '../../domain/repositories/photo_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../blocs/habits/habits_bloc.dart';
import '../widgets/empty_state.dart';

/// Сделать фото-подтверждение: камера или галерея → фото сохраняется
/// за сегодня, а привычка (не числовая) отмечается ✔.
///
/// Возвращает `true`, если фото добавлено.
Future<bool> addPhotoProof(BuildContext context, Habit habit) async {
  final l10n = AppLocalizations.of(context);
  final picker = context.read<PhotoPicker>();
  final photos = context.read<PhotoRepository>();
  final bloc = context.read<HabitsBloc>();
  final messenger = ScaffoldMessenger.of(context);

  // В браузере «камера» тоже открывает выбор файла, поэтому там сразу
  // галерея; на телефоне — выбор источника.
  final fromCamera = kIsWeb
      ? false
      : await showModalBottomSheet<bool>(
          context: context,
          showDragHandle: true,
          builder: (context) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  key: const Key('photoFromCamera'),
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: Text(l10n.photoCamera),
                  onTap: () => Navigator.pop(context, true),
                ),
                ListTile(
                  key: const Key('photoFromGallery'),
                  leading: const Icon(Icons.photo_library_outlined),
                  title: Text(l10n.photoGallery),
                  onTap: () => Navigator.pop(context, false),
                ),
              ],
            ),
          ),
        );
  if (fromCamera == null) return false;

  final bytes = await picker.pick(fromCamera: fromCamera);
  if (bytes == null) return false;
  final today = dateOnly(DateTime.now());
  await photos.addPhoto(habit.id, today, bytes);
  final done = bloc.state.historyOf(habit.id).isSuccessOn(today);
  if (!habit.isNumeric && !done) {
    bloc.add(HabitEntrySet(habit.id, today, const EntryDone()));
  }
  messenger.showSnackBar(SnackBar(content: Text(l10n.photoAdded)));
  return true;
}

/// Фотодневник привычки: сетка фото по дням.
class HabitPhotosScreen extends StatefulWidget {
  const HabitPhotosScreen({super.key, required this.habitId});

  final String habitId;

  @override
  State<HabitPhotosScreen> createState() => _HabitPhotosScreenState();
}

class _HabitPhotosScreenState extends State<HabitPhotosScreen> {
  // Поток создаётся один раз, а не при каждой перерисовке.
  late final Stream<List<HabitPhoto>> _photos = context
      .read<PhotoRepository>()
      .watchPhotos(widget.habitId);

  String get habitId => widget.habitId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final habit = context.select((HabitsBloc b) => b.state.byId(habitId));
    if (habit == null) return const Scaffold();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.photoDiaryTitle(habit.title))),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addPhoto'),
        heroTag: 'photosFab',
        onPressed: () => addPhotoProof(context, habit),
        icon: const Icon(Icons.add_a_photo_outlined),
        label: Text(l10n.photoAdd),
      ),
      body: StreamBuilder<List<HabitPhoto>>(
        stream: _photos,
        builder: (context, snapshot) {
          final photos = snapshot.data ?? const [];
          if (photos.isEmpty) {
            return EmptyState(
              icon: Icons.photo_library_outlined,
              title: l10n.photoEmpty,
              message: l10n.photoEmptyHint,
            );
          }
          // GridView.builder: строятся только видимые миниатюры.
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(Gaps.s, Gaps.s, Gaps.s, 96),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 160,
              mainAxisSpacing: Gaps.s,
              crossAxisSpacing: Gaps.s,
            ),
            itemCount: photos.length,
            itemBuilder: (context, i) => _Thumbnail(photo: photos[i]),
          );
        },
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.photo});

  final HabitPhoto photo;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return InkWell(
      key: Key('photo_${photo.id}'),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => _PhotoViewer(photo: photo)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.memory(
              photo.bytes,
              fit: BoxFit.cover,
              // Миниатюра декодируется в маленьком размере — экономия памяти.
              cacheWidth: (160 * dpr).round(),
              gaplessPlayback: true,
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Container(
                width: double.infinity,
                color: Colors.black45,
                padding: const EdgeInsets.all(Gaps.xs),
                child: Text(
                  DateFormat.MMMd(locale).format(photo.date),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Фото на весь экран с масштабированием жестами.
class _PhotoViewer extends StatelessWidget {
  const _PhotoViewer({required this.photo});

  final HabitPhoto photo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(DateFormat.yMMMMd(locale).format(photo.date)),
        actions: [
          IconButton(
            key: const Key('deletePhoto'),
            tooltip: l10n.delete,
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final navigator = Navigator.of(context);
              await context.read<PhotoRepository>().deletePhoto(photo.id);
              navigator.pop();
            },
          ),
        ],
      ),
      body: Center(
        child: InteractiveViewer(maxScale: 5, child: Image.memory(photo.bytes)),
      ),
    );
  }
}
