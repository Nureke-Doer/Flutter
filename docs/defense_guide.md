# Шпаргалка к защите (недели 1–16)

Документ помогает разобраться в коде и ответить на вопросы преподавателя.
Читайте вместе с кодом: у каждого файла в `lib/` есть комментарии на русском.
План демонстрации — в [`presentation_plan.md`](presentation_plan.md).

## Как устроено приложение за 2 минуты

1. **`main.dart`** — `Hive.initFlutter()` → `initFirebase()` (если проект
   Firebase не настроен — работаем офлайн) → `configureDependencies()`
   (get_it) → `runApp` → фоновые сервисы (`startAppServices`: напоминания,
   синхронизация, push, датчики).
2. **`app.dart`** — раздаёт дереву репозитории (`RepositoryProvider`),
   BLoC-и и Cubit-ы (`BlocProvider`) и настройки (`ChangeNotifierProvider`),
   строит `MaterialApp.router` с темами и локализацией.
3. **`presentation/router/app_router.dart`** — GoRouter: 5 вкладок
   (`StatefulShellRoute`), экраны по адресам, `redirect` на вход.
4. Экраны **не знают**, где данные. Они отправляют события в BLoC, BLoC
   обращается к **интерфейсу** репозитория (domain), а реализацию (Hive,
   Firestore, dio) подставляет get_it.

```
lib/
├── domain/        чистый Dart: сущности, правила (серии, метрики), интерфейсы репозиториев
├── data/          реализации: Hive (LocalCollection), Firestore, dio, geolocator, Platform Channel
├── presentation/  экраны, виджеты, BLoC/Cubit, Provider (настройки), роутер
└── core/          DI, тема, адаптивность, утилиты, Firebase, карты
```

## Маршрут одного нажатия (выучите наизусть)

«Пользователь отметил привычку ✔ на экране „Сегодня“»:

```
EntryButton (кружок) → quickMark()                                  // presentation/widgets
  → context.read<HabitsBloc>().add(HabitQuickToggled(id, today))     // событие
  → HabitsBloc._onQuickToggled: следующее значение (пусто → ✔)       // presentation/blocs
  → repository.setEntry(id, today, EntryDone())                      // интерфейс domain
  → HiveHabitRepository → LocalCollection.put('id|2026-12-06', json)  // data (Hive)
  → box.watch() → watchEntries() выдаёт новый список отметок
  → emit.forEach → новое HabitsState (histories)
  → context.select в _TodayHabitTile: изменилась история ТОЛЬКО этой привычки
  → перестраивается одна карточка и шапка прогресса (неделя 10)
  → параллельно: SyncService отправляет запись в Firestore (если вошли),
    MetricsCubit пересчитывает метрики (если включена геймификация)
```

## Вопросы по неделям

### Недели 1–3: Dart, виджеты, состояние

**Null safety?** Тип без `?` не может быть `null`. `?.`, `??`, `!`, `late`.
Пример — `dart_tasks/task1_null_safety.dart`.

**Stateless vs Stateful?** Stateless только рисует переданные данные.
Stateful хранит изменяемое состояние в `State` и перерисовывается через
`setState`. У нас Stateful: формы (`HabitEditScreen`), карта
(`PlacesMapScreen` — центр камеры), история.

**setState / InheritedWidget / Provider?** Сравнение и код каждого шага —
`docs/week3_state_management.md`. Provider оставлен для настроек
(`SettingsNotifier`).

### Неделя 4: BLoC, слои, Repository, DI

**Почему BLoC?** Явные события и состояния, `emit.forEach` для потоков,
трансформеры (debounce, droppable), тесты `bloc_test`. Для простых вещей —
Cubit (без событий): `CategoriesCubit`, `GoalsCubit`, `PlacesCubit`.

**Что такое Repository?** Интерфейс в domain (`HabitRepository`). Реализации:
в памяти (тесты), Hive (приложение). BLoC при замене не меняется.

**Что такое DI / get_it?** Объект получает зависимости через конструктор.
get_it — реестр «как создать объект» (`core/di/injection.dart`):
`registerSingleton` (готовый), `registerLazySingleton` (при первом
обращении), `registerFactory` (каждый раз новый — BLoC).

**Зачем Equatable?** Сравнение по значению: BLoC не выдаёт состояние,
равное предыдущему, а `context.select` не перестраивает виджет.

### Доменная модель

**Как считается серия?** `HabitHistory.currentStreak`: идём от последней
отметки назад, считаем ✔ (и число > 0), останавливаемся на первом ✘.
Пропуск (0) и пустые дни пропускаем — они не обрывают и не увеличивают.

**Почему `EntryValue` — sealed class?** Фиксированный набор вариантов
(✔, ✘, 0, число). `switch` обязан разобрать все — компилятор проверит.

**Почему отметки хранятся отдельно от привычки?** Нажатие ✔ записывает
маленький документ `habitId|дата`, а не всю привычку. Это быстрее и
удобнее для синхронизации.

**Как считается прогресс цели?** `GoalProgress`: ручная поправка + сумма
значений привязанных числовых привычек (или число ✔) с даты создания цели.

### Геймификация

**Как считаются метрики?** `MetricCalculator` (чистая функция). Для каждого
дня с отметками:
- пропорциональный режим: прирост = лимит × очки / максимум;
- абсолютный режим: прирост = MIN(лимит, сумма наград);
- в обоих режимах потеря = MIN(лимит потери, штрафы за ✘).

Значение = старт + Σ(прирост − потеря).

**Почему история пересчитывается при смене весов?** Значения нигде не
хранятся — каждый раз считаются из отметок и текущих правил.

### Неделя 5: REST API

