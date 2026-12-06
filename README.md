# Habit & Study Tracker

Кроссплатформенное мобильное приложение на **Flutter/Dart** для отслеживания
привычек и учебных целей: серии (streaks), статистика, напоминания.

> Тема №3 курса «Разработка мобильных приложений на Flutter».
> Выполнены все недели плана (1–16) — таблица в конце README.

**Для защиты:** [шпаргалка по коду и архитектуре](docs/defense_guide.md) ·
[план демонстрации / видео](docs/presentation_plan.md) ·
[публикация](docs/release_guide.md) · [оптимизация](docs/week10_performance.md)

## Как посмотреть приложение

- **Android:** скачать `habit-study-tracker.apk` со страницы
  [Releases → последняя сборка](https://github.com/Nureke-Doer/Flutter/releases/latest)
  и установить на телефон.
- **В браузере:** https://nureke-doer.github.io/Flutter/
- Каждый пуш собирается автоматически: [GitHub Actions](https://github.com/Nureke-Doer/Flutter/actions)
  (анализ, тесты, APK, web).

## 1. Постановка задачи

### Цель

Помочь студентам и всем, кто учится самостоятельно, выработать полезные
привычки и регулярно заниматься учёбой. Приложение позволяет:

- создавать **привычки** («пить воду», «зарядка») и **учебные цели**
  («30 минут английского», «решить 5 задач по алгоритмам»);
- ежедневно отмечать выполнение одним нажатием;
- видеть **серию** — сколько дней подряд цель выполняется, и лучшую серию;
- смотреть **статистику** за неделю / месяц;
- получать **напоминания** в выбранное время;
- находить **учебные материалы** (книги) через открытый API и сохранять их.

### Целевая аудитория

- Студенты колледжей и вузов (17–25 лет), которым нужно систематически
  готовиться к занятиям и экзаменам.
- Школьники старших классов, готовящиеся к ЕНТ/IELTS.
- Люди, изучающие что-то самостоятельно (языки, программирование).

### Аналоги

| Приложение | Что нравится | Чего не хватает |
|---|---|---|
| **Loop Habit Tracker** | Простой, бесплатный, хорошая статистика | Нет учебных целей и материалов, устаревший дизайн |
| **Habitica** | Геймификация, сообщество | Перегружен интерфейс, сложен для новичка |
| **Forest** | Фокус на учёбе (таймер) | Нет привычек и серий по дням, платный |

**Отличие нашего приложения:** гибкие **пользовательские метрики**
(геймификация по желанию: свои метрики с наградами и штрафами вместо
фиксированных очков Habitica), **учебные цели с автоматическим прогрессом**
по привычкам и учебные материалы по теме цели — всё в одном месте.

### Список экранов

| № | Экран | Что на нём |
|---|---|---|
| 1 | **Вход / регистрация** | email + пароль, Google, гостевой режим |
| 2 | **Сегодня** | привычки по категориям, отметка ✔ / ✘ / 0 / число, прогресс дня, цитата, метрики, «вы рядом» |
| 3 | **Привычки** | все привычки по категориям, архив; на планшете — список + детали |
| 4 | **Категории** | создать, переименовать, перетащить, удалить |
| 5 | **Детали привычки** | серии, статистика, календарь, тепловая карта, по месяцам, место, фото |
| 6 | **Создание / редактирование привычки** | тип, единица и цель, расписание, категория, место, напоминание, датчики, влияние на метрики |
| 7 | **История отметок** | бесконечная прокрутка (пагинация) |
| 8 | **Фотодневник** | фото-подтверждения, просмотр с масштабированием |
| 9 | **Статистика** | процент за неделю, график по дням, лидеры по сериям |
| 10 | **Учебные цели**, детали, создание | дедлайн, прогресс, привязанные привычки, книга |
| 11 | **Учебные материалы**, карточка книги | поиск Open Library, сохранённые |
| 12 | **Места на карте** | Google Maps / OpenStreetMap, геопозиция, выбор места |
| 13 | **Метрики**, метрика, создание | геймификация: график, история по дням |
| 14 | **Профиль**, **Настройки** | аккаунт, синхронизация, тема, язык, уведомления, геймификация, Crashlytics |
| 15 | **Устройство и датчики** | заряд, модель, время экрана, шагомер (свой Platform Channel) |

### MVP (минимально жизнеспособный продукт)

- [x] Привычки трёх типов, категории, расписание, архив
- [x] Отметка дня ✔ / ✘ / 0 / число; текущая и лучшая серия
- [x] Статистика, тепловая карта, итоги по месяцам, история
- [x] Учебные цели с дедлайном и автоматическим прогрессом
- [x] Поиск учебных материалов через REST API
- [x] Светлая / тёмная тема, ru / en, хранение настроек
- [x] Офлайн-работа (Hive) и синхронизация (Firestore)
- [x] Напоминания (локальные) и push (FCM)
- [x] Места на карте, камера, шагомер, время экрана
- [x] Геймификация (скрыта по умолчанию)

## 2. Как запустить

**Требования:** Flutter 3.44+ (в CI — 3.47.7), Android Studio или VS Code,
Chrome, эмулятор Android или телефон.

```bash
git clone https://github.com/Nureke-Doer/Flutter.git
cd Flutter
flutter doctor        # проверка окружения — не должно быть ошибок
flutter pub get       # установка зависимостей
flutter run           # запуск на эмуляторе / устройстве
flutter run -d chrome # или в браузере
```

Без настройки работает всё, кроме входа по email/Google, push и Crashlytics
(нужен свой проект Firebase — неделя 8) и Google Maps (без ключа показывается
OpenStreetMap — неделя 9).

Проверки качества:

```bash
flutter analyze                 # статический анализ — No issues found
flutter test                    # unit- и widget-тесты (240+)
flutter test --coverage && dart run tool/coverage.dart   # покрытие по слоям (~83%)
flutter test integration_test/app_flow_test.dart         # integration (на устройстве)
dart format lib test            # форматирование кода
```

Кодогенерация (нужна только при изменении моделей или текстов):

```bash
dart run build_runner build --delete-conflicting-outputs   # *.g.dart для JSON-моделей
flutter gen-l10n                                           # тексты из lib/l10n/*.arb
```

### Технологии

| Задача | Пакет |
|---|---|
| Состояние: основная логика | `flutter_bloc`, `bloc_concurrency`, `stream_transform` |
| Состояние: настройки | `provider` |
| DI | `get_it` |
| Сеть | `dio` |
| JSON | `json_annotation` + `json_serializable`, `build_runner` |
| Локальное хранение | `shared_preferences`, `hive_ce` |
| Сравнение объектов | `equatable` |
| Локализация | `flutter_localizations`, `intl` (ru / en) |
| Навигация | `go_router` |
| Firebase | `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_messaging`, `firebase_crashlytics` |
| Уведомления | `flutter_local_notifications`, `timezone`, `flutter_timezone` |
| Карты, геопозиция | `google_maps_flutter`, `flutter_map` + `latlong2` (OpenStreetMap), `geolocator` |
| Картинки | `cached_network_image`, `image_picker` |
| Нативное | собственный `MethodChannel` / `EventChannel` на Kotlin |
| Иконка, заставка | `flutter_launcher_icons`, `flutter_native_splash` |
| Тесты | `flutter_test`, `bloc_test`, `mocktail`, `integration_test`, `flutter_driver` |

## 3. Задачи на Dart (неделя 1)

Папка [`dart_tasks/`](dart_tasks) — небольшие задачи по основам Dart:

| Файл | Тема |
|---|---|
| `task1_null_safety.dart` | null safety: `?`, `??`, `?.`, `!`, `late` |
| `task2_classes.dart` | классы, абстрактные классы, наследование, enum, mixin |
| `task3_collections.dart` | List, Set, Map, records, `map/where/fold`, подсчёт серии |
| `task4_async.dart` | `Future`, `async/await`, `Stream`, `Future.wait`, таймаут, ошибки |

Запуск: `dart run dart_tasks/task3_collections.dart`.
Тесты к задачам: `flutter test test/dart_tasks_test.dart`.

## 4. Неделя 2 — виджеты и UI

### Эскизы экранов

![Эскизы](docs/sketches/wireframes.png)

Исходник эскизов — [`docs/sketches/wireframes.svg`](docs/sketches/wireframes.svg).

### Скриншоты (статические данные)

| Сегодня | Детали | Статистика | Тёмная тема |
|---|---|---|---|
| ![](docs/screenshots/week2/today.png) | ![](docs/screenshots/week2/detail.png) | ![](docs/screenshots/week2/stats.png) | ![](docs/screenshots/week2/today_dark.png) |

### Что сделано

- 5 экранов: **Сегодня**, **Детали цели**, **Создание цели**, **Статистика**, **Настройки**
  + нижняя навигация (`NavigationBar` + `IndexedStack`).
- `StatelessWidget` — экраны, которые только отображают данные
  (`TodayScreen`, `HabitDetailScreen`, `StatisticsScreen`).
- `StatefulWidget` — `HomeShell` (выбранная вкладка) и `HabitEditScreen` (состояние формы).
- Использованы `Row`, `Column`, `Stack` (круговой прогресс с процентом внутри),
  `ListView`, `GridView` (календарь), `Wrap`, `Card`, `ListTile`, `SegmentedButton`,
  `FilterChip`, `Slider`, `Switch`, `showTimePicker`, `AnimatedContainer`.
- Тема **Material 3** (`ColorScheme.fromSeed`), светлая и тёмная, переключается по системе.
- Локализация через `flutter gen-l10n` (ARB-файлы `lib/l10n/app_ru.arb`, `app_en.arb`),
  включая правильные формы множественного числа («1 день», «3 дня», «5 дней»).
- Модель `Habit` с логикой подсчёта серии, лучшей серии и процента выполнения + unit-тесты.

### Структура проекта (неделя 2, до разделения на слои)

```
lib/
├── main.dart              # точка входа
├── app.dart               # MaterialApp: темы, локализация
├── data/mock_habits.dart  # статические данные
├── l10n/                  # ARB-файлы и сгенерированная локализация
├── models/habit.dart      # модель привычки/учебной цели
├── screens/               # экраны
├── theme/app_theme.dart   # тема Material 3, отступы
├── utils/date_utils.dart  # работа с датами
└── widgets/               # переиспользуемые виджеты
```

## 5. Неделя 3 — управление состоянием (базовые подходы)

**Ключевая функция:** отметка выполнения за день, создание, редактирование
и удаление целей. Реализована трижды (отдельные коммиты):
`setState` → `InheritedWidget` → `Provider`.

Подробно с примерами кода: [`docs/week3_state_management.md`](docs/week3_state_management.md).

| | setState | InheritedWidget | Provider |
|---|---|---|---|
| Плюсы | Просто, встроено, нет зависимостей | Доступ из любого места дерева, встроено во Flutter | Мало кода, `watch/read/select`, логика отделена от UI и тестируется unit-тестами |
| Минусы | Prop drilling, дублирование копий данных, логика смешана с UI | Много шаблонного кода, легко ошибиться с подпиской | Внешняя зависимость; для сложной асинхронной логики не хватает структуры |
| Когда применять | Локальное состояние виджета (форма, вкладка, анимация) | Раздача редко меняющихся данных (как `Theme.of`) | Простое общее состояние: настройки, тема, избранное |

## 6. Неделя 4 — продвинутое управление состоянием и архитектура

### Архитектура по слоям

```mermaid
flowchart TD
    subgraph presentation["presentation (UI)"]
        S[Экраны и виджеты] -->|события| B[HabitsBloc]
        B -->|состояния| S
        S <-->|watch / read| P[SettingsNotifier<br/>Provider]
    end
    subgraph domain["domain (бизнес-логика)"]
        E[Habit<br/>сущность]
        R[[HabitRepository<br/>интерфейс]]
        ST[HabitStatistics]
    end
    subgraph data["data (данные)"]
        RI[InMemoryHabitRepository] --> DS[(demo_habits)]
    end
    B --> R
    RI -. реализует .-> R
    DI{{get_it}} -. внедряет .-> B
    DI -. внедряет .-> RI
```

- **domain** — чистый Dart, не зависит от Flutter и от способа хранения:
  сущность `Habit` (подсчёт серий), интерфейс `HabitRepository`,
  сервис `HabitStatistics`.
- **data** — реализации репозиториев. Сейчас `InMemoryHabitRepository`;
  на неделе 6 появится реализация на Hive, а на неделе 8 — Firestore.
- **presentation** — экраны, виджеты, `HabitsBloc` и `SettingsNotifier`.
- **Dependency Injection** — `get_it` (`lib/core/di/injection.dart`).
  BLoC получает репозиторий через конструктор, поэтому в тестах вместо
  настоящего репозитория легко подставить мок (`mocktail`).

### Почему BLoC для основной логики, а Provider — для настроек

| Критерий | BLoC (`flutter_bloc`) | Provider (`ChangeNotifier`) |
|---|---|---|
| Где используется | Список целей, отметки, удаление/отмена, загрузка из репозитория | Тема и язык |
| Явные события | ✅ `HabitToggled`, `HabitSaved`, `HabitDeleted`… — видно, что может произойти | ❌ методы вызываются напрямую |
| Асинхронность и потоки | ✅ `emit.forEach` для `Stream` из репозитория, обработка ошибок | Нужно писать вручную |
| Состояния loading / success / failure | ✅ явный `HabitsStatus` | Флаги вручную |
| Тестирование | ✅ `bloc_test`: «событие → ожидаемые состояния» | ✅ unit-тесты, но без готового DSL |
| Объём кода | Больше (event, state, bloc) | Минимум |

**Вывод:** логика целей — центральная, асинхронная и будет расти
(Hive, сеть, Firestore), поэтому для неё выбран **BLoC** — он даёт
предсказуемый однонаправленный поток данных и удобное тестирование.
Настройки — простое синхронное состояние, для него BLoC избыточен,
поэтому оставлен **Provider**.

### Поток данных на примере отметки цели

1. Пользователь нажимает на кружок → `context.read<HabitsBloc>().add(HabitToggled(id, today))`.
2. `HabitsBloc` находит цель, вызывает `habit.toggleDay(today)` и `repository.saveHabit(...)`.
3. Репозиторий отдаёт новый список в поток `watchHabits()`.
4. `emit.forEach` превращает его в новое `HabitsState` → `BlocBuilder` перерисовывает экраны.

### Структура проекта (неделя 4)

```
lib/
├── main.dart                      # configureDependencies() + runApp
├── app.dart                       # BlocProvider, ChangeNotifierProvider, MaterialApp
├── core/
│   ├── di/injection.dart          # get_it
│   ├── theme/app_theme.dart
│   └── utils/date_utils.dart
├── domain/
│   ├── entities/habit.dart
│   ├── repositories/habit_repository.dart
│   └── services/habit_statistics.dart
├── data/
│   ├── datasources/demo_habits.dart
│   └── repositories/in_memory_habit_repository.dart
├── presentation/
│   ├── blocs/habits/              # habits_bloc.dart, habits_event.dart, habits_state.dart
│   ├── providers/settings_notifier.dart
│   ├── screens/
│   └── widgets/
└── l10n/
```

## 7. Неделя 5 — REST API и JSON

### Источники данных

| API | Что берём | Запрос |
|---|---|---|
| [Open Library Search](https://openlibrary.org/dev/docs/api/search) (бесплатно, без ключа) | Учебные материалы: книги по теме цели | `GET https://openlibrary.org/search.json?q=algorithms&page=1&limit=20&fields=...` |
| Open Library Covers | Обложки книг | `GET https://covers.openlibrary.org/b/id/{cover_i}-M.jpg` |
| [DummyJSON Quotes](https://dummyjson.com/docs/quotes) | Мотивационная «цитата дня» | `GET https://dummyjson.com/quotes/random` |

**Почему Open Library:** приложение про учёбу — к каждой учебной цели можно
подобрать книги. На экране учебной цели есть кнопка **«Подобрать материалы»**,
которая открывает поиск по названию цели.

### Скриншоты

| Цитата дня | Поиск: начальное состояние | Результаты | Книга | Нет интернета |
|---|---|---|---|---|
| ![](docs/screenshots/week5/today.png) | ![](docs/screenshots/week5/materials.png) | ![](docs/screenshots/week5/results.png) | ![](docs/screenshots/week5/book.png) | ![](docs/screenshots/week5/offline.png) |

### Что сделано

- **dio** (`lib/core/network/dio_client.dart`): таймауты подключения/чтения,
  заголовки, логирование в debug-режиме.
- **Обработка ошибок:** `DioException` → доменные ошибки `Failure`
  (`NetworkFailure`, `TimeoutFailure`, `ServerFailure`, `ParsingFailure`) →
  понятный текст на экране («Нет подключения к интернету», «Сервер не отвечает»…).
- **JSON-сериализация через `json_serializable`:** DTO `BookDto`,
  `BookSearchResponseDto`, `QuoteDto` (файлы `*.g.dart` генерируются
  командой `dart run build_runner build --delete-conflicting-outputs`).
  DTO преобразуются в доменные сущности `Book`, `Quote`.
- **`MaterialsBloc`** — состояния `initial / loading / success / empty / failure`:
  - поиск с **debounce 400 мс** (`stream_transform`) + `restartable` — устаревшие запросы отбрасываются;
  - **pull-to-refresh** (`RefreshIndicator`);
  - **пагинация** — бесконечная прокрутка, `droppable` защищает от двойной загрузки;
  - ошибка подгрузки следующей страницы не стирает уже загруженный список.
- **`QuoteCubit`** — цитата дня на экране «Сегодня» (при ошибке карточка скрывается).
- Новые экраны: **Учебные материалы** и **Карточка книги** (с Hero-анимацией обложки).
- Тесты: разбор JSON (фикстура с реальным форматом ответа), маппинг ошибок
  через мок `Dio` (mocktail), `MaterialsBloc` (debounce, пустой результат,
  ошибка, пагинация, refresh), `QuoteCubit`, widget-тесты экрана поиска.

### Поток данных

```
SearchBar ──MaterialsQueryChanged──▶ MaterialsBloc ──(debounce 400мс)──▶ MaterialsRepository
                                          ▲                                   │
                                          │ MaterialsState                    ▼
ListView.builder ◀──── BlocBuilder ───────┘                      OpenLibraryApi (dio) ──▶ JSON ──▶ BookDto ──▶ Book
```

## 8. Неделя 6 — локальное хранение данных

### Что где хранится

| Данные | Хранилище | Файл |
|---|---|---|
| Тема и язык | **SharedPreferences** | `data/repositories/shared_prefs_settings_repository.dart` |
| Привычки и учебные цели, история выполнений | **Hive** (box `habits`) | `data/repositories/hive_habit_repository.dart` |
| Кэш ответов API (поиск книг, цитата дня) | **Hive** (box `api_cache`) | `data/datasources/local/materials_local_data_source.dart` |
| Избранные учебные материалы | **Hive** (box `favorites`) | `data/repositories/hive_favorites_repository.dart` |
| История поиска, служебные флаги | **Hive** (box `meta`) | там же |

Значения в Hive хранятся JSON-строками (модели на `json_serializable`), поэтому
не нужны TypeAdapter-ы и легко менять структуру данных.

### Стратегия offline-first

| Данные | Стратегия | Поведение без интернета |
|---|---|---|
| Цели и отметки | **Local-first**: источник правды — Hive | Работает полностью |
| Поиск книг | **Network-first + кэш**: ответ из сети сохраняется; при `NetworkFailure`/`TimeoutFailure` отдаётся кэш | Показывается кэш и плашка «Нет сети — показаны сохранённые результаты от …» |
| Цитата дня | **Cache-first**: в течение дня берётся из кэша, сеть — раз в день | Показывается последняя сохранённая |
| Избранное | Книга сохраняется целиком | Доступно полностью |

Ошибка сервера (5xx) кэшем **не** подменяется — пользователь должен знать, что сервер сломан.

### Скриншоты

| Сохранение книг | Тёмная тема сохранена | Перезапуск без сети | История поиска | Кэш без сети | Сохранённые |
|---|---|---|---|---|---|
| ![](docs/screenshots/week6/results_saved.png) | ![](docs/screenshots/week6/settings_dark.png) | ![](docs/screenshots/week6/restart_today.png) | ![](docs/screenshots/week6/recent.png) | ![](docs/screenshots/week6/offline_cache.png) | ![](docs/screenshots/week6/saved_tab.png) |

Сценарий на скриншотах: в первом запуске (с интернетом) выполнен поиск,
две книги добавлены в «Сохранённые», выбрана тёмная тема. Затем приложение
перезапущено **без интернета**: тема, цели, цитата дня, история поиска,
результаты поиска и сохранённые книги на месте.

### Что ещё сделано

- `InMemoryHabitRepository` заменён на `HiveHabitRepository` — BLoC и экраны
  не изменились (сработал паттерн Repository + DI).
- При первом запуске добавляются демо-цели (только один раз).
- Вкладки «Поиск / Сохранённые», закладка на карточке книги (`FavoritesCubit`).
- «Очистить кэш» в настройках.
- Язык по умолчанию — язык устройства (если это русский или английский).
- Тесты: Hive-репозитории во временной папке (в т.ч. «перезапуск» — закрытие
  и повторное открытие коробок), SharedPreferences, offline-сценарии
  репозитория материалов, история поиска, избранное.

## 9. Доменная модель (расширение по ТЗ)

До недели 6 модель была упрощённой: у цели был список выполненных дней.
Перед неделей 7 модель доведена до ТЗ — без неё не сделать вкладки
«Привычки» и «Цели» и модуль геймификации.

```mermaid
classDiagram
    class Category { id, name, sortOrder, colorValue }
    class Habit {
      id, title, categoryId?
      kind: positive | quit | numeric
      unit?, target?
      schedule: HabitSchedule
      reminderMinutes?, archived, placeId?
    }
    class HabitSchedule { daily | weekdays(set) | timesPerWeek(n) }
    class HabitEntry { habitId, date, value: EntryValue }
    class EntryValue { <<sealed>> Done ✔ | Failed ✘ | Skipped 0 | Amount(число) }
    class HabitHistory { currentStreak, bestStreak, successCount, totalAmount, monthly, completionRate() }
    class StudyGoal { id, title, target, unit, deadline, linkedHabitIds, manualProgress }
    class GoalProgress { current, fraction, daysLeft, neededPerDay }
    Category "1" --> "*" Habit
    Habit --> HabitSchedule
    Habit "1" --> "*" HabitEntry
    HabitEntry --> EntryValue
    HabitHistory ..> HabitEntry : считает по
    StudyGoal "*" --> "*" Habit : linkedHabitIds
    GoalProgress ..> StudyGoal
```

### Правила отметок и серий

| Значение | Обычная привычка | Отказ от вредного | Серия |
|---|---|---|---|
| ✔ | выполнил | удержался | +1 |
| ✘ | не выполнил | сорвался | **обрывает** |
| 0 | пропуск | пропуск | не влияет |
| пусто (нет записи) | — | — | не влияет |
| число > 0 (числовая) | выполнено | — | +1 |

- Записи создаются **только** для отмеченных дней — пустые дни не хранятся.
- `HabitHistory` (domain) считает текущую и лучшую серию, дни выполнения,
  сумму для числовых привычек, итоги по месяцам и процент выполнения.
- Прогресс учебной цели (`GoalProgress`): ручная поправка + сумма значений
  привязанных числовых привычек (или число ✔ для обычных) с даты создания цели.

### Хранение

- Привычки, отметки, категории и цели — отдельные коллекции Hive
  (`LocalCollection`). Отметка за день — маленький отдельный документ
  `habitId|yyyy-MM-dd`, поэтому нажатие ✔ не перезаписывает всю привычку.
- У каждой записи есть `updatedAt` и флаг удаления — это понадобится для
  синхронизации с Firestore (неделя 8).
- **Миграция:** данные старого формата (недели 4–6) при первом запуске
  переносятся в новый (`LocalBootstrap.migrateLegacy`, покрыто тестом).

### Интерфейс

- «Сегодня» группирует привычки по категориям; нажатие на кружок — ✔,
  долгое нажатие — выбор ✔ / ✘ / 0 / число; числовая привычка — ввод числа.
- Детали привычки: текущая/лучшая серия, дни выполнения, срывы, сумма,
  календарь (можно отметить прошедший день), тепловая карта за 20 недель,
  таблица и полоски по месяцам, архивирование.

## 10. Модуль «Геймификация» (скрыт по умолчанию)

В настройках есть флаг «Включить геймификацию» (SharedPreferences,
по умолчанию **выключен**). Пока он выключен, в интерфейсе нет ни одного
упоминания метрик.

**Доменная логика** — `lib/domain/services/metric_calculator.dart`
(чистая функция, 14 unit-тестов в `test/domain/metric_calculator_test.dart`):

| | Пропорциональный (пресет Power, %) | Абсолютный (пресет Money, тг) |
|---|---|---|
| Прирост за день | `лимит × очки / максимум возможных очков` | `MIN(лимит, сумма наград)` |
| Потеря за день | `MIN(лимит потери, сумма штрафов за ✘)` | то же |
| Пресет | +1% / −50% в день, старт 0% | +300 000 / −1 000 000 в день, старт 0 |

- **Очки дня** — сумма наград привязанных привычек, отмеченных ✔ (или числом > 0).
- **Максимум возможных очков** — сумма наград привычек, которые в этот день
  отмечены ✔/✘/числом или запланированы, но не отмечены. Пропуск (0)
  в максимум не входит — он ни на что не влияет.
- **Значение** = старт + Σ(прирост − потеря) по всем дням; может быть отрицательным.
- Связь привычка → метрика (`HabitMetricRule`: награда за ✔, штраф за ✘)
  **необязательна**; одна привычка может влиять на несколько метрик.
- Значения не хранятся, а считаются из отметок (`MetricsCubit` пересчитывает
  при любом изменении метрик, связей, привычек или отметок) — поэтому
  **при изменении весов история пересчитывается автоматически**.

### Интерфейс модуля (после недели 7)

- **Настройки** → переключатель «Включить геймификацию».
- **Профиль → Метрики** (`/profile/metrics`): список метрик с текущим значением
  и изменением за сегодня; создание своей метрики или по пресету Power / Money;
  маршрут защищён redirect-ом — при выключенном модуле недоступен даже по ссылке.
- **Экран метрики**: значение, график (`CustomPainter`), влияющие привычки,
  история по дням — вклад, прирост, потеря, итог и значение на конец дня.
- **Настройки привычки** → свёрнутый блок «Влияние на метрики»: для каждой
  метрики переключатель, награда за ✔ и штраф за ✘ + подсказка
  «терять должно быть легче, чем набирать».
- **Плашка** с текущими значениями — на «Сегодня» и в окне отметки дня.

| Сегодня с плашкой | Метрики | Метрика: график и история | Новая метрика (пресеты) | Влияние на метрики |
|---|---|---|---|---|
| ![](docs/screenshots/gamification/today.png) | ![](docs/screenshots/gamification/metrics.png) | ![](docs/screenshots/gamification/metric_detail.png) | ![](docs/screenshots/gamification/metric_edit.png) | ![](docs/screenshots/gamification/habit_rules.png) |

## 11. Неделя 7 — навигация (GoRouter) и адаптивный интерфейс

### Карта маршрутов

```
/login                         вход / регистрация / гость           (публичный)
StatefulShellRoute (5 вкладок, у каждой свой стек):
  /today                       Сегодня
  /habits                      Привычки
    /habits/categories         Категории (внутри вкладки)
  /stats                       Статистика
  /goals                       Цели
    /goals/new                 новая цель          (поверх навигации)
    /goals/:goalId             детали цели         (внутри вкладки)
      /goals/:goalId/edit      редактирование      (поверх навигации)
  /profile                     Профиль
    /profile/settings          Настройки (внутри вкладки)
/habit/new?category=…          новая привычка (query-параметр)
/habit/:id                     детали привычки (path-параметр)
  /habit/:id/edit              редактирование
/materials?q=…                 поиск учебных материалов
  /materials/book              карточка книги (объект через extra)
```

- **Именованные маршруты**: `context.pushNamed(AppRoutes.habit, pathParameters: {'id': id})`
  — путь меняется в одном месте (`lib/presentation/router/app_router.dart`).
- **Параметры**: path (`:id`, `:goalId`), query (`?q=`, `?category=`), объект (`extra: book`).
- **Вложенная навигация**: `StatefulShellRoute.indexedStack` — у каждой вкладки
  свой `Navigator`; при переключении вкладок стек сохраняется, повторное
  нажатие на вкладку возвращает к её началу.
- **Защита маршрутов (redirect)**: функция `authRedirect` — не вошёл →
  `/login?from=<куда шёл>`, после входа — обратно. `refreshListenable`
  слушает поток авторизации, поэтому вход/выход сразу меняют экран.
- **Авторизация** — интерфейс `AuthRepository`; на неделе 7 реализация
  `LocalAuthRepository` (гостевой режим, флаг в SharedPreferences),
  на неделе 8 — Firebase. Роутер и экраны при замене не меняются.
- `errorBuilder` — экран «Страница не найдена» для неизвестного адреса.

### Адаптивная вёрстка

| Класс ширины (Material 3) | Пример | Навигация | Раскладка |
|---|---|---|---|
| compact < 600 | телефон, портрет | `NavigationBar` снизу | одна колонка |
| medium 600–839 | телефон, альбом | `NavigationRail` | «Сегодня»: прогресс слева, список справа |
| expanded ≥ 840 | планшет | `NavigationRail` (с подписями ≥ 1200) | «Привычки»: список + детали (master-detail); детали — 2 колонки; цели — 2–3 колонки |

- `context.windowSize` (`lib/core/layout/breakpoints.dart`) использует
  `MediaQuery.sizeOf` — виджет перестраивается только при смене размера.
- Формы и экран входа ограничены по ширине (`ConstrainedBox`), календарь
  не растягивается на широком экране.
- Виджет-тесты проверяют три размера экрана: телефон, альбомная ориентация,
  планшет (`test/presentation/navigation_test.dart`).

### Новые экраны

Вход, Привычки (с архивом), Категории (создать / переименовать / перетащить /
удалить), Учебные цели, Детали цели, Создание цели (дедлайн, привязка
привычек, книга из «Сохранённых»), Профиль.

### Скриншоты

| Вход (без Firebase) | Сегодня | Привычки | Детали привычки | Цели | Детали цели |
|---|---|---|---|---|---|
| ![](docs/screenshots/week7/login.png) | ![](docs/screenshots/week7/today.png) | ![](docs/screenshots/week7/habits.png) | ![](docs/screenshots/week7/detail.png) | ![](docs/screenshots/week7/goals.png) | ![](docs/screenshots/week7/goal_detail.png) |

| Альбомная ориентация | Планшет: список + детали | Планшет, тёмная тема |
|---|---|---|
| ![](docs/screenshots/week7/landscape.png) | ![](docs/screenshots/week7/tablet.png) | ![](docs/screenshots/week7/tablet_dark.png) |

## 12. Неделя 8 — Firebase: Auth, Firestore, Security Rules, FCM

### Что сделано

| Задача | Реализация |
|---|---|
| **Authentication** (email + Google) | `FirebaseAuthRepository` — реализация того же интерфейса `AuthRepository`, что и гостевой режим недели 7. Google — через `signInWithProvider` / `signInWithPopup` (отдельный пакет google_sign_in не нужен). Ошибки Firebase → `AuthErrorCode` → понятный текст. |
| **Cloud Firestore** | `SyncService` + `FirestoreSyncDataSource`: данные пользователя в `users/{uid}/{habits, entries, categories, goals, metrics, metric_rules}`. |
| **Offline-first** | Источник правды — Hive. При входе: скачиваем новые записи, выгружаем локальные, дальше слушаем изменения в обе стороны. Конфликт — побеждает более новая запись (`updatedAt`), удаление — «надгробие». Офлайн-кэш Firestore ставит записи в очередь. |
| **Security Rules** | `firestore.rules`: читать и писать можно только свои `users/{uid}/…`; проверяется формат документа (`u`, `d`, `v`) и размер; всё остальное закрыто. |
| **FCM (push)** | `PushService`: разрешение, токен устройства → `users/{uid}/devices/{token}`, подписка на тему `daily_summary`, показ сообщения на переднем плане, переход по `data.route` при нажатии. |
| **Локальные напоминания** | `planReminders` (чистая функция) + `LocalNotificationsScheduler` (flutter_local_notifications): время на каждую привычку (по дням недели — отдельно), ежедневная сводка из настроек. Работают без интернета. |

Если Firebase не подключён (шаблонный `lib/firebase_options.dart`),
приложение работает как раньше: гостевой режим, данные только на устройстве.
Так собираются CI и web-версия без секретов.

```
Вход → AuthRepository.authStateChanges()
        ├─ GoRouter.redirect (неделя 7)
        ├─ SyncService.bindTo(): аккаунт → start(uid), гость/выход → stop()
        └─ PushService.registerDevice(uid)
Hive (LocalCollection) ──localChanges──▶ Firestore users/{uid}/…
Hive ◀──applyRemote (если новее)── Firestore snapshots (другие устройства)
```

### Как подключить свой проект Firebase

1. Создать проект в [Firebase Console](https://console.firebase.google.com),
   включить **Authentication → Email/Password** и **Google**, создать **Firestore**.
2. Установить CLI и сгенерировать настройки (перезапишет шаблон `lib/firebase_options.dart`):
   ```bash
   npm i -g firebase-tools && firebase login
   dart pub global activate flutterfire_cli
   flutterfire configure            # выбрать проект и платформы Android/iOS/Web
   ```
3. Для входа через Google на Android добавить SHA-1 ключа в настройки
   Android-приложения в консоли (`cd android && ./gradlew signingReport`).
4. Опубликовать правила: `firebase deploy --only firestore:rules`.
5. Проверить push: Профиль → скопировать «Токен устройства (FCM)» →
   Firebase Console → Messaging → «Send test message». Можно добавить
   в данные `route = /habit/water` — нажатие откроет эту привычку.

### Тесты

- `test/data/sync_service_test.dart` — выгрузка данных гостя, загрузка на новое
  устройство, отправка изменений и удалений, изменения с другого устройства,
  конфликт по времени, смена аккаунта, работа без сети (облако — реализация
  `SyncRemoteDataSource` в памяти).
- `test/data/firebase_auth_repository_test.dart` — `FirebaseAuth` замокан через mocktail.
- `test/domain/reminder_planner_test.dart` — расписание напоминаний и ближайшее срабатывание.

Пакеты `fake_cloud_firestore` / `firebase_auth_mocks` не подошли (требуют
`equatable ^2`), поэтому Firestore спрятан за собственным интерфейсом —
это заодно и пример паттерна Repository/DataSource.

**Не проверено автоматически:** Security Rules на эмуляторе Firestore и
реальная доставка push — нужен настоящий проект Firebase и устройство
(шаги выше).

## 13. Неделя 9 — карты и геолокация

**Идея по теме:** привычку можно привязать к месту (спортзал, библиотека,
место для учёбы). На карте видно места, их радиус и привычки, а на
«Сегодня» появляется подсказка «Вы рядом: Спортзал — не забудьте
Тренировку».

| Что | Где |
|---|---|
| Сущности `Place`, `GeoPoint` (расстояние по формуле гаверсинусов), `LocationResult` (sealed: найдено / отказ / отказ навсегда / геолокация выключена / ошибка) | `lib/domain/entities/` |
| `findNearbyPlaces` — места в радиусе с невыполненными привычками | `lib/domain/services/nearby_places.dart` |
| `GeolocatorLocationRepository` — служба → разрешение → координаты (таймаут 15 с) | `lib/data/services/` |
| `HivePlaceRepository` (+ синхронизация `places` с Firestore) | `lib/data/repositories/` |
| `PlacesCubit`, `LocationCubit` (тихая проверка при запуске без диалога) | `lib/presentation/blocs/` |
| Экран карты: маркеры, информационные окна, круги радиуса, долгое нажатие — новое место, «Моё местоположение», режим выбора места для привычки | `lib/presentation/screens/places_map_screen.dart` |
| `HabitMap` — один виджет, внутри Google Maps или OpenStreetMap | `lib/presentation/widgets/map/` |

**Маршруты:** `/profile/places?focus=<id>` (вкладка «Профиль → Места на карте»)
и `/places/pick?selected=<id>` — выбор места из настроек привычки (экран
возвращает id через `pop`).

### Отказ в разрешении (обязательный пункт)

| Ситуация | Что видит пользователь |
|---|---|
| Отказ | Плашка «Нет доступа к геопозиции» + кнопка **Разрешить** (диалог ещё раз) |
| Отказ навсегда | Плашка + кнопка **Настройки** (`Geolocator.openAppSettings`) |
| Геолокация выключена | Плашка + кнопка **Включить** (`openLocationSettings`) |
| Таймаут / нет сигнала | Плашка + **Повторить** |

Карта и места работают в любом случае, просто без синего маркера «я».
Все варианты покрыты тестами (`test/presentation/location_cubit_test.dart`,
`test/presentation/places_test.dart`).

### Google Maps и ключ

- **С ключом** — Google Maps (`google_maps_flutter`):
  ```bash
  # android/local.properties (файл не попадает в git):
  MAPS_API_KEY=ваш_ключ
  # запуск:
  flutter run --dart-define=MAPS_API_KEY=ваш_ключ
  ```
  Ключ создаётся в Google Cloud Console → APIs & Services → Credentials;
  включить «Maps SDK for Android» (и «Maps JavaScript API» для браузера).
  В браузере скрипт Google Maps подключается из кода
  (`lib/core/maps/google_maps_loader_web.dart`), поэтому ключ не лежит
  в `web/index.html`.
- **Без ключа** — карта OpenStreetMap (`flutter_map`) с теми же маркерами,
  окнами и радиусами. Поэтому приложение запускается и показывается
  в браузере без настройки.

Выбор — в `MapsConfig.backend` (`lib/core/maps/maps_config.dart`); экраны
об этом не знают (тот же приём, что Repository, только для UI).

## 14. Неделя 10 — оптимизация производительности

Подробно, с замерами и инструкцией для DevTools: [`docs/week10_performance.md`](docs/week10_performance.md).

| Замер | До | После |
|---|---|---|
| Чтение 5000 отметок из Hive | ~12 мс | **~2 мс** |
| Отметка ✔ → новый список у подписчика | ~10 мс | **~2 мс** |
| Перестроенных карточек при отметке одной привычки из 20 | 13 | **1** |

- **Кэш разобранного JSON** в `LocalCollection` и склейка событий `putAll`;
  попутно исправлена гонка в `watch()`.
- **Точечные подписки**: каждая карточка «Сегодня» слушает только свою
  привычку (`context.select`), экран — только статус (`BlocSelector`).
- **`ListView.builder`** на всех длинных списках.
- **Пагинация**: «Детали привычки → Вся история отметок» — бесконечная
  прокрутка по 20 записей (`HistoryCubit`, курсор — дата).
- **`cached_network_image`** для обложек книг + `memCacheWidth`.
- **`RepaintBoundary`** для графиков, **`const`** — правило линтера.
- Замер кадров на устройстве: `integration_test/scroll_performance_test.dart`
  + `test_driver/perf_driver.dart` (`flutter drive --profile …`).

## 15. Неделя 11 — камера, датчики и свой Platform Channel (Kotlin)

### Собственный Platform Channel

Нативный код: [`MainActivity.kt`](android/app/src/main/kotlin/kz/almau/habit_study_tracker/MainActivity.kt),
Dart-сторона: `lib/data/services/platform_device_repository.dart`.

| Канал | Метод / событие | Что делает (Android API) |
|---|---|---|
| `MethodChannel` `…/device` | `getBatteryLevel` | заряд, % (`BatteryManager`) |
| | `getDeviceInfo` | производитель, модель, версия Android (`Build`) |
| | `getScreenTimeMinutes` | время экрана за сегодня (`UsageStatsManager`); без доступа — ошибка `NO_PERMISSION` |
| | `hasUsageAccess`, `openUsageAccessSettings` | проверить / открыть экран выдачи доступа «Статистика использования» |
| | `hasStepSensor` | есть ли датчик шагов |
| `EventChannel` `…/steps` | поток событий | показания шагомера `Sensor.TYPE_STEP_COUNTER` |

- **MethodChannel** — запрос → ответ (`invokeMethod`), **EventChannel** — поток
  событий (`receiveBroadcastStream`): подписка на датчик живёт, пока Dart слушает.
- Ошибки платформы (`PlatformException`) и отсутствие нативной части
  (`MissingPluginException`: браузер, iOS) превращаются в «недоступно» —
  приложение не падает.
- Тесты каналов без телефона: нативная сторона подменяется
  `setMockMethodCallHandler` / `setMockStreamHandler`
  (`test/data/platform_device_repository_test.dart`).

### Датчики

- **Шагомер:** «Профиль → Устройство и датчики → Включить шагомер»
  (разрешение «Физическая активность»). Числовая привычка с переключателем
  «Шагомер» заполняется автоматически. Шаги за день = показание − показание
  утром; перезагрузка телефона учитывается (`updateStepDay`, 6 тестов).
- **Время экрана:** отказ «Меньше телефона» с переключателем «По времени
  экрана» и лимитом в минутах — если за день больше лимита, день
  автоматически отмечается ✘.

### Камера: фото-подтверждение и фотодневник

- «Детали привычки → Фото-подтверждение»: камера или галерея (`image_picker`,
  фото сжимается до 1280 px / качество 70) → фото сохраняется за сегодня,
  привычка отмечается ✔.
- «Фотодневник»: сетка миниатюр (`GridView.builder`, миниатюры декодируются
  в маленьком размере), просмотр на весь экран с масштабированием
  (`InteractiveViewer`), удаление.
- Фото хранятся только на устройстве (Hive, base64) и не синхронизируются.

**Проверить на телефоне:** камера, шагомер, время экрана и заряд работают
только на реальном Android-устройстве (в эмуляторе нет датчика шагов).
В браузере экран «Устройство» честно пишет «Доступно на Android-телефоне».

## 16. Неделя 12 — CI/CD (GitHub Actions)

Файл: [`.github/workflows/build.yml`](.github/workflows/build.yml). Запускается
на каждый пуш и pull request.

```mermaid
flowchart LR
    push[push / PR] --> checks[Анализ и тесты<br/>format · analyze · test --coverage<br/>порог покрытия 40%]
    push --> integration[Integration-тест<br/>Linux + xvfb]
    checks --> android[Android<br/>APK + AAB, --obfuscate]
    checks --> web[Web<br/>flutter build web]
    android -->|main| release[Releases: APK, AAB]
    web -->|main| pages[GitHub Pages]
```

| Job | Шаги |
|---|---|
| **Анализ и тесты** | `flutter pub get` → `dart format --set-exit-if-changed` → `flutter analyze` → `flutter test --coverage` → `dart run tool/coverage.dart --min 40` (таблица покрытия на странице запуска, `lcov.info` — артефакт) |
| **Integration-тест** | сборка Linux-версии и запуск сквозного сценария под виртуальным экраном (`xvfb-run`) |
| **Android** | `flutter build apk` и `flutter build appbundle` (release, `--obfuscate --split-debug-info`) → артефакты APK, AAB и символы отладки |
| **Web** | `flutter build web` → артефакт для Pages |
| **Публикация** (только основная ветка) | APK и AAB в Releases, web на GitHub Pages |

Сборки ждут прохождения проверок (`needs: checks`): APK не собирается из
кода, который не прошёл анализ или тесты. `concurrency` отменяет устаревший
запуск при новом пуше в ту же ветку.

**Скачать сборку:** вкладка **Actions** → нужный запуск → внизу **Artifacts**
(`habit-study-tracker-apk`, `habit-study-tracker-aab`, `coverage-lcov`).

## 17. Неделя 13 — тестирование

```bash
flutter test --coverage              # unit + widget (240+ тестов)
dart run tool/coverage.dart --min 40 # сводка покрытия по слоям
xvfb-run -a flutter test integration_test/app_flow_test.dart -d linux  # как в CI
flutter test integration_test/app_flow_test.dart                       # на телефоне
```

| Вид | Что проверяется | Где |
|---|---|---|
| **Unit** | серии (✘ обрывает, 0 и пусто не влияют), числовые привычки, статистика, цели, метрики в обоих режимах и лимиты, пересчёт после смены весов, расписание, расстояния, шагомер, напоминания, разбор чисел | `test/domain`, `test/core` |
| **Репозитории и хранилище** | Hive (перезапуск, повреждённые записи, миграция), синхронизация с «облаком» в памяти, SharedPreferences, кэш API, Firebase Auth на моках (mocktail), Platform Channel с подменой нативной стороны | `test/data` |
| **BLoC / Cubit** | `bloc_test` + mocktail: HabitsBloc, MaterialsBloc (debounce, пагинация), Location, Metrics, History, Quote | `test/presentation/*_test.dart` |
| **Widget** | экраны «Сегодня», формы, детали, навигация и redirect, адаптивная вёрстка (3 размера), карта, фото, устройство, геймификация | `test/presentation` |
| **Производительность** | одна отметка перестраивает одну карточку | `test/performance` |
| **Integration** | настоящее приложение целиком: **регистрация → новая привычка → ✔ → серия 1 день** | `integration_test/app_flow_test.dart` |

**Покрытие: ≈ 83%** при требовании > 40% (без сгенерированного кода `*.g.dart`
и локализации). CI падает, если покрытие опустится ниже 40%.

Для integration-теста регистрация идёт через `InMemoryAuthRepository`
(`integration_test/support/`) — тот же интерфейс `AuthRepository`, что и у
Firebase, поэтому сценарий проходит без сети и настоящего проекта Firebase.

## 18. Неделя 14 — release-сборка и подготовка к публикации

Пошаговая инструкция (ключ, сборка, Crashlytics, Google Play, App
Distribution, App Store): [`docs/release_guide.md`](docs/release_guide.md).

| Требование | Что сделано |
|---|---|
| Подпись (keystore) | `android/app/build.gradle.kts` читает `android/key.properties`; без него — отладочный ключ, сборка не ломается. В CI ключ берётся из GitHub Secrets |
| Иконка | `assets/icon/` → `flutter_launcher_icons` (Android, адаптивная иконка, iOS, web) |
| Splash | `flutter_native_splash` (Android, Android 12+, iOS, web) |
| Версия | `1.0.0+14` в `pubspec.yaml` |
| Обфускация | `--obfuscate --split-debug-info=build/symbols` + R8 (`isMinifyEnabled`, `isShrinkResources`); символы — артефакт CI |
| Crashlytics | `lib/core/firebase/crash_reporting.dart`: ошибки Flutter и асинхронные ошибки → Crashlytics; «Настройки → Отправить тестовый отчёт / Тестовый сбой» (видно, когда Firebase подключён) |
| AAB | `flutter build appbundle` в CI → артефакт и Releases |
| Материалы для магазина | [`docs/store/`](docs/store): описание ru/en, анкета Data safety, иконка 512, баннер 1024×500, скриншоты, [политика конфиденциальности](docs/store/privacy_policy.md) (страница `web/privacy.html` публикуется вместе с web-версией) |
| App Store | краткие шаги в `docs/release_guide.md` |

| Иконка | Баннер для Google Play |
|---|---|
| ![](docs/store/icon_512.png) | ![](docs/store/feature_graphic.png) |

**Сделать самому (нужны ваши аккаунты):** создать keystore, подключить
Firebase и сделать тестовый сбой (скриншот Crashlytics), загрузить AAB
в Play Console или раздать APK через App Distribution.

## 19. Недели 15–16 — презентация и защита

- [`docs/presentation_plan.md`](docs/presentation_plan.md) — сценарий
  демонстрации и видео на 7–10 минут: что показать, что сказать и куда
  нажать, плюс что делать, если что-то пошло не так.
- [`docs/defense_guide.md`](docs/defense_guide.md) — шпаргалка к защите:
  устройство приложения, «маршрут одного нажатия» через все слои и ответы
  на вопросы по каждой неделе.

## 20. План по неделям

| Неделя | Тема | Статус |
|---|---|---|
| 1 | Введение во Flutter и Dart | ✅ |
| 2 | Виджеты и построение UI | ✅ |
| 3 | Управление состоянием: setState → InheritedWidget → Provider | ✅ |
| 4 | BLoC, слои, Repository, DI | ✅ |
| 5 | REST API и JSON | ✅ |
| 6 | Локальное хранение данных | ✅ |
| 7 | GoRouter, адаптивный интерфейс | ✅ |
| 8 | Firebase: Auth, Firestore, FCM | ✅ |
| 9 | Google Maps, геолокация (места для привычек) | ✅ |
| 10 | Производительность, DevTools | ✅ |
| 11 | Камера/датчики, Platform Channel (Kotlin) | ✅ |
| 12 | CI/CD (GitHub Actions) | ✅ |
| 13 | Тестирование, покрытие > 40% | ✅ (~83%) |
| 14 | Release-сборка, Crashlytics | ✅ |
| 15–16 | Презентация, защита | ✅ (план демонстрации и шпаргалка) |
| + | Модуль «Геймификация» | ✅ |

**Что остаётся сделать вручную** (нужны устройство или ваши аккаунты):
скриншоты DevTools «до/после» (`docs/week10_performance.md`), проверка камеры,
шагомера и уведомлений на телефоне, подключение Firebase
(`flutterfire configure`) и тестовый сбой Crashlytics, ключ Google Maps
(по желанию), keystore и загрузка AAB (`docs/release_guide.md`).
