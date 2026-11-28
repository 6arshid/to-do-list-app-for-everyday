// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navToday => 'Today';

  @override
  String get navUpcoming => 'Upcoming';

  @override
  String get navInbox => 'Inbox';

  @override
  String get navLists => 'Lists';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navHabits => 'Habits';

  @override
  String get navFocus => 'Focus';

  @override
  String get navStatistics => 'Statistics';

  @override
  String get navCountdowns => 'Countdowns';

  @override
  String get navMatrix => 'Matrix';

  @override
  String get navSearch => 'Search';

  @override
  String get navTags => 'Tags';

  @override
  String get navFilters => 'Filters';

  @override
  String get settings => 'Settings';

  @override
  String get addTaskHint => 'Add a task';

  @override
  String get overdue => 'Overdue';

  @override
  String get planMyDay => 'Plan my day';

  @override
  String get taskCompleted => 'Task completed';

  @override
  String get undo => 'Undo';

  @override
  String get emptyToday => 'Nothing left for today.';

  @override
  String get emptyInbox =>
      'Your inbox is empty. Write down whatever is on your mind.';

  @override
  String get deletedInfo =>
      'Deleted. You can restore it from Trash for 30 days.';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionClose => 'Close';

  @override
  String get actionBack => 'Back';

  @override
  String get actionMore => 'More';

  @override
  String get actionDone => 'Done';

  @override
  String get actionSkip => 'Skip';

  @override
  String get actionNext => 'Next';

  @override
  String jalaliMonth(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'm1': 'Farvardin',
      'm2': 'Ordibehesht',
      'm3': 'Khordad',
      'm4': 'Tir',
      'm5': 'Mordad',
      'm6': 'Shahrivar',
      'm7': 'Mehr',
      'm8': 'Aban',
      'm9': 'Azar',
      'm10': 'Dey',
      'm11': 'Bahman',
      'm12': 'Esfand',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get dayToday => 'Today';

  @override
  String get dayTomorrow => 'Tomorrow';

  @override
  String get dayYesterday => 'Yesterday';

  @override
  String weekNumber(int week) {
    return 'Week $week';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHours(int hours) {
    return '$hours h';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'Same as device';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePersian => 'فارسی';

  @override
  String get languageDanish => 'Dansk';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'Same as device';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsTrueBlack => 'True black in dark theme';

  @override
  String get settingsAccent => 'Accent colour';

  @override
  String get colorFiroozeh => 'Turquoise';

  @override
  String get colorLapis => 'Lapis';

  @override
  String get colorPomegranate => 'Pomegranate';

  @override
  String get colorSaffron => 'Saffron';

  @override
  String get colorPistachio => 'Pistachio';

  @override
  String get colorPlum => 'Plum';

  @override
  String get colorRose => 'Rose';

  @override
  String get colorSumac => 'Sumac';

  @override
  String get colorSky => 'Sky';

  @override
  String get colorOlive => 'Olive';

  @override
  String get colorSlate => 'Slate';

  @override
  String get colorInk => 'Ink';

  @override
  String get settingsTextSize => 'Text size';

  @override
  String get settingsDensity => 'Density';

  @override
  String get densityComfortable => 'Comfortable';

  @override
  String get densityCompact => 'Compact';

  @override
  String get settingsPrimaryCalendar => 'Calendar';

  @override
  String get calendarGregorian => 'Gregorian';

  @override
  String get calendarJalali => 'Persian (Jalali)';

  @override
  String get settingsSecondaryCalendar => 'Show the other calendar\'s date';

  @override
  String get settingsFirstDay => 'Week starts on';

  @override
  String get optionAutomatic => 'Automatic';

  @override
  String get settingsTimeFormat => 'Time format';

  @override
  String get timeFormat12 => '12-hour';

  @override
  String get timeFormat24 => '24-hour';

  @override
  String get settingsDigits => 'Digits';

  @override
  String get digitsPersian => 'Persian (۱۲۳)';

  @override
  String get digitsLatin => 'Latin (123)';

  @override
  String get settingsWeekNumbers => 'Show week numbers';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String aboutMadeBy(String developer) {
    return 'Made by $developer';
  }

  @override
  String get aboutPrivacy => 'Everything you write stays on this device.';

  @override
  String get aboutLicences => 'Open-source licences';

  @override
  String aboutCopyright(String year, String developer) {
    return '© $year $developer. All rights reserved.';
  }

  @override
  String get aboutSendEmail => 'Send an email';

  @override
  String get aboutOpenWebsite => 'Open the website';

  @override
  String get linkCopiedInstead =>
      'No app could open this, so the address was copied.';
}
