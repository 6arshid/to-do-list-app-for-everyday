import '../../../core/l10n/calendar/calendar_system.dart';

enum LanguageSetting { system, en, fa, da }

enum ThemeSetting { system, light, dark }

enum FirstDaySetting { auto, saturday, sunday, monday }

enum TimeFormatSetting { auto, h12, h24 }

enum DigitsSetting { persian, latin }

enum AccentChoice { firoozeh, lapis, pomegranate, pistachio, plum, slate }

enum DensitySetting { comfortable, compact }

/// What a new task's date starts as when the context does not set one.
enum DefaultDateSetting { none, today, tomorrow }

/// Where a task goes once it is completed.
enum CompletedPlacement { group, hidden }

/// What a swipe on a task row does. [menu] reveals Schedule, Move and Delete
/// instead of running one action.
enum SwipeAction { none, complete, schedule, move, delete, menu }

/// Storage keys. Values are strings so one table holds every setting and
/// backups carry them without a schema change.
abstract final class SettingKeys {
  static const language = 'language';
  static const theme = 'theme';
  static const trueBlack = 'trueBlack';
  static const accent = 'accent';
  static const materialYou = 'materialYou';
  static const textScale = 'textScale';
  static const density = 'density';
  static const primaryCalendar = 'primaryCalendar';
  static const showSecondaryCalendar = 'showSecondaryCalendar';
  static const firstDayOfWeek = 'firstDayOfWeek';
  static const timeFormat = 'timeFormat';
  static const persianDigits = 'persianDigits';
  static const showWeekNumbers = 'showWeekNumbers';
  static const defaultListId = 'defaultListId';
  static const defaultDate = 'defaultDate';
  static const completedPlacement = 'completedPlacement';
  static const swipeStartToEnd = 'swipeStartToEnd';
  static const swipeEndToStart = 'swipeEndToStart';
  static const onboardingDone = 'onboardingDone';
  static const completeSubtasksAnswer = 'completeSubtasksAnswer';
  static const smartRecognition = 'smartRecognition';
  static const keepRecognisedText = 'keepRecognisedText';
  static const defaultReminderOffset = 'defaultReminderOffset';
  static const dailySummaryEnabled = 'dailySummaryEnabled';
  static const dailySummaryMinutes = 'dailySummaryMinutes';
  static const eveningReviewEnabled = 'eveningReviewEnabled';
  static const eveningReviewMinutes = 'eveningReviewMinutes';
  static const allDayReminderMinutes = 'allDayReminderMinutes';
  static const snoozeMinutes = 'snoozeMinutes';
  static const notificationsAsked = 'notificationsAsked';
  static const notificationSound = 'notificationSound';
  static const notificationVibration = 'notificationVibration';
  static const hiddenSmartLists = 'hiddenSmartLists';
  static const sidebarWidth = 'sidebarWidth';
  static const detailWidth = 'detailWidth';
  static const windowBounds = 'windowBounds';
  static const recentSearches = 'recentSearches';
  static const dayDoneCelebrated = 'dayDoneCelebrated';
  static const urgentWindowDays = 'urgentWindowDays';
  static const showHabitsOnToday = 'showHabitsOnToday';
  static const dailyGoal = 'dailyGoal';
  static const weeklyGoal = 'weeklyGoal';
  static const streakExcludedWeekdays = 'streakExcludedWeekdays';
  static const closeToTray = 'closeToTray';
  static const launchAtStartup = 'launchAtStartup';
  static const globalHotkey = 'globalHotkey';
  static const autoBackup = 'autoBackup';
  static const autoBackupFolder = 'autoBackupFolder';
  static const lastAutoBackup = 'lastAutoBackup';
  static const focusMinutes = 'focusMinutes';
  static const shortBreakMinutes = 'shortBreakMinutes';
  static const longBreakMinutes = 'longBreakMinutes';
  static const roundsBeforeLongBreak = 'roundsBeforeLongBreak';
  static const focusAutoStartBreaks = 'focusAutoStartBreaks';
  static const focusAutoStartFocus = 'focusAutoStartFocus';
  static const focusSound = 'focusSound';
  static const focusState = 'focusState';
  static const persistentReminderDefault = 'persistentReminderDefault';
  static const shoppingOverrides = 'shoppingOverrides';
}