**Как обрабатываются ошибки сети?** `DioException` → `NetworkFailure` /
`TimeoutFailure` / `ServerFailure` / `ParsingFailure` → текст на экране.

**Debounce?** `MaterialsBloc`: запрос уходит через 400 мс после последнего
ввода, устаревший отменяется (`restartable`).

### Неделя 6: хранение, offline-first

**SharedPreferences vs Hive?** SharedPreferences — пара простых значений
(тема, язык, флаги). Hive — коллекции документов.

**Offline-first?** Источник правды — Hive. Сеть только обновляет (поиск
книг кэшируется), Firestore синхронизирует в фоне.

### Неделя 7: GoRouter, адаптивность

**Как работает защита маршрутов?** `redirect` вызывает `authRedirect`: не
вошёл → `/login?from=…`, вошёл → обратно. `refreshListenable` слушает поток
авторизации — redirect срабатывает сразу при входе и выходе.

**Вложенная навигация?** `StatefulShellRoute.indexedStack`: у каждой
вкладки свой `Navigator`, стек сохраняется. Маршруты с
`parentNavigatorKey: rootKey` открываются поверх нижней панели.

**Параметры?** Path (`/habit/:id`), query (`?q=`, `?focus=`), объект
(`extra: book`). Переходы по имени: `pushNamed(AppRoutes.habit, …)`.

**Адаптивность?** Классы ширины Material 3 (`core/layout/breakpoints.dart`):
< 600 — `NavigationBar`; ≥ 600 — `NavigationRail`, две колонки; ≥ 840 —
список и детали рядом.

### Неделя 8: Firebase

**Как устроена синхронизация?** `SyncService`. При входе: скачать с
сервера → применить более новые записи → выгрузить локальные → слушать
изменения в обе стороны. Конфликт: побеждает более новый `updatedAt`.
Удаление передаётся «надгробием» (`deleted: true`).

**Security Rules?** `firestore.rules`: `request.auth.uid == uid` для
`users/{uid}/…`, проверка формата документа, всё остальное запрещено.

**FCM vs локальные уведомления?** Локальные (`flutter_local_notifications`)
планирует сам телефон, без интернета: напоминания и сводка. FCM — push с
сервера или из консоли Firebase.

**Без Firebase?** `firebase_options.dart` — шаблон, `initFirebase()`
возвращает `false` → регистрируется `LocalAuthRepository` (гость).

### Неделя 9: карты

**Как сделана карта без ключа?** `HabitMap` — один виджет, внутри Google
Maps (если передан `MAPS_API_KEY`) или OpenStreetMap. Экраны не знают
разницы — тот же приём, что Repository.

**Отказ в разрешении?** `LocationResult` (sealed): найдено / отказ / отказ
навсегда / геолокация выключена / ошибка. Для каждого варианта своя
плашка и кнопка (`LocationBanner`).

### Неделя 10: производительность

**Что оптимизировали и как измеряли?** `docs/week10_performance.md`:
кэш разобранного JSON (12 → 2 мс на 5000 записей), точечные подписки
`context.select` (13 → 1 перестроенная карточка), `ListView.builder`,
пагинация истории по курсору, `cached_network_image`, `RepaintBoundary`.

**`context.select` vs `context.watch`?** `watch` перестраивает виджет при
любом изменении состояния, `select` — только когда изменилось выбранное
значение.

### Неделя 11: нативные функции

**Как работает Platform Channel?** Dart: `MethodChannel('…/device')
.invokeMethod('getBatteryLevel')` → Kotlin (`MainActivity.kt`):
`setMethodCallHandler` → `BatteryManager` → `result.success(76)` → обратно
в Dart. `EventChannel` — поток: шагомер шлёт каждое показание датчика.

**Почему разрешение шагомера запрашивает Kotlin, а не пакет?**
`permission_handler` требовал compileSdk 37, которого нет в текущем
Android Gradle Plugin. Свой метод `requestActivityPermission` возвращает
ответ после выбора пользователя (`onRequestPermissionsResult`).

**Как тестировать канал без телефона?** `setMockMethodCallHandler` /
`setMockStreamHandler` подменяют нативную сторону.

### Недели 12–13: CI/CD и тесты

**Что делает CI?** `.github/workflows/build.yml`: format → analyze → тесты с
покрытием (порог 40%) → integration-тест на Linux (xvfb) → APK и AAB → web.
На основной ветке — Releases и GitHub Pages.

**Виды тестов?** Unit (domain: серии, метрики, цели), репозитории (Hive во
временной папке, mocktail), BLoC (`bloc_test`), widget (экраны, навигация,
три размера экрана), integration (регистрация → привычка → ✔ → серия).
Покрытие ≈ 83%.

### Неделя 14: публикация

**Подпись?** `key.properties` + keystore (не в git); `build.gradle.kts`
выбирает ключ. **Обфускация?** `--obfuscate --split-debug-info` — символы
нужны, чтобы прочитать стек ошибки. **Crashlytics?** `FlutterError.onError`
и `PlatformDispatcher.onError` → отчёт в Firebase.

## Что нужно сделать самому

- [ ] Снять видео по [`presentation_plan.md`](presentation_plan.md).
- [ ] На телефоне: проверить камеру, шагомер, уведомления, Platform Channel.
- [ ] Скриншоты DevTools «до/после» — `docs/week10_performance.md`.
- [ ] Подключить Firebase (`flutterfire configure`) → вход по email/Google,
      тестовый сбой Crashlytics, тестовый push.
- [ ] Ключ Google Maps (по желанию) — README → неделя 9.
- [ ] Keystore и AAB → Play Console или App Distribution
      (`docs/release_guide.md`).
