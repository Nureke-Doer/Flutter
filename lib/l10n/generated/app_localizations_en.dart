// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Habit & Study Tracker';

  @override
  String get navToday => 'Today';

  @override
  String get navStatistics => 'Statistics';

  @override
  String get todayTitle => 'Today';

  @override
  String todayProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get todayAllDone => 'All habits for today are done! 🎉';

  @override
  String get todayKeepGoing => 'Keep going — you\'re on the right track!';

  @override
  String get todayEmpty => 'Nothing planned for today';

  @override
  String get todayEmptyHint => 'Tap “Add” to create your first habit';

  @override
  String get addHabit => 'Add';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
      zero: 'no streak',
    );
    return '$_temp0';
  }

  @override
  String get detailCurrentStreak => 'Current streak';

  @override
  String get detailBestStreak => 'Best streak';

  @override
  String get detailCompletion => 'Last 30 days';

  @override
  String get detailCalendar => 'Calendar (tap a day to change it)';

  @override
  String get detailSchedule => 'Schedule';

  @override
  String get detailReminder => 'Reminder';

  @override
  String get detailNoReminder => 'No reminder';

  @override
  String get detailEveryDay => 'Every day';

  @override
  String get detailDescription => 'Description';

  @override
  String get detailTarget => 'Daily target';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String deleteConfirmTitle(String title) {
    return 'Delete “$title”?';
  }

  @override
  String get deleteConfirmBody => 'Its history will be deleted too.';

  @override
  String get editNewTitle => 'New habit';

  @override
  String get editEditTitle => 'Edit goal';

  @override
  String get editFieldTitle => 'Title';

  @override
  String get editFieldTitleHint => 'For example: 30 minutes of English';

  @override
  String get editFieldTitleError => 'Enter a title';

  @override
  String get editFieldDescription => 'Description (optional)';

  @override
  String get editType => 'Type';

  @override
  String get editIcon => 'Icon';

  @override
  String get editColor => 'Color';

  @override
  String get editDays => 'Days of week';

  @override
  String get editDaysError => 'Select at least one day';

  @override
  String get editReminder => 'Reminder';

  @override
  String get editReminderOff => 'Off';

  @override
  String get save => 'Save';

  @override
  String get savedMessage => 'Saved';

  @override
  String get statsTitle => 'Statistics';

  @override
  String get statsWeekRate => 'Completion, last 7 days';

  @override
  String get statsCompletedTotal => 'Days done';

  @override
  String get statsActiveHabits => 'Active habits';

  @override
  String get statsLast7Days => 'Last 7 days';

  @override
  String get statsTopStreaks => 'Top streaks';

  @override
  String get statsEmpty => 'Add habits to see statistics';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsAbout => 'About';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get detailMarkToday => 'Mark today';

  @override
  String get detailDoneToday => 'Done today';

  @override
  String get deletedMessage => 'Habit deleted';

  @override
  String get undo => 'Undo';

  @override
  String get errorLoading => 'Failed to load data';

  @override
  String get retry => 'Retry';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'English';

  @override
  String get materialsTitle => 'Study materials';

  @override
  String get materialsSearchHint => 'Search books: topic, author, subject…';

  @override
  String get materialsIntro => 'Find books and textbooks for your goals';

  @override
  String get materialsSuggestions => 'Popular topics';

  @override
  String materialsEmpty(String query) {
    return 'Nothing found for “$query”';
  }

  @override
  String get materialsEmptyHint => 'Try a different query';

  @override
  String get materialsLoadMoreError => 'Failed to load more';

  @override
  String materialsFound(int count) {
    return 'Found: $count';
  }

  @override
  String get bookAuthors => 'Authors';

  @override
  String get bookYear => 'First published';

  @override
  String get bookPages => 'Pages';

  @override
  String get bookEditions => 'Editions';

  @override
  String get bookSubjects => 'Subjects';

  @override
  String get bookUnknownAuthor => 'Unknown author';

  @override
  String get bookOpenLibrary => 'Source: Open Library';

  @override
  String get findMaterials => 'Find materials';

  @override
  String get errorNetwork => 'No internet connection';

  @override
  String get errorTimeout => 'Server is not responding. Try later';

  @override
  String errorServer(String code) {
    return 'Server error ($code)';
  }

  @override
  String get errorParsing => 'Server returned invalid data';

  @override
  String get errorUnknown => 'Something went wrong';

  @override
  String get quoteOfDay => 'Quote of the day';

  @override
  String get materialsTabSearch => 'Search';

  @override
  String get materialsTabSaved => 'Saved';

  @override
  String get savedEmpty => 'Saved books will appear here';

  @override
  String get savedEmptyHint =>
      'Tap the bookmark on a book — it will be available offline';

  @override
  String get addToSaved => 'Save';

  @override
  String get removeFromSaved => 'Remove from saved';

  @override
  String offlineBanner(String date) {
    return 'Offline — showing results saved on $date';
  }

  @override
  String get recentSearches => 'Recent searches';

  @override
  String get clearHistory => 'Clear';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsClearCache => 'Clear cache';

  @override
  String get settingsClearCacheHint => 'Saved API responses and search history';

  @override
  String get cacheCleared => 'Cache cleared';

  @override
  String get settingsOfflineHint =>
      'Goals, settings and saved books are stored on the device and work offline';

  @override
  String get archive => 'Archive';

  @override
  String get unarchive => 'Restore from archive';

  @override
  String get archived => 'Habit archived — history is kept';

  @override
  String get unarchived => 'Habit restored from archive';

  @override
  String get archivedBadge => 'Archived';

  @override
  String get detailByMonth => 'By month';

  @override
  String get detailFailures => 'Missed';

  @override
  String get detailRelapses => 'Relapses';

  @override
  String get detailHeatmap => 'Heatmap (20 weeks)';

  @override
  String get detailNoTarget => 'No target — any number > 0 counts';

  @override
  String detailSum(String unit) {
    return 'Total $unit';
  }

  @override
  String get detailTotalDone => 'Days done';

  @override
  String get editCategory => 'Category';

  @override
  String get editSchedule => 'Schedule';

  @override
  String get editTarget => 'Daily target';

  @override
  String get editTargetError => 'Enter a number greater than 0';

  @override
  String get editUnit => 'Unit';

  @override
  String get editUnitHint => 'min, pages, reps';

  @override
  String get entryAmountLabel => 'Amount done';

  @override
  String get entryClear => 'Clear';

  @override
  String get entryDone => 'Done';

  @override
  String get entryFailed => 'Not done';

  @override
  String get entryHeld => 'Held on';

  @override
  String get entryRelapsed => 'Relapsed';

  @override
  String get entrySkipped => 'Skip (0)';

  @override
  String get entryEmpty => 'not marked';

  @override
  String get entryMoreValues => 'More values';

  @override
  String get entrySkipHint =>
      '“Skip” and an empty day neither break nor extend the streak. Only ✘ breaks it.';

  @override
  String entryTargetHint(String target) {
    return 'Target: $target';
  }

  @override
  String get kindPositive => 'Action';

  @override
  String get kindQuit => 'Quit';

  @override
  String get kindNumeric => 'Number';

  @override
  String get kindPositiveHint => 'Good action: ✔ — done, ✘ — not done.';

  @override
  String get kindQuitHint => 'Quitting a bad habit: ✔ — held on, ✘ — relapsed.';

  @override
  String get kindNumericHint =>
      'Numeric: reps, minutes, pages. Any number above 0 counts as done.';

  @override
  String get monthColumn => 'Month';

  @override
  String get sumColumn => 'Total';

  @override
  String get noCategory => 'No category';

  @override
  String get scheduleDaily => 'Every day';

  @override
  String get scheduleWeekdays => 'Weekdays';

  @override
  String get scheduleTimesPerWeek => 'N per week';

  @override
  String timesPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times a week',
      one: 'once a week',
    );
    return '$_temp0';
  }

  @override
  String weekProgress(int done, int total) {
    return '$done of $total this week';
  }

  @override
  String get authEmail => 'Email';

  @override
  String get authEnterEmail => 'Enter your email to reset the password';

  @override
  String get authErrorCancelled => 'Sign-in cancelled';

  @override
  String get authErrorEmailInUse => 'This email is already registered';

  @override
  String get authErrorInvalidEmail => 'Invalid email';

  @override
  String get authErrorTooManyRequests => 'Too many attempts. Try again later';

  @override
  String get authErrorUnavailable =>
      'Account sign-in is unavailable: Firebase is not configured';

  @override
  String get authErrorWeakPassword => 'Password must be at least 6 characters';

  @override
  String get authErrorWrongCredentials => 'Wrong email or password';

  @override
  String get authFirebaseNotConfigured =>
      'Email and Google sign-in become available after connecting a Firebase project (README → week 8). For now you can use the app without an account.';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authGoogle => 'Sign in with Google';

  @override
  String get authGuest => 'Continue without an account';

  @override
  String get authGuestHint => 'Data is stored only on this device';

  @override
  String get authGuestName => 'Guest';

  @override
  String get authLeaveGuest => 'Leave guest mode';

  @override
  String get authName => 'Name';

  @override
  String get authOr => 'or';

  @override
  String get authPassword => 'Password';

  @override
  String get authRegister => 'Sign up';

  @override
  String get authResetSent => 'Password reset email sent';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authSignOut => 'Sign out';

  @override
  String get authSignOutBody => 'Your habits stay on this device.';

  @override
  String get authSignOutConfirm => 'Sign out?';

  @override
  String get authSubtitle => 'Habits and study goals in one place';

  @override
  String get categoriesEmpty => 'No categories yet';

  @override
  String get categoriesHint => 'Drag a category by its handle to reorder';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoryAdd => 'New category';

  @override
  String get categoryDeleteBody =>
      'Habits won\'t be deleted — they move to “No category”.';

  @override
  String get goalAdd => 'New goal';

  @override
  String get goalAddProgress => 'Add progress manually';

  @override
  String get goalBook => 'Book';

  @override
  String get goalBookHint =>
      'Save a book in Study materials to link it to a goal';

  @override
  String get goalCompleted => 'Goal reached! 🎉';

  @override
  String goalDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '$count day left',
      zero: 'due today',
    );
    return '$_temp0';
  }

  @override
  String get goalDaysLeftLabel => 'Days left';

  @override
  String goalDeadline(String date) {
    return 'by $date';
  }

  @override
  String get goalDeadlineLabel => 'Deadline';

  @override
  String get goalEdit => 'Edit goal';

  @override
  String get goalLinkedHabits => 'Linked habits';

  @override
  String get goalLinkedHint =>
      'Progress is automatic: numeric habits add their amounts, others add 1 per ✔.';

  @override
  String get goalManualProgress => 'Added manually';

  @override
  String get goalNew => 'New study goal';

  @override
  String get goalNoBook => 'No book';

  @override
  String get goalNoLinkedHabits => 'None — progress is manual only';

  @override
  String get goalOverdue => 'Deadline passed';

  @override
  String goalPerDay(String amount) {
    return '$amount a day needed';
  }

  @override
  String goalRemaining(String unit) {
    return 'Remaining $unit';
  }

  @override
  String get goalTarget => 'Target';

  @override
  String get goalTitleHint => 'E.g. Read 300 pages';

  @override
  String get goalsEmpty => 'No study goals yet';

  @override
  String get goalsEmptyHint =>
      'Create a goal with a deadline and link habits to it';

  @override
  String get goalsTitle => 'Study goals';

  @override
  String habitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habits',
      one: '$count habit',
      zero: 'no habits',
    );
    return '$_temp0';
  }

  @override
  String get habitsEmpty => 'No habits yet';

  @override
  String get navGoals => 'Goals';

  @override
  String get navHabits => 'Habits';

  @override
  String get navProfile => 'Profile';

  @override
  String get notFound => 'Page not found';

  @override
  String get selectHabitHint => 'Select a habit on the left';

  @override
  String get settingsGamification => 'Enable gamification';

  @override
  String get settingsGamificationHint =>
      'Your own metrics (e.g. Power and Money) that grow with completed habits';

  @override
  String showArchived(int count) {
    return 'Archive ($count)';
  }

  @override
  String get habitMetricRules => 'Effect on metrics';

  @override
  String get habitMetricRulesEmpty =>
      'No metrics yet. Create them in Profile → Metrics.';

  @override
  String get metricAdd => 'New metric';

  @override
  String get metricColContribution => 'Points';

  @override
  String get metricColGain => 'Gain';

  @override
  String get metricColLoss => 'Loss';

  @override
  String get metricDeleteBody =>
      'Links to habits will be removed too. Habit marks are kept.';

  @override
  String get metricHistory => 'Daily history';

  @override
  String get metricHistoryEmpty => 'No marks of linked habits yet';

  @override
  String metricLimits(String gain, String loss) {
    return 'per day +$gain / −$loss';
  }

  @override
  String metricLinkedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habits',
      one: '$count habit',
      zero: 'no links',
    );
    return '$_temp0';
  }

  @override
  String get metricLinkedHabits => 'Linked habits';

  @override
  String get metricLossHint =>
      'Tip: losing should be easier than gaining. Give bad habits the biggest penalties.';

  @override
  String get metricMaxGain => 'Max gain per day';

  @override
  String get metricMaxLoss => 'Max loss per day';

  @override
  String get metricMode => 'Scoring mode';

  @override
  String get metricModeProportional => 'Proportional';

  @override
  String get metricModeAbsolute => 'Absolute';

  @override
  String get metricModeProportionalHint =>
      'Gain = limit × (day points / max possible points). Do everything — get the full limit.';

  @override
  String get metricModeAbsoluteHint =>
      'Gain = MIN(limit, sum of rewards). Rewards and penalties are fixed amounts.';

  @override
  String get metricNoLinkedHabits =>
      'No habit affects this metric yet. Link one in the habit settings.';

  @override
  String get metricPenalty => 'Penalty for ✘';

  @override
  String get metricReward => 'Reward for ✔';

  @override
  String get metricPresets => 'Presets (optional)';

  @override
  String get metricPresetPower => 'Power: +1% / −50% a day';

  @override
  String get metricPresetMoney => 'Money: +300,000 / −1,000,000 KZT';

  @override
  String metricStart(String value) {
    return 'start $value';
  }

  @override
  String get metricStartLabel => 'Start value';

  @override
  String get metricUnit => 'Unit / currency';

  @override
  String get metricsEmpty => 'No metrics yet';

  @override
  String get metricsEmptyHint =>
      'Create your own metric or use the Power / Money preset';

  @override
  String get metricsTitle => 'Metrics';

  @override
  String habitMetricsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count metrics',
      one: '$count metric',
      zero: 'affects no metrics',
    );
    return '$_temp0';
  }

  @override
  String get reminderHabitBody => 'Time to check off your habit ✔';

  @override
  String get reminderSummaryTitle => 'Daily summary';

  @override
  String get reminderSummaryBody =>
      'Mark today\'s habits to keep your streak 🔥';

  @override
  String get reminderTestTitle => 'Notifications work';

  @override
  String get reminderTestBody => 'This is how habit reminders will look';

  @override
  String get settingsDailySummary => 'Daily summary';

  @override
  String get settingsDailySummaryOff => 'Off';

  @override
  String get settingsRemindersHint =>
      'Each habit has its own reminder time in its settings. Reminders work offline.';

  @override
  String get settingsTestNotification => 'Send a test notification';

  @override
  String get syncTitle => 'Cloud sync';

  @override
  String get syncSynced => 'Data is synced with Firestore';

  @override
  String get syncSyncing => 'Syncing…';

  @override
  String get syncError =>
      'Server unreachable — changes are saved and will be sent later';

  @override
  String get syncLocalOnly => 'On this device only';

  @override
  String get pushToken => 'Device token (FCM)';

  @override
  String get pushTokenMissing => 'Not received yet';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String distanceMeters(int count) {
    return '$count m';
  }

  @override
  String distanceKm(String km) {
    return '$km km';
  }

  @override
  String get editPlace => 'Place';

  @override
  String get locationAllow => 'Allow';

  @override
  String get locationDenied =>
      'No location access. The map works, but without your position.';

  @override
  String get locationDeniedForever =>
      'Location access is blocked. Enable it in the app settings.';

  @override
  String get locationEnable => 'Turn on';

  @override
  String get locationFailed => 'Couldn\'t get your location';

  @override
  String get locationOpenSettings => 'Settings';

  @override
  String get locationServiceDisabled => 'Location services are off';

  @override
  String get myLocation => 'My location';

  @override
  String nearbyTitle(String place) {
    return 'You\'re near $place';
  }

  @override
  String nearbyHabits(String habits) {
    return 'Don\'t forget: $habits';
  }

  @override
  String get placeDeleteBody => 'Habits stay, but without a place.';

  @override
  String placeDistanceFromYou(String distance) {
    return '$distance from you';
  }

  @override
  String get placeEdit => 'Edit place';

  @override
  String get placeHabits => 'Habits at this place';

  @override
  String get placeKindGym => 'Gym';

  @override
  String get placeKindLibrary => 'Library';

  @override
  String get placeKindStudy => 'Study';

  @override
  String get placeKindPark => 'Park';

  @override
  String get placeKindHome => 'Home';

  @override
  String get placeKindOther => 'Other';

  @override
  String get placeNameHint => 'E.g. Gym near home';

  @override
  String get placeNew => 'New place';

  @override
  String get placeNoHabits =>
      'No habits yet. Choose this place in a habit\'s settings.';

  @override
  String get placeNone => 'No place';

  @override
  String get placeNotSelected => 'Not selected';

  @override
  String get placePickTitle => 'Choose a place';

  @override
  String placeRadius(int meters) {
    return 'Radius $meters m';
  }

  @override
  String get placesEmpty => 'No places yet';

  @override
  String get placesHint => 'Long-press the map to add a place';

  @override
  String get placesTitle => 'Places on the map';

  @override
  String historyTitle(String title) {
    return 'History: $title';
  }

  @override
  String get historyEmpty => 'No marks yet';

  @override
  String get historyAll => 'Full history';

  @override
  String get deviceTitle => 'Device & sensors';

  @override
  String get deviceAndroidOnly => 'Available on an Android phone';

  @override
  String get deviceBattery => 'Battery level';

  @override
  String get deviceModel => 'Device';

  @override
  String get deviceSteps => 'Steps today';

  @override
  String get deviceStepsHint =>
      'Numeric habits with “Step counter” enabled are filled in automatically.';

  @override
  String get deviceStepsEnable => 'Turn on step counter';

  @override
  String get deviceStepsDenied =>
      'No step sensor or no “Physical activity” permission';

  @override
  String get deviceScreenTime => 'Screen time today';

  @override
  String deviceScreenTimeValue(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get deviceScreenTimeNoAccess =>
      '“Usage access” permission is required';

  @override
  String get deviceChannelHint =>
      'Battery, model, screen time and steps come from a custom Kotlin Platform Channel (MethodChannel and EventChannel).';

  @override
  String get editAutoSteps => 'Step counter';

  @override
  String get editAutoStepsHint =>
      'The daily value is taken from the phone\'s step sensor';

  @override
  String get editAutoScreenTime => 'By screen time';

  @override
  String get editAutoScreenTimeHint => 'Over the daily limit — automatically ✘';

  @override
  String get editScreenLimit => 'Daily screen time limit';

  @override
  String get minutesUnit => 'min';

  @override
  String get photoAdd => 'Add photo';

  @override
  String get photoAdded => 'Photo saved to the diary';

  @override
  String get photoCamera => 'Take a photo';

  @override
  String get photoGallery => 'Choose from gallery';

  @override
  String get photoDiary => 'Photo diary';

  @override
  String photoDiaryTitle(String title) {
    return 'Photo diary: $title';
  }

  @override
  String get photoEmpty => 'No photos yet';

  @override
  String get photoEmptyHint =>
      'Confirm a day with a photo and it will appear here';

  @override
  String get photoProof => 'Photo proof';

  @override
  String get crashTestReport => 'Send a test Crashlytics report';

  @override
  String get crashTestReportHint => 'A non-fatal error — the app keeps running';

  @override
  String get crashSent => 'Report sent — check the Firebase console';

  @override
  String get crashTestCrash => 'Test crash';

  @override
  String get crashTestCrashHint =>
      'The app will close. The report appears in Crashlytics after the next launch.';
}
