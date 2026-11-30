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

  /// Undo history label after adding one task.
  ///
  /// In en, this message translates to:
  /// **'Task added'**
  String get taskAdded;

  /// Snackbar after adding several tasks at once.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} task added} other{{count} tasks added}}'**
  String tasksAdded(int count);

  /// Snackbar after completing several tasks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} task completed} other{{count} tasks completed}}'**
  String tasksCompleted(int count);

  /// Snackbar after marking tasks as 'won't do' (dropped without completing).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Marked as won\'t do} other{{count} tasks marked as won\'t do}}'**
  String tasksMarkedWontDo(int count);

  /// Snackbar after reopening completed tasks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Task reopened} other{{count} tasks reopened}}'**
  String tasksReopened(int count);

  /// Snackbar after deleting several tasks.
  ///
  /// In en, this message translates to:
  /// **'{count} tasks deleted. You can restore them from Trash for 30 days.'**
  String tasksDeleted(int count);

  /// Snackbar after restoring tasks from Trash.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Task restored} other{{count} tasks restored}}'**
  String tasksRestored(int count);

  /// Snackbar after changing the priority of tasks.
  ///
  /// In en, this message translates to:
  /// **'Priority changed'**
  String get priorityChanged;

  /// Snackbar after changing the planned date of tasks.
  ///
  /// In en, this message translates to:
  /// **'Date changed'**
  String get dateChanged;

  /// Snackbar after removing the planned date of tasks.
  ///
  /// In en, this message translates to:
  /// **'Date removed'**
  String get dateCleared;

  /// Undo history label after pinning a task to the top.
  ///
  /// In en, this message translates to:
  /// **'Pinned to top'**
  String get taskPinned;

  /// Undo history label after unpinning a task.
  ///
  /// In en, this message translates to:
  /// **'Unpinned'**
  String get taskUnpinned;

  /// Generic undo history label for an edit to a task.
  ///
  /// In en, this message translates to:
  /// **'Task changed'**
  String get taskChanged;

  /// Snackbar after changing the tags of tasks.
  ///
  /// In en, this message translates to:
  /// **'Tags changed'**
  String get tagsChanged;

  /// Snackbar after moving tasks to another list.
  ///
  /// In en, this message translates to:
  /// **'Moved to {list}'**
  String movedToList(String list);

  /// Undo history label after reordering or re-nesting a task.
  ///
  /// In en, this message translates to:
  /// **'Task moved'**
  String get taskMoved;

  /// Snackbar when Undo is pressed and there is nothing to undo.
  ///
  /// In en, this message translates to:
  /// **'Nothing to undo.'**
  String get nothingToUndo;

  /// Button that adds or creates the thing being edited.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// Button that saves a dialog's changes.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// Action that deletes the selected thing. The confirmation uses 'Deleted'.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// Action that brings a deleted task back from Trash.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get actionRestore;

  /// Action that removes a task from Trash permanently.
  ///
  /// In en, this message translates to:
  /// **'Delete forever'**
  String get actionDeleteForever;

  /// Button that permanently deletes everything in Trash.
  ///
  /// In en, this message translates to:
  /// **'Empty Trash'**
  String get actionEmptyTrash;

  /// Action that marks a task as completed.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get actionComplete;

  /// Action that makes a completed task open again.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get actionReopen;

  /// Action that closes a task without completing it.
  ///
  /// In en, this message translates to:
  /// **'Won\'t do'**
  String get actionWontDo;

  /// Action that renames a list, folder, section or tag.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get actionRename;

  /// Action that opens something for editing.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// Action that makes a copy of a list or task.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get actionDuplicate;

  /// Action that hides a list without deleting it.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get actionArchive;

  /// Action that brings an archived list back.
  ///
  /// In en, this message translates to:
  /// **'Unarchive'**
  String get actionUnarchive;

  /// Action that moves tasks to another list.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get actionMove;

  /// Title of the list picker when moving tasks.
  ///
  /// In en, this message translates to:
  /// **'Move to'**
  String get actionMoveTo;

  /// Menu alternative to dragging: move the task one place up.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get actionMoveUp;

  /// Menu alternative to dragging: move the task one place down.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get actionMoveDown;

  /// Action that makes a task a subtask of the one above it.
  ///
  /// In en, this message translates to:
  /// **'Make subtask'**
  String get actionIndent;

  /// Action that moves a subtask one level up.
  ///
  /// In en, this message translates to:
  /// **'Move out one level'**
  String get actionOutdent;

  /// Action that keeps a task or list at the top.
  ///
  /// In en, this message translates to:
  /// **'Pin to top'**
  String get actionPin;

  /// Action that stops keeping a task or list at the top.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get actionUnpin;

  /// Action that starts selecting several tasks.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get actionSelect;

  /// Action that selects every task shown.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get actionSelectAll;

  /// Action that opens a task's details.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get actionOpen;

  /// Tooltip: hide the items under a header or parent task.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get actionCollapse;

  /// Tooltip: show the items under a header or parent task.
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get actionExpand;

  /// Title of the bulk action bar.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// Field label and menu title for a task's priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priorityLabel;

  /// Priority level.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// Priority level.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// Priority level.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// Priority level: no priority set.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get priorityNone;

  /// Screen reader phrase for a task's priority, inside a sentence describing the task.
  ///
  /// In en, this message translates to:
  /// **'{priority, select, high{high priority} medium{medium priority} low{low priority} other{}}'**
  String a11yPriority(String priority);

  /// Screen reader phrase for a task's state, inside a sentence describing the task.
  ///
  /// In en, this message translates to:
  /// **'{status, select, done{completed} wontDo{won\'t do} other{not completed}}'**
  String a11yStatus(String status);

  /// Screen reader phrase for subtask progress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} subtasks completed'**
  String a11ySubtasks(int done, int total);

  /// Screen reader word for a pinned task.
  ///
  /// In en, this message translates to:
  /// **'pinned'**
  String get a11yPinned;

  /// Screen reader word for a repeating task.
  ///
  /// In en, this message translates to:
  /// **'repeats'**
  String get a11yRepeats;

  /// Screen reader phrase for a task with a reminder.
  ///
  /// In en, this message translates to:
  /// **'has a reminder'**
  String get a11yHasReminder;

  /// Screen reader phrase for a task with notes.
  ///
  /// In en, this message translates to:
  /// **'has notes'**
  String get a11yHasNotes;

  /// Screen reader word for an overdue task.
  ///
  /// In en, this message translates to:
  /// **'overdue'**
  String get a11yOverdue;

  /// Screen reader word for a note item (a row without a checkbox).
  ///
  /// In en, this message translates to:
  /// **'note'**
  String get a11yNote;

  /// Placeholder of a task's title field.
  ///
  /// In en, this message translates to:
  /// **'Task name'**
  String get taskTitleHint;

  /// Section title for a task's notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesLabel;

  /// Placeholder of the notes field.
  ///
  /// In en, this message translates to:
  /// **'Add notes'**
  String get notesHint;

  /// Section title for a task's subtasks.
  ///
  /// In en, this message translates to:
  /// **'Subtasks'**
  String get subtasksLabel;

  /// Placeholder of the field that adds a subtask.
  ///
  /// In en, this message translates to:
  /// **'Add a subtask'**
  String get addSubtaskHint;

  /// Field label: the list a task belongs to.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get fieldList;

  /// Field label: a task's planned date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get fieldDate;

  /// Field label: a task's tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get fieldTags;

  /// Field label: the section of a list.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get fieldSection;

  /// Value shown when a task has no planned date; also a date picker choice and a group header.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get noDate;

  /// Choice for tasks that are in no section of a list.
  ///
  /// In en, this message translates to:
  /// **'No section'**
  String get noSection;

  /// Value shown when a task has no tags; also a group header.
  ///
  /// In en, this message translates to:
  /// **'No tags'**
  String get noTags;

  /// Shown in the detail pane when the task no longer exists.
  ///
  /// In en, this message translates to:
  /// **'This task is no longer here.'**
  String get taskNotFound;

  /// Snackbar when a task cannot be nested deeper.
  ///
  /// In en, this message translates to:
  /// **'Subtasks can nest four levels deep, no further.'**
  String get maxDepthReached;

  /// Small line in task details with the creation date.
  ///
  /// In en, this message translates to:
  /// **'Created {date}'**
  String createdOn(String date);

  /// Small line in task details with the completion date.
  ///
  /// In en, this message translates to:
  /// **'Completed {date}'**
  String completedOn(String date);

  /// Small line on a task in Trash with its deletion date.
  ///
  /// In en, this message translates to:
  /// **'Deleted {date}'**
  String deletedOn(String date);

  /// Action that turns a task into a note item without a checkbox.
  ///
  /// In en, this message translates to:
  /// **'Turn into a note'**
  String get convertToNote;

  /// Action that turns a note item back into a task.
  ///
  /// In en, this message translates to:
  /// **'Turn into a task'**
  String get convertToTask;

  /// Dialog title when completing a task that still has open subtasks.
  ///
  /// In en, this message translates to:
  /// **'Complete the open subtasks too?'**
  String get completeSubtasksTitle;

  /// Dialog text. The answer is remembered and can be changed in settings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} subtask is still open.} other{{count} subtasks are still open.}} Your answer is remembered; you can change it in Settings.'**
  String completeSubtasksBody(int count);

  /// Dialog button: complete the task and its subtasks.
  ///
  /// In en, this message translates to:
  /// **'Complete all'**
  String get completeSubtasksAll;

  /// Dialog button: complete only the parent task.
  ///
  /// In en, this message translates to:
  /// **'Only this task'**
  String get completeSubtasksOnlyThis;

  /// Header of the collapsed group of completed tasks; also a smart list name.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get groupCompleted;

  /// Group header and smart list: the coming seven days.
  ///
  /// In en, this message translates to:
  /// **'Next 7 days'**
  String get groupNextDays;

  /// Group header for tasks planned more than a week ahead.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get groupLater;

  /// Smart list with every open task.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get smartAll;

  /// Smart list of tasks closed without completing them.
  ///
  /// In en, this message translates to:
  /// **'Won\'t do'**
  String get smartWontDo;

  /// Smart list of deleted tasks.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get smartTrash;

  /// Menu title for choosing the sort order.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// Sort option: the order the user dragged tasks into.
  ///
  /// In en, this message translates to:
  /// **'My order'**
  String get sortManual;

  /// Sort option: by planned date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get sortDueDate;

  /// Sort option: by priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get sortPriority;

  /// Sort option: alphabetical by task name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortTitle;

  /// Sort option: newest first.
  ///
  /// In en, this message translates to:
  /// **'Date added'**
  String get sortCreated;

  /// Menu title for choosing how tasks are grouped.
  ///
  /// In en, this message translates to:
  /// **'Group by'**
  String get groupBy;

  /// Group option: no grouping.
  ///
  /// In en, this message translates to:
  /// **'Nothing'**
  String get groupNone;

  /// Group option: by section.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get groupSection;

  /// Group option: by tag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get groupTag;

  /// Group option: by list.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get groupList;

  /// Menu switch: show completed tasks in this view.
  ///
  /// In en, this message translates to:
  /// **'Show completed'**
  String get showCompleted;

  /// Tooltip of the button that opens sort, group and display options.
  ///
  /// In en, this message translates to:
  /// **'View options'**
  String get viewOptions;

  /// Action and dialog title: create a list.
  ///
  /// In en, this message translates to:
  /// **'New list'**
  String get newList;

  /// Dialog title: edit a list's name, colour and icon.
  ///
  /// In en, this message translates to:
  /// **'Edit list'**
  String get editList;

  /// Placeholder of the list name field.
  ///
  /// In en, this message translates to:
  /// **'List name'**
  String get listNameHint;

  /// Action and dialog title: create a folder for lists.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get newFolder;

  /// Placeholder of the folder name field.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get folderNameHint;

  /// Field label: the folder a list is in.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get fieldFolder;

  /// Choice for a list that is in no folder.
  ///
  /// In en, this message translates to:
  /// **'No folder'**
  String get noFolder;

  /// Action: add a section to a list.
  ///
  /// In en, this message translates to:
  /// **'Add section'**
  String get newSection;

  /// Placeholder of the section name field.
  ///
  /// In en, this message translates to:
  /// **'Section name'**
  String get sectionNameHint;

  /// Action and dialog title: create a tag.
  ///
  /// In en, this message translates to:
  /// **'New tag'**
  String get newTag;

  /// Dialog title: edit a tag's name and colour.
  ///
  /// In en, this message translates to:
  /// **'Edit tag'**
  String get editTag;

  /// Placeholder of the tag name field.
  ///
  /// In en, this message translates to:
  /// **'Tag name'**
  String get tagNameHint;

  /// Field label: colour of a list or tag.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get fieldColor;

  /// Field label: emoji icon of a list.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get fieldIcon;

  /// Choice: the list has no emoji icon.
  ///
  /// In en, this message translates to:
  /// **'No icon'**
  String get noIcon;

  /// Header for the lists that were archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archivedLists;

  /// Name given to a duplicated list.
  ///
  /// In en, this message translates to:
  /// **'{name} (copy)'**
  String copyOfName(String name);

  /// Confirmation title before deleting a list.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteListTitle(String name);

  /// Confirmation text before deleting a list.
  ///
  /// In en, this message translates to:
  /// **'Its tasks move to Trash, where they stay for 30 days.'**
  String get deleteListBody;

  /// Snackbar after deleting a list.
  ///
  /// In en, this message translates to:
  /// **'List deleted'**
  String get listDeleted;

  /// Confirmation text before deleting a folder.
  ///
  /// In en, this message translates to:
  /// **'The lists inside stay; they just leave the folder.'**
  String get deleteFolderBody;

  /// Confirmation text before deleting a section.
  ///
  /// In en, this message translates to:
  /// **'Its tasks stay in the list without a section.'**
  String get deleteSectionBody;

  /// Confirmation text before deleting a tag.
  ///
  /// In en, this message translates to:
  /// **'The tag is removed from every task. The tasks stay.'**
  String get deleteTagBody;

  /// Confirmation title before emptying the Trash.
  ///
  /// In en, this message translates to:
  /// **'Empty the Trash?'**
  String get emptyTrashTitle;

  /// Confirmation text before emptying the Trash.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} task is deleted for good.} other{{count} tasks are deleted for good.}} This cannot be undone.'**
  String emptyTrashBody(int count);

  /// Confirmation text before permanently deleting tasks.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get deleteForeverBody;

  /// Line at the top of the Trash.
  ///
  /// In en, this message translates to:
  /// **'Deleted tasks stay here for 30 days.'**
  String get trashInfo;

  /// Shown in a list that has no tasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks here yet.'**
  String get emptyList;

  /// Shown when the Trash has nothing in it.
  ///
  /// In en, this message translates to:
  /// **'Trash is empty.'**
  String get emptyTrash;

  /// Shown when there are no completed tasks.
  ///
  /// In en, this message translates to:
  /// **'Nothing completed yet.'**
  String get emptyCompleted;

  /// Shown when no task was marked as won't do.
  ///
  /// In en, this message translates to:
  /// **'Nothing here.'**
  String get emptyWontDo;

  /// Shown on a tag page with no tasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks with this tag.'**
  String get emptyTag;

  /// Shown in the All smart list when there are no open tasks.
  ///
  /// In en, this message translates to:
  /// **'No open tasks.'**
  String get emptyAll;

  /// Shown under Lists when the user has made none.
  ///
  /// In en, this message translates to:
  /// **'Make a list for anything you want to keep together.'**
  String get emptyNoLists;

  /// Shown under Tags when there are none.
  ///
  /// In en, this message translates to:
  /// **'Type # in a task to tag it.'**
  String get emptyNoTags;

  /// Quick date choice: the coming weekend.
  ///
  /// In en, this message translates to:
  /// **'This weekend'**
  String get quickThisWeekend;

  /// Quick date choice: the first day of next week.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get quickNextWeek;

  /// Menu entry that opens the full date picker.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get pickDate;

  /// Entry in the tag picker that creates a tag from the typed text.
  ///
  /// In en, this message translates to:
  /// **'Create tag “{name}”'**
  String createTagNamed(String name);

  /// Shown when a list page is opened for a list that was deleted.
  ///
  /// In en, this message translates to:
  /// **'This list is no longer here.'**
  String get listNotFound;

  /// Field label: a task's time of day.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get fieldTime;

  /// Value shown when a task has a date but no time; also the choice that removes the time.
  ///
  /// In en, this message translates to:
  /// **'No time'**
  String get noTime;

  /// Field label: how long a task takes.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get fieldDuration;

  /// Choice that removes a task's duration.
  ///
  /// In en, this message translates to:
  /// **'No duration'**
  String get noDuration;

  /// Field label: how a task repeats.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get fieldRepeat;

  /// Chip label in quick add for setting a reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get fieldReminder;

  /// Field label: a hard limit date, separate from the planned date.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get fieldDeadline;

  /// Button that removes the value being picked (the date, the time).
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get actionClear;

  /// Tooltip of the button that shows the month before.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// Tooltip of the button that shows the month after.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// Tooltip of the button that brings a calendar back to the current day.
  ///
  /// In en, this message translates to:
  /// **'Go to today'**
  String get goToToday;

  /// Tooltip of the switch between the Gregorian and Persian calendars. The placeholder is a calendar name.
  ///
  /// In en, this message translates to:
  /// **'Show the {calendar} calendar'**
  String switchCalendarTo(String calendar);

  /// Repeat choice: the task happens once.
  ///
  /// In en, this message translates to:
  /// **'Does not repeat'**
  String get repeatNone;

  /// Repeat description.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get repeatEveryDay;

  /// Repeat description for an interval above one.
  ///
  /// In en, this message translates to:
  /// **'Every {count} days'**
  String repeatEveryNDays(int count);

  /// Repeat description.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get repeatEveryWeek;

  /// Repeat description for an interval above one.
  ///
  /// In en, this message translates to:
  /// **'Every {count} weeks'**
  String repeatEveryNWeeks(int count);

  /// Repeat description.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get repeatEveryMonth;

  /// Repeat description for an interval above one.
  ///
  /// In en, this message translates to:
  /// **'Every {count} months'**
  String repeatEveryNMonths(int count);

  /// Repeat description.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get repeatEveryYear;

  /// Repeat description for an interval above one.
  ///
  /// In en, this message translates to:
  /// **'Every {count} years'**
  String repeatEveryNYears(int count);

  /// Repeat description: every working day.
  ///
  /// In en, this message translates to:
  /// **'Every weekday'**
  String get repeatWorkdays;

  /// Weekly repeat with its weekdays, for example 'Every week on Mon, Wed'. 'every' is one of the repeatEvery strings.
  ///
  /// In en, this message translates to:
  /// **'{every} on {days}'**
  String repeatOnDays(String every, String days);

  /// Monthly repeat with its day of the month, for example 'Every month on day 15'.
  ///
  /// In en, this message translates to:
  /// **'{every} on day {day}'**
  String repeatOnDayOfMonth(String every, int day);

  /// Monthly repeat on the last day of the month.
  ///
  /// In en, this message translates to:
  /// **'{every} on the last day'**
  String repeatOnLastDay(String every);

  /// Monthly repeat on a weekday counted within the month, for example 'Every month on the last Friday'. nth is n1 to n4, or last.
  ///
  /// In en, this message translates to:
  /// **'{every} on the {nth, select, n1{first} n2{second} n3{third} n4{fourth} other{last}} {weekday}'**
  String repeatOnNthWeekday(String every, String nth, String weekday);

  /// Yearly repeat with its day and month, for example 'Every year on 5 January'.
  ///
  /// In en, this message translates to:
  /// **'{every} on {date}'**
  String repeatOnDate(String every, String date);

  /// Added to a repeat description when the next date counts from when the task was completed.
  ///
  /// In en, this message translates to:
  /// **'{rule}, after completion'**
  String repeatAfterCompletion(String rule);

  /// Added to a repeat description that ends on a date.
  ///
  /// In en, this message translates to:
  /// **'{rule}, until {date}'**
  String repeatUntil(String rule, String date);

  /// Added to a repeat description that ends after a number of occurrences.
  ///
  /// In en, this message translates to:
  /// **'{rule}, {count, plural, one{{count} time} other{{count} times}}'**
  String repeatTimes(String rule, int count);

  /// Dialog title after pasting text with several lines into quick add.
  ///
  /// In en, this message translates to:
  /// **'Add {count} tasks?'**
  String pasteManyTitle(int count);

  /// Dialog text after pasting several lines.
  ///
  /// In en, this message translates to:
  /// **'The text you pasted has {count} lines.'**
  String pasteManyBody(int count);

  /// Dialog button: create one task per pasted line.
  ///
  /// In en, this message translates to:
  /// **'Add {count} tasks'**
  String pasteManyAll(int count);

  /// Dialog button: keep the pasted text as a single task.
  ///
  /// In en, this message translates to:
  /// **'Keep as one task'**
  String get pasteManyOne;

  /// Screen reader hint for a highlighted fragment in quick add that the app recognised. kind is one of: day, clock, recurrence, length, priority, tag, list (date and time are reserved words in ICU, hence day and clock).
  ///
  /// In en, this message translates to:
  /// **'Recognised as {kind, select, day{date} clock{time} recurrence{repeat} length{duration} priority{priority} tag{tag} other{list}}. Tap to keep it as text.'**
  String recognisedHint(String kind);

  /// Counter beside the Day Arc on Today: completed tasks out of today's total.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String dayArcCount(int done, int total);

  /// Screen reader label of the Day Arc.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} tasks completed today'**
  String dayArcSemantics(int done, int total);

  /// Shown beside the Day Arc when the last task of the day is completed. The app's only celebration.
  ///
  /// In en, this message translates to:
  /// **'Day done.'**
  String get dayDone;

  /// Button on the Overdue group that moves every overdue task to today.
  ///
  /// In en, this message translates to:
  /// **'Reschedule all'**
  String get rescheduleAll;

  /// Snackbar after rescheduling overdue tasks to today.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Moved to today} other{{count} tasks moved to today}}'**
  String movedToToday(int count);

  /// Title of the summary opened by tapping the Day Arc.
  ///
  /// In en, this message translates to:
  /// **'Today so far'**
  String get todaySummaryTitle;

  /// Text of today's summary.
  ///
  /// In en, this message translates to:
  /// **'{done, plural, one{{done} task completed} other{{done} tasks completed}}, {left} left.'**
  String todaySummaryBody(int done, int left);

  /// Shown on a day without tasks in Upcoming.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned'**
  String get emptyUpcomingDay;

  /// Tooltip of the add button on a day in Upcoming and Calendar.
  ///
  /// In en, this message translates to:
  /// **'Add to this day'**
  String get addToDay;

  /// Task menu item for a repeating task: move it to its next date without marking this occurrence done.
  ///
  /// In en, this message translates to:
  /// **'Skip this occurrence'**
  String get actionSkipOccurrence;

  /// Snackbar after skipping one occurrence of a repeating task. {date} is the next date, such as 'Tomorrow' or 'Mon 7 Dec'.
  ///
  /// In en, this message translates to:
  /// **'Skipped. Next: {date}'**
  String occurrenceSkipped(String date);

  /// Tooltip of the button that shows the previous week in Upcoming's week strip.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get previousWeek;

  /// Tooltip of the button that shows the next week in Upcoming's week strip.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// Android notification channel for task reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get notificationChannelReminders;

  /// Android notification channel for the daily summary.
  ///
  /// In en, this message translates to:
  /// **'Daily summary'**
  String get notificationChannelSummary;

  /// Notification button and menu action: remind again later.
  ///
  /// In en, this message translates to:
  /// **'Snooze'**
  String get actionSnooze;

  /// A day and a time together, e.g. 'Tomorrow, 09:00'.
  ///
  /// In en, this message translates to:
  /// **'{day}, {clock}'**
  String reminderWhen(String day, String clock);

  /// Title of the daily summary notification.
  ///
  /// In en, this message translates to:
  /// **'Your day'**
  String get summaryTitle;

  /// Daily summary: tasks planned for today.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing planned today} =1{1 task today} other{{count} tasks today}}'**
  String summaryToday(int count);

  /// Daily summary: tasks overdue, after the count for today.
  ///
  /// In en, this message translates to:
  /// **'{count} overdue'**
  String summaryOverdue(int count);

  /// Title of the test notification in troubleshooting.
  ///
  /// In en, this message translates to:
  /// **'Test notification'**
  String get testNotificationTitle;

  /// Body of the test notification.
  ///
  /// In en, this message translates to:
  /// **'Reminders will look like this.'**
  String get testNotificationBody;

  /// Row in the date picker and label for a task's reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get fieldReminders;

  /// No reminder.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get reminderNone;

  /// Reminder at the planned time.
  ///
  /// In en, this message translates to:
  /// **'At the time'**
  String get reminderAtTime;

  /// Reminder some time before the planned time, e.g. '30 min before'.
  ///
  /// In en, this message translates to:
  /// **'{length} before'**
  String reminderBefore(String length);

  /// Reminder whole days before the planned time.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day before} other{{count} days before}}'**
  String reminderDaysBefore(int count);

  /// Menu action: add a reminder at a chosen date and time.
  ///
  /// In en, this message translates to:
  /// **'At a specific time…'**
  String get reminderSpecificTime;

  /// Shown when a task already has the most reminders allowed.
  ///
  /// In en, this message translates to:
  /// **'Up to five reminders.'**
  String get reminderLimit;

  /// Title of the dialog before asking for notification permission.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications?'**
  String get notificationPermissionTitle;

  /// One sentence explaining why notifications are needed.
  ///
  /// In en, this message translates to:
  /// **'Reminders reach you as notifications, and nothing else is sent.'**
  String get notificationPermissionBody;

  /// Button: grant a permission.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get actionAllow;

  /// Button: decline for now.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get actionNotNow;

  /// Title of the snooze choices.
  ///
  /// In en, this message translates to:
  /// **'Remind me again'**
  String get snoozeTitle;

  /// Snooze choice, e.g. 'In 1 h'.
  ///
  /// In en, this message translates to:
  /// **'In {length}'**
  String snoozeIn(String length);

  /// Snooze choice: this evening at 18:00.
  ///
  /// In en, this message translates to:
  /// **'This evening'**
  String get snoozeThisEvening;

  /// Snooze choice: tomorrow morning at the all-day reminder time.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow morning'**
  String get snoozeTomorrowMorning;

  /// Snooze choice: pick a time.
  ///
  /// In en, this message translates to:
  /// **'Pick a time…'**
  String get snoozePickTime;

  /// Snackbar after snoozing.
  ///
  /// In en, this message translates to:
  /// **'Snoozed until {when}.'**
  String snoozedUntil(String when);

  /// Settings section.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// Setting: reminder added to a task when it gets a time.
  ///
  /// In en, this message translates to:
  /// **'Default reminder'**
  String get settingsDefaultReminder;

  /// Setting: daily summary notification on or off.
  ///
  /// In en, this message translates to:
  /// **'Daily summary'**
  String get settingsDailySummary;

  /// Setting: time of the daily summary.
  ///
  /// In en, this message translates to:
  /// **'Summary time'**
  String get settingsDailySummaryTime;

  /// Setting: when tasks without a time are reminded.
  ///
  /// In en, this message translates to:
  /// **'Reminder time for all-day tasks'**
  String get settingsAllDayReminderTime;

  /// Setting: how long the Snooze button postpones.
  ///
  /// In en, this message translates to:
  /// **'Snooze length'**
  String get settingsSnoozeLength;

  /// Link to the reminders troubleshooting screen.
  ///
  /// In en, this message translates to:
  /// **'Reminders not arriving?'**
  String get settingsRemindersTrouble;

  /// Button: show a test notification now.
  ///
  /// In en, this message translates to:
  /// **'Send a test notification'**
  String get troubleSendTest;

  /// A permission state.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get troubleAllowed;

  /// A permission state.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get troubleBlocked;

  /// Android permission to fire alarms at the exact minute.
  ///
  /// In en, this message translates to:
  /// **'Exact alarms'**
  String get troubleExactAlarms;

  /// Exact alarms are not allowed.
  ///
  /// In en, this message translates to:
  /// **'Not allowed: reminders may arrive a few minutes late.'**
  String get troubleExactDenied;

  /// Button: open the system screen to allow exact alarms.
  ///
  /// In en, this message translates to:
  /// **'Allow exact alarms'**
  String get troubleAllowExact;

  /// Battery optimisation guidance on Android.
  ///
  /// In en, this message translates to:
  /// **'Some phones stop apps in the background to save battery. If reminders arrive late or not at all, set this app\'s battery use to Unrestricted in the system settings.'**
  String get troubleBattery;

  /// Button: open the system's notification settings.
  ///
  /// In en, this message translates to:
  /// **'Open system notification settings'**
  String get troubleOpenSystem;

  /// Help screen note on Windows when the app is not installed from a package.
  ///
  /// In en, this message translates to:
  /// **'Reminders are handed to Windows, so they appear on time even when the app is closed. Their Complete and Snooze buttons work while the app is running, also from the tray.'**
  String get troubleWindowsButtons;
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