/// An immutable snapshot of every setting, with typed accessors and defaults.
class AppSettings {
  const AppSettings([this._values = const {}]);

  final Map<String, String> _values;

  Map<String, String> get raw => _values;

  String? string(String key) => _values[key];

  bool boolean(String key, {required bool orElse}) {
    final v = _values[key];
    return v == null ? orElse : v == '1';
  }

  /// A tri-state flag: null means "automatic".
  bool? maybeBool(String key) {
    final v = _values[key];
    return v == null || v.isEmpty ? null : v == '1';
  }

  int integer(String key, {required int orElse}) =>
      int.tryParse(_values[key] ?? '') ?? orElse;

  double decimal(String key, {required double orElse}) =>
      double.tryParse(_values[key] ?? '') ?? orElse;

  T _enum<T extends Enum>(String key, List<T> values, T orElse) {
    final v = _values[key];
    for (final e in values) {
      if (e.name == v) return e;
    }
    return orElse;
  }

  AppSettings withValue(String key, String? value) {
    final next = Map<String, String>.of(_values);
    if (value == null) {
      next.remove(key);
    } else {
      next[key] = value;
    }
    return AppSettings(Map.unmodifiable(next));
  }

  // General
  LanguageSetting get language =>
      _enum(SettingKeys.language, LanguageSetting.values, LanguageSetting.system);

  /// Null means automatic: Jalali in Persian, Gregorian otherwise.
  CalendarKind? get primaryCalendar {
    final v = _values[SettingKeys.primaryCalendar];
    return v == null ? null : CalendarKind.parse(v);
  }

  bool get showSecondaryCalendar =>
      boolean(SettingKeys.showSecondaryCalendar, orElse: true);

  FirstDaySetting get firstDayOfWeek => _enum(
      SettingKeys.firstDayOfWeek, FirstDaySetting.values, FirstDaySetting.auto);

  TimeFormatSetting get timeFormat => _enum(
      SettingKeys.timeFormat, TimeFormatSetting.values, TimeFormatSetting.auto);

  DigitsSetting get persianDigits => _enum(
      SettingKeys.persianDigits, DigitsSetting.values, DigitsSetting.persian);

  /// Null means automatic: on in Danish, off elsewhere.
  bool? get showWeekNumbers => maybeBool(SettingKeys.showWeekNumbers);

  String? get defaultListId => string(SettingKeys.defaultListId);

  DefaultDateSetting get defaultDate => _enum(
      SettingKeys.defaultDate, DefaultDateSetting.values, DefaultDateSetting.none);

  CompletedPlacement get completedPlacement => _enum(
      SettingKeys.completedPlacement,
      CompletedPlacement.values,
      CompletedPlacement.group);

  SwipeAction get swipeStartToEnd => _enum(
      SettingKeys.swipeStartToEnd, SwipeAction.values, SwipeAction.complete);

  SwipeAction get swipeEndToStart => _enum(
      SettingKeys.swipeEndToStart, SwipeAction.values, SwipeAction.menu);

  bool get onboardingDone => boolean(SettingKeys.onboardingDone, orElse: false);

  /// The remembered answer to "complete open subtasks too?". Null: ask.
  bool? get completeSubtasksAnswer =>
      maybeBool(SettingKeys.completeSubtasksAnswer);

  // Appearance
  ThemeSetting get theme =>
      _enum(SettingKeys.theme, ThemeSetting.values, ThemeSetting.system);

  bool get trueBlack => boolean(SettingKeys.trueBlack, orElse: false);

  AccentChoice get accent =>
      _enum(SettingKeys.accent, AccentChoice.values, AccentChoice.firoozeh);

  bool get materialYou => boolean(SettingKeys.materialYou, orElse: false);

  double get textScale =>
      decimal(SettingKeys.textScale, orElse: 1.0).clamp(0.85, 1.5);

  DensitySetting get density => _enum(
      SettingKeys.density, DensitySetting.values, DensitySetting.comfortable);

