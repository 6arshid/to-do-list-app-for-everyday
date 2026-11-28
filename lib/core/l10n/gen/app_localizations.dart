import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_da.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('da'),
    Locale('en'),
    Locale('fa'),
  ];

  /// Navigation label and title of the home screen that shows today's tasks.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// Navigation label for the agenda of coming days.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get navUpcoming;

  /// Name of the built-in list where new tasks land.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get navInbox;

  /// Navigation label and section header for the user's lists.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get navLists;

  /// Navigation label for the calendar view.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// Navigation label for the habit tracker.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get navHabits;

  /// Navigation label for the focus timer.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get navFocus;

  /// Navigation label for the statistics screen.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get navStatistics;

  /// Navigation label for the countdowns screen (birthdays, deadlines).
  ///
  /// In en, this message translates to:
  /// **'Countdowns'**
  String get navCountdowns;

  /// Navigation label for the Eisenhower matrix view (urgent/important).
  ///
  /// In en, this message translates to:
  /// **'Matrix'**
  String get navMatrix;

  /// Navigation label, tooltip and field hint for global search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// Section header for tags in the navigation.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get navTags;

  /// Section header for saved filters in the navigation.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get navFilters;

  /// Navigation label and title of the settings screen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Placeholder in the quick-add field and label of the add button.
  ///
  /// In en, this message translates to:
  /// **'Add a task'**
  String get addTaskHint;

  /// Group header for tasks whose planned date has passed.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// Button that starts the daily planning ritual.
  ///
  /// In en, this message translates to:
  /// **'Plan my day'**
  String get planMyDay;

  /// Snackbar shown after completing a task.
  ///
  /// In en, this message translates to:
  /// **'Task completed'**
  String get taskCompleted;

  /// Action that reverts the last change.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// Shown on Today when there are no open tasks.
  ///
  /// In en, this message translates to:
  /// **'Nothing left for today.'**
  String get emptyToday;

  /// Shown in the Inbox when it has no tasks.
  ///
  /// In en, this message translates to:
  /// **'Your inbox is empty. Write down whatever is on your mind.'**
  String get emptyInbox;

  /// Snackbar after deleting a task.
  ///
  /// In en, this message translates to:
  /// **'Deleted. You can restore it from Trash for 30 days.'**
  String get deletedInfo;

  /// Button that dismisses a dialog without changing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// Button or tooltip that closes a pane, sheet or dialog.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// Tooltip of the back button.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// Tooltip of an overflow menu button.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get actionMore;

  /// Button that confirms and closes a picker or dialog.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// Button that skips onboarding or a step.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get actionSkip;

  /// Button that moves to the next step.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get actionNext;

  /// Name of a month of the Persian (Jalali) calendar. The month is passed as m1 to m12.
  ///
  /// In en, this message translates to:
  /// **'{month, select, m1{Farvardin} m2{Ordibehesht} m3{Khordad} m4{Tir} m5{Mordad} m6{Shahrivar} m7{Mehr} m8{Aban} m9{Azar} m10{Dey} m11{Bahman} m12{Esfand} other{}}'**
  String jalaliMonth(String month);

  /// Relative date label for the current day.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dayToday;

  /// Relative date label for the next day.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dayTomorrow;

  /// Relative date label for the previous day.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dayYesterday;

  /// ISO week number label, for example in the calendar.
  ///
  /// In en, this message translates to:
  /// **'Week {week}'**
  String weekNumber(int week);

  /// A short duration in minutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// A short duration in whole hours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String durationHours(int hours);

  /// A short duration in hours and minutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(int hours, int minutes);

  /// Settings section: language, calendar, defaults.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneral;

  /// Settings section: theme, colours, text size.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// Settings entry and title of the About screen.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// Setting: interface language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Language option: follow the device language.
  ///
  /// In en, this message translates to:
  /// **'Same as device'**
  String get languageSystem;

  /// Name of the English language, always written in English.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Name of the Persian language, always written in Persian. Do not translate.
  ///
  /// In en, this message translates to:
  /// **'فارسی'**
  String get languagePersian;

  /// Name of the Danish language, always written in Danish. Do not translate.
  ///
  /// In en, this message translates to:
  /// **'Dansk'**
  String get languageDanish;

  /// Setting: light or dark appearance.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// Theme option: follow the device setting.
  ///
  /// In en, this message translates to:
  /// **'Same as device'**
  String get themeSystem;

  /// Theme option: light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Theme option: dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Switch: use a pure black background in the dark theme.
  ///
  /// In en, this message translates to:
  /// **'True black in dark theme'**
  String get settingsTrueBlack;

  /// Setting: the accent colour of the interface.
  ///
  /// In en, this message translates to:
  /// **'Accent colour'**
  String get settingsAccent;

  /// Colour name: Persian turquoise (firoozeh), the default accent.
  ///
  /// In en, this message translates to:
  /// **'Turquoise'**
  String get colorFiroozeh;

  /// Colour name: lapis lazuli blue.
  ///
  /// In en, this message translates to:
  /// **'Lapis'**
  String get colorLapis;

  /// Colour name: pomegranate red.
  ///
  /// In en, this message translates to:
  /// **'Pomegranate'**
  String get colorPomegranate;

  /// Colour name: saffron yellow.
  ///
  /// In en, this message translates to:
  /// **'Saffron'**
  String get colorSaffron;

  /// Colour name: pistachio green.
  ///
  /// In en, this message translates to:
  /// **'Pistachio'**
  String get colorPistachio;

  /// Colour name: plum purple.
  ///
  /// In en, this message translates to:
  /// **'Plum'**
  String get colorPlum;

  /// Colour name: rose pink.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get colorRose;

  /// Colour name: sumac, a deep red-brown.
  ///
  /// In en, this message translates to:
  /// **'Sumac'**
  String get colorSumac;

  /// Colour name: sky blue.
  ///
  /// In en, this message translates to:
  /// **'Sky'**
  String get colorSky;

  /// Colour name: olive green.
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get colorOlive;

  /// Colour name: slate grey.
  ///
  /// In en, this message translates to:
  /// **'Slate'**
  String get colorSlate;

  /// Colour name: ink, near black.
  ///
  /// In en, this message translates to:
  /// **'Ink'**
  String get colorInk;

  /// Setting: in-app text scale on top of the system text size.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get settingsTextSize;

  /// Desktop setting: how tightly rows are packed.
  ///
  /// In en, this message translates to:
  /// **'Density'**
  String get settingsDensity;

  /// Density option with taller rows.
  ///
  /// In en, this message translates to:
  /// **'Comfortable'**
  String get densityComfortable;

  /// Density option with shorter rows.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get densityCompact;

  /// Setting: which calendar dates are shown in.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get settingsPrimaryCalendar;

  /// Name of the Gregorian calendar.
  ///
  /// In en, this message translates to:
  /// **'Gregorian'**
  String get calendarGregorian;

  /// Name of the Persian solar (Jalali) calendar.
  ///
  /// In en, this message translates to:
  /// **'Persian (Jalali)'**
  String get calendarJalali;

  /// Switch: show the date in the second calendar in small type.
  ///
  /// In en, this message translates to:
  /// **'Show the other calendar\'s date'**
  String get settingsSecondaryCalendar;

  /// Setting: first day of the week.
  ///
  /// In en, this message translates to:
  /// **'Week starts on'**
  String get settingsFirstDay;

  /// Option that lets the app decide from the language and region.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get optionAutomatic;

  /// Setting: 12-hour or 24-hour clock.
  ///
  /// In en, this message translates to:
  /// **'Time format'**
  String get settingsTimeFormat;

  /// Time format option.
  ///
  /// In en, this message translates to:
  /// **'12-hour'**
  String get timeFormat12;

  /// Time format option.
  ///
  /// In en, this message translates to:
  /// **'24-hour'**
  String get timeFormat24;

  /// Persian-only setting: which digits numbers are written with.
  ///
  /// In en, this message translates to:
  /// **'Digits'**
  String get settingsDigits;

  /// Digits option: Persian numerals.
  ///
  /// In en, this message translates to:
  /// **'Persian (۱۲۳)'**
  String get digitsPersian;

  /// Digits option: Latin numerals.
  ///
  /// In en, this message translates to:
  /// **'Latin (123)'**
  String get digitsLatin;

  /// Switch: show ISO week numbers in calendars.
  ///
  /// In en, this message translates to:
  /// **'Show week numbers'**
  String get settingsWeekNumbers;

  /// App version line on the About screen.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// Credit line on the About screen. The developer name is 6arshid.
  ///
  /// In en, this message translates to:
  /// **'Made by {developer}'**
  String aboutMadeBy(String developer);

  /// One-sentence privacy statement on the About screen.
  ///
  /// In en, this message translates to:
  /// **'Everything you write stays on this device.'**
  String get aboutPrivacy;

  /// Entry that opens the list of open-source and font licences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get aboutLicences;

  /// Copyright line.
  ///
  /// In en, this message translates to:
  /// **'© {year} {developer}. All rights reserved.'**
  String aboutCopyright(String year, String developer);

  /// Tooltip for the developer's email address.
  ///
  /// In en, this message translates to:
  /// **'Send an email'**
  String get aboutSendEmail;

  /// Tooltip for the developer's website.
  ///
  /// In en, this message translates to:
  /// **'Open the website'**
  String get aboutOpenWebsite;

  /// Snackbar when an email or web link cannot be opened; the address is put on the clipboard.
  ///
  /// In en, this message translates to:
  /// **'No app could open this, so the address was copied.'**
  String get linkCopiedInstead;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['da', 'en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'da':
      return AppLocalizationsDa();
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
