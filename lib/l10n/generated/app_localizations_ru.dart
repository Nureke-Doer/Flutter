// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Habit & Study Tracker';

  @override
  String get navToday => 'Сегодня';

  @override
  String get navStatistics => 'Статистика';

  @override
  String get todayTitle => 'Сегодня';

  @override
  String todayProgress(int done, int total) {
    return 'Выполнено $done из $total';
  }

  @override
  String get todayAllDone => 'Все привычки на сегодня выполнены! 🎉';

  @override
  String get todayKeepGoing => 'Продолжай — ты на верном пути!';

  @override
  String get todayEmpty => 'На сегодня ничего не запланировано';

  @override
  String get todayEmptyHint =>
      'Нажми «Добавить», чтобы создать первую привычку';

  @override
  String get addHabit => 'Добавить';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
      zero: 'нет серии',
    );
    return '$_temp0';
  }

  @override
  String get detailCurrentStreak => 'Текущая серия';

  @override
  String get detailBestStreak => 'Лучшая серия';

  @override
  String get detailCompletion => 'За 30 дней';

  @override
  String get detailCalendar =>
      'Календарь отметок (нажми на день, чтобы изменить)';

  @override
  String get detailSchedule => 'Расписание';

  @override
  String get detailReminder => 'Напоминание';

  @override
  String get detailNoReminder => 'Без напоминания';

  @override
  String get detailEveryDay => 'Каждый день';

  @override
  String get detailDescription => 'Описание';

  @override
  String get detailTarget => 'Цель на день';

  @override
  String get edit => 'Изменить';

  @override
  String get delete => 'Удалить';

  @override
  String get cancel => 'Отмена';

  @override
  String deleteConfirmTitle(String title) {
    return 'Удалить «$title»?';
  }

  @override
  String get deleteConfirmBody => 'История отметок тоже будет удалена.';

  @override
  String get editNewTitle => 'Новая привычка';

  @override
  String get editEditTitle => 'Редактирование';

  @override
  String get editFieldTitle => 'Название';

  @override
  String get editFieldTitleHint => 'Например: Английский язык';

  @override
  String get editFieldTitleError => 'Введите название';

  @override
  String get editFieldDescription => 'Описание (необязательно)';

  @override
  String get editType => 'Тип';

  @override
  String get editIcon => 'Иконка';

  @override
  String get editColor => 'Цвет';

  @override
  String get editDays => 'Дни недели';

  @override
  String get editDaysError => 'Выберите хотя бы один день';

  @override
  String get editReminder => 'Напоминание';

  @override
  String get editReminderOff => 'Выключено';

  @override
  String get save => 'Сохранить';

  @override
  String get savedMessage => 'Сохранено';

  @override
  String get statsTitle => 'Статистика';

  @override
  String get statsWeekRate => 'Выполнение за 7 дней';

  @override
  String get statsCompletedTotal => 'Дней выполнения';

  @override
  String get statsActiveHabits => 'Активных привычек';

  @override
  String get statsLast7Days => 'Последние 7 дней';

  @override
  String get statsTopStreaks => 'Лучшие серии';

  @override
  String get statsEmpty => 'Добавь привычки, чтобы увидеть статистику';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsAppearance => 'Оформление';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get themeSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get settingsAbout => 'О приложении';

  @override
  String settingsVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get detailMarkToday => 'Отметить сегодня';

  @override
  String get detailDoneToday => 'Выполнено сегодня';

  @override
  String get deletedMessage => 'Привычка удалена';

  @override
  String get undo => 'Отменить';

  @override
  String get errorLoading => 'Не удалось загрузить данные';

  @override
  String get retry => 'Повторить';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'English';

  @override
  String get materialsTitle => 'Учебные материалы';

  @override
  String get materialsSearchHint => 'Поиск книг: тема, автор, предмет…';

  @override
  String get materialsIntro => 'Найди книги и учебники для своих целей';

  @override
  String get materialsSuggestions => 'Популярные темы';

  @override
  String materialsEmpty(String query) {
    return 'По запросу «$query» ничего не найдено';
  }

  @override
  String get materialsEmptyHint =>
      'Попробуй изменить запрос или написать его по-английски';

  @override
  String get materialsLoadMoreError => 'Не удалось загрузить ещё';

  @override
  String materialsFound(int count) {
    return 'Найдено: $count';
  }

  @override
  String get bookAuthors => 'Авторы';

  @override
  String get bookYear => 'Год первой публикации';

  @override
  String get bookPages => 'Страниц';

  @override
  String get bookEditions => 'Изданий';

  @override
  String get bookSubjects => 'Темы';

  @override
  String get bookUnknownAuthor => 'Автор неизвестен';

  @override
  String get bookOpenLibrary => 'Источник: Open Library';

  @override
  String get findMaterials => 'Подобрать материалы';

  @override
  String get errorNetwork => 'Нет подключения к интернету';

  @override
  String get errorTimeout => 'Сервер не отвечает. Попробуй позже';

  @override
  String errorServer(String code) {
    return 'Ошибка сервера ($code)';
  }

  @override
  String get errorParsing => 'Сервер вернул некорректные данные';

  @override
  String get errorUnknown => 'Что-то пошло не так';

  @override
  String get quoteOfDay => 'Цитата дня';

  @override
  String get materialsTabSearch => 'Поиск';

  @override
  String get materialsTabSaved => 'Сохранённые';

  @override
  String get savedEmpty => 'Здесь появятся сохранённые книги';

  @override
  String get savedEmptyHint =>
      'Нажми на закладку у книги — она будет доступна даже без интернета';

  @override
  String get addToSaved => 'Сохранить';

  @override
  String get removeFromSaved => 'Убрать из сохранённых';

  @override
  String offlineBanner(String date) {
    return 'Нет сети — показаны сохранённые результаты от $date';
  }

  @override
  String get recentSearches => 'Недавние запросы';

  @override
  String get clearHistory => 'Очистить';

  @override
  String get settingsData => 'Данные';

  @override
  String get settingsClearCache => 'Очистить кэш';

  @override
  String get settingsClearCacheHint =>
      'Сохранённые ответы API и история поиска';

  @override
  String get cacheCleared => 'Кэш очищен';

  @override
  String get settingsOfflineHint =>
      'Цели, настройки и сохранённые книги хранятся на устройстве и работают без интернета';

  @override
  String get archive => 'В архив';

  @override
  String get unarchive => 'Вернуть из архива';

  @override
  String get archived => 'Привычка в архиве — история сохранена';

  @override
  String get unarchived => 'Привычка возвращена из архива';

  @override
  String get archivedBadge => 'В архиве';

  @override
  String get detailByMonth => 'По месяцам';

  @override
  String get detailFailures => 'Не выполнено';

  @override
  String get detailRelapses => 'Срывов';

  @override
  String get detailHeatmap => 'Тепловая карта (20 недель)';

  @override
  String get detailNoTarget => 'Без цели — любое число > 0 засчитывается';

  @override
  String detailSum(String unit) {
    return 'Всего $unit';
  }

  @override
  String get detailTotalDone => 'Дней выполнено';

  @override
  String get editCategory => 'Категория';

  @override
  String get editSchedule => 'Расписание';

  @override
  String get editTarget => 'Цель на день';

  @override
  String get editTargetError => 'Введите число больше 0';

  @override
  String get editUnit => 'Единица';

  @override
  String get editUnitHint => 'мин, стр., раз';

  @override
  String get entryAmountLabel => 'Сколько сделано';

  @override
  String get entryClear => 'Очистить';

  @override
  String get entryDone => 'Выполнил';

  @override
  String get entryFailed => 'Не выполнил';

  @override
  String get entryHeld => 'Удержался';

  @override
  String get entryRelapsed => 'Сорвался';

  @override
  String get entrySkipped => 'Пропуск (0)';

  @override
  String get entryEmpty => 'не отмечено';

  @override
  String get entryMoreValues => 'Другие значения';

  @override
  String get entrySkipHint =>
      '«Пропуск» и пустой день не прерывают серию и не увеличивают её. Серию обрывает только ✘.';

  @override
  String entryTargetHint(String target) {
    return 'Цель: $target';
  }

  @override
  String get kindPositive => 'Действие';

  @override
  String get kindQuit => 'Отказ';

  @override
  String get kindNumeric => 'Число';

  @override
  String get kindPositiveHint =>
      'Полезное действие: ✔ — выполнил, ✘ — не выполнил.';

  @override
  String get kindQuitHint => 'Отказ от вредного: ✔ — удержался, ✘ — сорвался.';

  @override
  String get kindNumericHint =>
      'Числовая: повторения, минуты, страницы. Число больше 0 — выполнено.';

  @override
  String get monthColumn => 'Месяц';

  @override
  String get sumColumn => 'Сумма';

  @override
  String get noCategory => 'Без категории';

  @override
  String get scheduleDaily => 'Каждый день';

  @override
  String get scheduleWeekdays => 'Дни недели';

  @override
  String get scheduleTimesPerWeek => 'N раз в неделю';

  @override
  String timesPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count раза в неделю',
      many: '$count раз в неделю',
      few: '$count раза в неделю',
      one: '$count раз в неделю',
    );
    return '$_temp0';
  }

  @override
  String weekProgress(int done, int total) {
    return '$done из $total за неделю';
  }

  @override
  String get authEmail => 'Email';

  @override
  String get authEnterEmail => 'Введите email, чтобы восстановить пароль';

  @override
  String get authErrorCancelled => 'Вход отменён';

  @override
  String get authErrorEmailInUse => 'Этот email уже зарегистрирован';

  @override
  String get authErrorInvalidEmail => 'Некорректный email';

  @override
  String get authErrorTooManyRequests =>
      'Слишком много попыток. Попробуйте позже';

  @override
  String get authErrorUnavailable =>
      'Вход через аккаунт недоступен: Firebase не настроен';

  @override
  String get authErrorWeakPassword => 'Пароль должен быть не короче 6 символов';

  @override
  String get authErrorWrongCredentials => 'Неверный email или пароль';

  @override
  String get authFirebaseNotConfigured =>
      'Вход по email и Google станет доступен после подключения проекта Firebase (README → неделя 8). Сейчас можно работать без аккаунта.';

  @override
  String get authForgotPassword => 'Забыли пароль?';

  @override
  String get authGoogle => 'Войти через Google';

  @override
  String get authGuest => 'Продолжить без аккаунта';

  @override
  String get authGuestHint => 'Данные хранятся только на этом устройстве';

  @override
  String get authGuestName => 'Гость';

  @override
  String get authLeaveGuest => 'Выйти из гостевого режима';

  @override
  String get authName => 'Имя';

  @override
  String get authOr => 'или';

  @override
  String get authPassword => 'Пароль';

  @override
  String get authRegister => 'Регистрация';

  @override
  String get authResetSent => 'Письмо для сброса пароля отправлено';

  @override
  String get authSignIn => 'Вход';

  @override
  String get authSignOut => 'Выйти';

  @override
  String get authSignOutBody => 'Привычки останутся на устройстве.';

  @override
  String get authSignOutConfirm => 'Выйти из аккаунта?';

  @override
  String get authSubtitle => 'Привычки и учебные цели в одном месте';

  @override
  String get categoriesEmpty => 'Категорий пока нет';

  @override
  String get categoriesHint =>
      'Перетащите категорию за ручку, чтобы изменить порядок';

  @override
  String get categoriesTitle => 'Категории';

  @override
  String get categoryAdd => 'Новая категория';

  @override
  String get categoryDeleteBody =>
      'Привычки не удалятся — они попадут в «Без категории».';

  @override
  String get goalAdd => 'Новая цель';

  @override
  String get goalAddProgress => 'Добавить прогресс вручную';

  @override
  String get goalBook => 'Книга';

  @override
  String get goalBookHint =>
      'Сохраните книгу в «Учебных материалах», чтобы привязать её к цели';

  @override
  String get goalCompleted => 'Цель достигнута! 🎉';

  @override
  String goalDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'осталось $count дня',
      many: 'осталось $count дней',
      few: 'осталось $count дня',
      one: 'остался $count день',
      zero: 'дедлайн сегодня',
    );
    return '$_temp0';
  }

  @override
  String get goalDaysLeftLabel => 'Дней до дедлайна';

  @override
  String goalDeadline(String date) {
    return 'до $date';
  }

  @override
  String get goalDeadlineLabel => 'Дедлайн';

  @override
  String get goalEdit => 'Редактирование цели';

  @override
  String get goalLinkedHabits => 'Привязанные привычки';

  @override
  String get goalLinkedHint =>
      'Прогресс считается автоматически: числовые привычки добавляют сумму, обычные — по 1 за каждый ✔.';

  @override
  String get goalManualProgress => 'Добавлено вручную';

  @override
  String get goalNew => 'Новая учебная цель';

  @override
  String get goalNoBook => 'Без книги';

  @override
  String get goalNoLinkedHabits => 'Нет — прогресс только вручную';

  @override
  String get goalOverdue => 'Дедлайн прошёл';

  @override
  String goalPerDay(String amount) {
    return 'нужно $amount в день';
  }

  @override
  String goalRemaining(String unit) {
    return 'Осталось $unit';
  }

  @override
  String get goalTarget => 'Сколько нужно';

  @override
  String get goalTitleHint => 'Например: Прочитать 300 страниц';

  @override
  String get goalsEmpty => 'Учебных целей пока нет';

  @override
  String get goalsEmptyHint =>
      'Создайте цель с дедлайном и привяжите к ней привычки';

  @override
  String get goalsTitle => 'Учебные цели';

  @override
  String habitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count привычки',
      many: '$count привычек',
      few: '$count привычки',
      one: '$count привычка',
      zero: 'нет привычек',
    );
    return '$_temp0';
  }

  @override
  String get habitsEmpty => 'Привычек пока нет';

  @override
  String get navGoals => 'Цели';

  @override
  String get navHabits => 'Привычки';

  @override
  String get navProfile => 'Профиль';

  @override
  String get notFound => 'Страница не найдена';

  @override
  String get selectHabitHint => 'Выберите привычку слева';

  @override
  String get settingsGamification => 'Включить геймификацию';

  @override
  String get settingsGamificationHint =>
      'Свои метрики (например, Power и Money), которые растут от выполненных привычек';

  @override
  String showArchived(int count) {
    return 'Архив ($count)';
  }

  @override
  String get habitMetricRules => 'Влияние на метрики';

  @override
  String get habitMetricRulesEmpty =>
      'Метрик пока нет. Создайте их в «Профиль → Метрики».';

  @override
  String get metricAdd => 'Новая метрика';

  @override
  String get metricColContribution => 'Вклад';

  @override
  String get metricColGain => 'Прирост';

  @override
  String get metricColLoss => 'Потеря';

  @override
  String get metricDeleteBody =>
      'Связи с привычками тоже удалятся. Отметки привычек сохранятся.';

  @override
  String get metricHistory => 'История по дням';

  @override
  String get metricHistoryEmpty => 'Пока нет отметок привязанных привычек';

  @override
  String metricLimits(String gain, String loss) {
    return 'в день +$gain / −$loss';
  }

  @override
  String metricLinkedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count привычки',
      many: '$count привычек',
      few: '$count привычки',
      one: '$count привычка',
      zero: 'нет связей',
    );
    return '$_temp0';
  }

  @override
  String get metricLinkedHabits => 'Влияющие привычки';

  @override
  String get metricLossHint =>
      'Совет: терять должно быть легче, чем набирать. Зависимостям лучше ставить самые большие штрафы.';

  @override
  String get metricMaxGain => 'Лимит прироста в день';

  @override
  String get metricMaxLoss => 'Лимит потери в день';

  @override
  String get metricMode => 'Режим начисления';

  @override
  String get metricModeProportional => 'Пропорциональный';

  @override
  String get metricModeAbsolute => 'Абсолютный';

  @override
  String get metricModeProportionalHint =>
      'Прирост = лимит × (очки дня / максимум возможных очков). Выполнил всё — получил лимит.';

  @override
  String get metricModeAbsoluteHint =>
      'Прирост = MIN(лимит, сумма наград). Награды и штрафы — фиксированные суммы.';

  @override
  String get metricNoLinkedHabits =>
      'Пока ни одна привычка не влияет на метрику. Свяжите её в настройках привычки.';

  @override
  String get metricPenalty => 'Штраф за ✘';

  @override
  String get metricReward => 'Награда за ✔';

  @override
  String get metricPresets => 'Готовые пресеты (необязательно)';

  @override
  String get metricPresetPower => 'Power: +1% / −50% в день';

  @override
  String get metricPresetMoney => 'Money: +300 000 / −1 000 000 тг';

  @override
  String metricStart(String value) {
    return 'старт $value';
  }

  @override
  String get metricStartLabel => 'Стартовое значение';

  @override
  String get metricUnit => 'Единица / валюта';

  @override
  String get metricsEmpty => 'Метрик пока нет';

  @override
  String get metricsEmptyHint =>
      'Создайте свою метрику или возьмите пресет Power / Money';

  @override
  String get metricsTitle => 'Метрики';

  @override
  String habitMetricsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count метрики',
      many: '$count метрик',
      few: '$count метрики',
      one: '$count метрика',
      zero: 'не влияет ни на одну метрику',
    );
    return '$_temp0';
  }

  @override
  String get reminderHabitBody => 'Пора отметить привычку ✔';

  @override
  String get reminderSummaryTitle => 'Итоги дня';

  @override
  String get reminderSummaryBody =>
      'Отметьте привычки за сегодня, чтобы не потерять серию 🔥';

  @override
  String get reminderTestTitle => 'Уведомления работают';

  @override
  String get reminderTestBody => 'Так будут выглядеть напоминания о привычках';

  @override
  String get settingsDailySummary => 'Ежедневная сводка';

  @override
  String get settingsDailySummaryOff => 'Выключена';

  @override
  String get settingsRemindersHint =>
      'Время напоминания для каждой привычки задаётся в её настройках. Напоминания работают без интернета.';

  @override
  String get settingsTestNotification => 'Проверить уведомление';

  @override
  String get syncTitle => 'Облачная синхронизация';

  @override
  String get syncSynced => 'Данные синхронизированы с Firestore';

  @override
  String get syncSyncing => 'Синхронизация…';

  @override
  String get syncError =>
      'Нет связи с сервером — изменения сохранены и отправятся позже';

  @override
  String get syncLocalOnly => 'Только на устройстве';

  @override
  String get pushToken => 'Токен устройства (FCM)';

  @override
  String get pushTokenMissing => 'Ещё не получен';

  @override
  String get copy => 'Копировать';

  @override
  String get copied => 'Скопировано';

  @override
  String distanceMeters(int count) {
    return '$count м';
  }

  @override
  String distanceKm(String km) {
    return '$km км';
  }

  @override
  String get editPlace => 'Место';

  @override
  String get locationAllow => 'Разрешить';

  @override
  String get locationDenied =>
      'Нет доступа к геопозиции. Карта работает, но без вашего местоположения.';

  @override
  String get locationDeniedForever =>
      'Доступ к геопозиции запрещён. Включите его в настройках приложения.';

  @override
  String get locationEnable => 'Включить';

  @override
  String get locationFailed => 'Не удалось определить местоположение';

  @override
  String get locationOpenSettings => 'Настройки';

  @override
  String get locationServiceDisabled => 'Геолокация на телефоне выключена';

  @override
  String get myLocation => 'Моё местоположение';

  @override
  String nearbyTitle(String place) {
    return 'Вы рядом: $place';
  }

  @override
  String nearbyHabits(String habits) {
    return 'Не забудьте: $habits';
  }

  @override
  String get placeDeleteBody => 'Привычки останутся, но без привязки к месту.';

  @override
  String placeDistanceFromYou(String distance) {
    return '$distance от вас';
  }

  @override
  String get placeEdit => 'Изменить место';

  @override
  String get placeHabits => 'Привычки в этом месте';

  @override
  String get placeKindGym => 'Спортзал';

  @override
  String get placeKindLibrary => 'Библиотека';

  @override
  String get placeKindStudy => 'Учёба';

  @override
  String get placeKindPark => 'Парк';

  @override
  String get placeKindHome => 'Дом';

  @override
  String get placeKindOther => 'Другое';

  @override
  String get placeNameHint => 'Например: Спортзал у дома';

  @override
  String get placeNew => 'Новое место';

  @override
  String get placeNoHabits =>
      'Пока ни одна привычка не привязана. Выберите это место в настройках привычки.';

  @override
  String get placeNone => 'Без места';

  @override
  String get placeNotSelected => 'Не выбрано';

  @override
  String get placePickTitle => 'Выберите место';

  @override
  String placeRadius(int meters) {
    return 'Радиус $meters м';
  }

  @override
  String get placesEmpty => 'Мест пока нет';

  @override
  String get placesHint => 'Долгое нажатие на карте — добавить место';

  @override
  String get placesTitle => 'Места на карте';

  @override
  String historyTitle(String title) {
    return 'История: $title';
  }

  @override
  String get historyEmpty => 'Отметок пока нет';

  @override
  String get historyAll => 'Вся история отметок';

  @override
  String get deviceTitle => 'Устройство и датчики';

  @override
  String get deviceAndroidOnly => 'Доступно на Android-телефоне';

  @override
  String get deviceBattery => 'Заряд батареи';

  @override
  String get deviceModel => 'Устройство';

  @override
  String get deviceSteps => 'Шаги сегодня';

  @override
  String get deviceStepsHint =>
      'Числовые привычки с включённым «Шагомером» заполняются автоматически.';

  @override
  String get deviceStepsEnable => 'Включить шагомер';

  @override
  String get deviceStepsDenied =>
      'Нет датчика шагов или разрешения «Физическая активность»';

  @override
  String get deviceScreenTime => 'Время экрана сегодня';

  @override
  String deviceScreenTimeValue(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String get deviceScreenTimeNoAccess =>
      'Нужен доступ «Статистика использования»';

  @override
  String get deviceChannelHint =>
      'Заряд, модель, время экрана и шагомер приходят из собственного Platform Channel на Kotlin (MethodChannel и EventChannel).';

  @override
  String get editAutoSteps => 'Шагомер';

  @override
  String get editAutoStepsHint => 'Значение за день — шаги с датчика телефона';

  @override
  String get editAutoScreenTime => 'По времени экрана';

  @override
  String get editAutoScreenTimeHint =>
      'Больше лимита за день — автоматически ✘';

  @override
  String get editScreenLimit => 'Лимит времени экрана в день';

  @override
  String get minutesUnit => 'мин';

  @override
  String get photoAdd => 'Добавить фото';

  @override
  String get photoAdded => 'Фото сохранено в фотодневник';

  @override
  String get photoCamera => 'Сделать фото';

  @override
  String get photoGallery => 'Выбрать из галереи';

  @override
  String get photoDiary => 'Фотодневник';

  @override
  String photoDiaryTitle(String title) {
    return 'Фотодневник: $title';
  }

  @override
  String get photoEmpty => 'Фото пока нет';

  @override
  String get photoEmptyHint =>
      'Подтвердите выполнение фото — оно появится здесь';

  @override
  String get photoProof => 'Фото-подтверждение';

  @override
  String get crashTestReport => 'Отправить тестовый отчёт Crashlytics';

  @override
  String get crashTestReportHint =>
      'Нефатальная ошибка — приложение продолжит работу';

  @override
  String get crashSent => 'Отчёт отправлен — проверьте консоль Firebase';

  @override
  String get crashTestCrash => 'Тестовый сбой';

  @override
  String get crashTestCrashHint =>
      'Приложение закроется. Отчёт появится в Crashlytics после следующего запуска.';
}