  // Quick add
  bool get smartRecognition =>
      boolean(SettingKeys.smartRecognition, orElse: true);

  bool get keepRecognisedText =>
      boolean(SettingKeys.keepRecognisedText, orElse: false);

  /// Minutes before the planned time for the automatic reminder. Null: none.
  int? get defaultReminderOffset {
    final v = _values[SettingKeys.defaultReminderOffset];
    if (v == null) return 0;
    if (v == 'none') return null;
    return int.tryParse(v) ?? 0;
  }

  // Notifications
  bool get dailySummaryEnabled =>
      boolean(SettingKeys.dailySummaryEnabled, orElse: true);

  int get dailySummaryMinutes =>
      integer(SettingKeys.dailySummaryMinutes, orElse: 8 * 60);

  bool get eveningReviewEnabled =>
      boolean(SettingKeys.eveningReviewEnabled, orElse: false);

  int get eveningReviewMinutes =>
      integer(SettingKeys.eveningReviewMinutes, orElse: 20 * 60);

  int get allDayReminderMinutes =>
      integer(SettingKeys.allDayReminderMinutes, orElse: 9 * 60);

  int get snoozeMinutes => integer(SettingKeys.snoozeMinutes, orElse: 10);

  bool get notificationSound =>
      boolean(SettingKeys.notificationSound, orElse: true);

  bool get notificationVibration =>
      boolean(SettingKeys.notificationVibration, orElse: true);

  bool get persistentReminderDefault =>
      boolean(SettingKeys.persistentReminderDefault, orElse: false);

  Set<String> get hiddenSmartLists =>
      (_values[SettingKeys.hiddenSmartLists] ?? '')
          .split(',')
          .where((s) => s.isNotEmpty)
          .toSet();

  // Layout memory
  double get sidebarWidth =>
      decimal(SettingKeys.sidebarWidth, orElse: 264).clamp(200, 420);

  double get detailWidth =>
      decimal(SettingKeys.detailWidth, orElse: 400).clamp(320, 640);

  // Views
  /// The day (`YYYY-MM-DD`) the Day Arc last celebrated a finished day; it
  /// celebrates at most once a day.
  String? get dayDoneCelebrated => string(SettingKeys.dayDoneCelebrated);

  int get urgentWindowDays => integer(SettingKeys.urgentWindowDays, orElse: 2);

  bool get showHabitsOnToday =>
      boolean(SettingKeys.showHabitsOnToday, orElse: true);

  int get dailyGoal => integer(SettingKeys.dailyGoal, orElse: 5);

  int get weeklyGoal => integer(SettingKeys.weeklyGoal, orElse: 25);

  /// ISO weekdays that do not count towards the streak.
  Set<int> get streakExcludedWeekdays =>
      (_values[SettingKeys.streakExcludedWeekdays] ?? '')
          .split(',')
          .map(int.tryParse)
          .whereType<int>()
          .toSet();

  // Windows
  /// Null until the user has answered the first-close question.
  bool? get closeToTray => maybeBool(SettingKeys.closeToTray);

  bool get launchAtStartup =>
      boolean(SettingKeys.launchAtStartup, orElse: false);

  String get globalHotkey =>
      string(SettingKeys.globalHotkey) ?? 'alt+shift+a';

  // Data
  bool get autoBackup => boolean(SettingKeys.autoBackup, orElse: true);

  String? get autoBackupFolder => string(SettingKeys.autoBackupFolder);

  // Focus
  int get focusMinutes => integer(SettingKeys.focusMinutes, orElse: 25);

  int get shortBreakMinutes =>
      integer(SettingKeys.shortBreakMinutes, orElse: 5);

  int get longBreakMinutes =>
      integer(SettingKeys.longBreakMinutes, orElse: 15);

  int get roundsBeforeLongBreak =>
      integer(SettingKeys.roundsBeforeLongBreak, orElse: 4);

  bool get focusAutoStartBreaks =>
      boolean(SettingKeys.focusAutoStartBreaks, orElse: false);

  bool get focusAutoStartFocus =>
      boolean(SettingKeys.focusAutoStartFocus, orElse: false);

  String get focusSound => string(SettingKeys.focusSound) ?? 'none';
}
