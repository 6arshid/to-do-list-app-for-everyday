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

  @override
  String get taskAdded => 'Task added';

  @override
  String tasksAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks added',
      one: '$count task added',
    );
    return '$_temp0';
  }

  @override
  String tasksCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks completed',
      one: '$count task completed',
    );
    return '$_temp0';
  }

  @override
  String tasksMarkedWontDo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks marked as won\'t do',
      one: 'Marked as won\'t do',
    );
    return '$_temp0';
  }

  @override
  String tasksReopened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks reopened',
      one: 'Task reopened',
    );
    return '$_temp0';
  }

  @override
  String tasksDeleted(int count) {
    return '$count tasks deleted. You can restore them from Trash for 30 days.';
  }

  @override
  String tasksRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks restored',
      one: 'Task restored',
    );
    return '$_temp0';
  }

  @override
  String get priorityChanged => 'Priority changed';

  @override
  String get dateChanged => 'Date changed';

  @override
  String get dateCleared => 'Date removed';

  @override
  String get taskPinned => 'Pinned to top';

  @override
  String get taskUnpinned => 'Unpinned';

  @override
  String get taskChanged => 'Task changed';

  @override
  String get tagsChanged => 'Tags changed';

  @override
  String movedToList(String list) {
    return 'Moved to $list';
  }

  @override
  String get taskMoved => 'Task moved';

  @override
  String get nothingToUndo => 'Nothing to undo.';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionSave => 'Save';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionRestore => 'Restore';

  @override
  String get actionDeleteForever => 'Delete forever';

  @override
  String get actionEmptyTrash => 'Empty Trash';

  @override
  String get actionComplete => 'Complete';

  @override
  String get actionReopen => 'Reopen';

  @override
  String get actionWontDo => 'Won\'t do';

  @override
  String get actionRename => 'Rename';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionDuplicate => 'Duplicate';

  @override
  String get actionArchive => 'Archive';

  @override
  String get actionUnarchive => 'Unarchive';

  @override
  String get actionMove => 'Move';

  @override
  String get actionMoveTo => 'Move to';

  @override
  String get actionMoveUp => 'Move up';

  @override
  String get actionMoveDown => 'Move down';

  @override
  String get actionIndent => 'Make subtask';

  @override
  String get actionOutdent => 'Move out one level';

  @override
  String get actionPin => 'Pin to top';

  @override
  String get actionUnpin => 'Unpin';

  @override
  String get actionSelect => 'Select';

  @override
  String get actionSelectAll => 'Select all';

  @override
  String get actionOpen => 'Open';

  @override
  String get actionCollapse => 'Collapse';

  @override
  String get actionExpand => 'Expand';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get priorityLabel => 'Priority';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityNone => 'None';

  @override
  String a11yPriority(String priority) {
    String _temp0 = intl.Intl.selectLogic(priority, {
      'high': 'high priority',
      'medium': 'medium priority',
      'low': 'low priority',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String a11yStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'done': 'completed',
      'wontDo': 'won\'t do',
      'other': 'not completed',
    });
    return '$_temp0';
  }

  @override
  String a11ySubtasks(int done, int total) {
    return '$done of $total subtasks completed';
  }

  @override
  String get a11yPinned => 'pinned';

  @override
  String get a11yRepeats => 'repeats';

  @override
  String get a11yHasReminder => 'has a reminder';

  @override
  String get a11yHasNotes => 'has notes';

  @override
  String get a11yOverdue => 'overdue';

  @override
  String get a11yNote => 'note';

  @override
  String get taskTitleHint => 'Task name';

  @override
  String get notesLabel => 'Notes';

  @override
  String get notesHint => 'Add notes';

  @override
  String get subtasksLabel => 'Subtasks';

  @override
  String get addSubtaskHint => 'Add a subtask';

  @override
  String get fieldList => 'List';

  @override
  String get fieldDate => 'Date';

  @override
  String get fieldTags => 'Tags';

  @override
  String get fieldSection => 'Section';

  @override
  String get noDate => 'No date';

  @override
  String get noSection => 'No section';

  @override
  String get noTags => 'No tags';

  @override
  String get taskNotFound => 'This task is no longer here.';

  @override
  String get maxDepthReached =>
      'Subtasks can nest four levels deep, no further.';

  @override
  String createdOn(String date) {
    return 'Created $date';
  }

  @override
  String completedOn(String date) {
    return 'Completed $date';
  }

  @override
  String deletedOn(String date) {
    return 'Deleted $date';
  }

  @override
  String get convertToNote => 'Turn into a note';

  @override
  String get convertToTask => 'Turn into a task';

  @override
  String get completeSubtasksTitle => 'Complete the open subtasks too?';

  @override
  String completeSubtasksBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subtasks are still open.',
      one: '$count subtask is still open.',
    );
    return '$_temp0 Your answer is remembered; you can change it in Settings.';
  }

  @override
  String get completeSubtasksAll => 'Complete all';

  @override
  String get completeSubtasksOnlyThis => 'Only this task';

  @override
  String get groupCompleted => 'Completed';

  @override
  String get groupNextDays => 'Next 7 days';

  @override
  String get groupLater => 'Later';

  @override
  String get smartAll => 'All';

  @override
  String get smartWontDo => 'Won\'t do';

  @override
  String get smartTrash => 'Trash';

  @override
  String get sortBy => 'Sort by';

  @override
  String get sortManual => 'My order';

  @override
  String get sortDueDate => 'Date';

  @override
  String get sortPriority => 'Priority';

  @override
  String get sortTitle => 'Name';

  @override
  String get sortCreated => 'Date added';

  @override
  String get groupBy => 'Group by';

  @override
  String get groupNone => 'Nothing';

  @override
  String get groupSection => 'Section';

  @override
  String get groupTag => 'Tag';

  @override
  String get groupList => 'List';

  @override
  String get showCompleted => 'Show completed';

  @override
  String get viewOptions => 'View options';

  @override
  String get newList => 'New list';

  @override
  String get editList => 'Edit list';

  @override
  String get listNameHint => 'List name';

  @override
  String get newFolder => 'New folder';

  @override
  String get folderNameHint => 'Folder name';

  @override
  String get fieldFolder => 'Folder';

  @override
  String get noFolder => 'No folder';

  @override
  String get newSection => 'Add section';

  @override
  String get sectionNameHint => 'Section name';

  @override
  String get newTag => 'New tag';

  @override
  String get editTag => 'Edit tag';

  @override
  String get tagNameHint => 'Tag name';

  @override
  String get fieldColor => 'Colour';

  @override
  String get fieldIcon => 'Icon';

  @override
  String get noIcon => 'No icon';

  @override
  String get archivedLists => 'Archived';

  @override
  String copyOfName(String name) {
    return '$name (copy)';
  }

  @override
  String deleteListTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteListBody =>
      'Its tasks move to Trash, where they stay for 30 days.';

  @override
  String get listDeleted => 'List deleted';

  @override
  String get deleteFolderBody =>
      'The lists inside stay; they just leave the folder.';

  @override
  String get deleteSectionBody =>
      'Its tasks stay in the list without a section.';

  @override
  String get deleteTagBody =>
      'The tag is removed from every task. The tasks stay.';

  @override
  String get emptyTrashTitle => 'Empty the Trash?';

  @override
  String emptyTrashBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks are deleted for good.',
      one: '$count task is deleted for good.',
    );
    return '$_temp0 This cannot be undone.';
  }

  @override
  String get deleteForeverBody => 'This cannot be undone.';

  @override
  String get trashInfo => 'Deleted tasks stay here for 30 days.';

  @override
  String get emptyList => 'No tasks here yet.';

  @override
  String get emptyTrash => 'Trash is empty.';

  @override
  String get emptyCompleted => 'Nothing completed yet.';

  @override
  String get emptyWontDo => 'Nothing here.';

  @override
  String get emptyTag => 'No tasks with this tag.';

  @override
  String get emptyAll => 'No open tasks.';

  @override
  String get emptyNoLists =>
      'Make a list for anything you want to keep together.';

  @override
  String get emptyNoTags => 'Type # in a task to tag it.';

  @override
  String get quickThisWeekend => 'This weekend';

  @override
  String get quickNextWeek => 'Next week';

  @override
  String get pickDate => 'Pick a date';

  @override
  String createTagNamed(String name) {
    return 'Create tag “$name”';
  }

  @override
  String get listNotFound => 'This list is no longer here.';

  @override
  String get fieldTime => 'Time';

  @override
  String get noTime => 'No time';

  @override
  String get fieldDuration => 'Duration';

  @override
  String get noDuration => 'No duration';

  @override
  String get fieldRepeat => 'Repeat';

  @override
  String get fieldReminder => 'Reminder';

  @override
  String get fieldDeadline => 'Deadline';

  @override
  String get actionClear => 'Clear';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get goToToday => 'Go to today';

  @override
  String switchCalendarTo(String calendar) {
    return 'Show the $calendar calendar';
  }

  @override
  String get repeatNone => 'Does not repeat';

  @override
  String get repeatEveryDay => 'Every day';

  @override
  String repeatEveryNDays(int count) {
    return 'Every $count days';
  }

  @override
  String get repeatEveryWeek => 'Every week';

  @override
  String repeatEveryNWeeks(int count) {
    return 'Every $count weeks';
  }

  @override
  String get repeatEveryMonth => 'Every month';

  @override
  String repeatEveryNMonths(int count) {
    return 'Every $count months';
  }

  @override
  String get repeatEveryYear => 'Every year';

  @override
  String repeatEveryNYears(int count) {
    return 'Every $count years';
  }

  @override
  String get repeatWorkdays => 'Every weekday';

  @override
  String repeatOnDays(String every, String days) {
    return '$every on $days';
  }

  @override
  String repeatOnDayOfMonth(String every, int day) {
    return '$every on day $day';
  }

  @override
  String repeatOnLastDay(String every) {
    return '$every on the last day';
  }

  @override
  String repeatOnNthWeekday(String every, String nth, String weekday) {
    String _temp0 = intl.Intl.selectLogic(nth, {
      'n1': 'first',
      'n2': 'second',
      'n3': 'third',
      'n4': 'fourth',
      'other': 'last',
    });
    return '$every on the $_temp0 $weekday';
  }

  @override
  String repeatOnDate(String every, String date) {
    return '$every on $date';
  }

  @override
  String repeatAfterCompletion(String rule) {
    return '$rule, after completion';
  }

  @override
  String repeatUntil(String rule, String date) {
    return '$rule, until $date';
  }

  @override
  String repeatTimes(String rule, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: '$count time',
    );
    return '$rule, $_temp0';
  }

  @override
  String pasteManyTitle(int count) {
    return 'Add $count tasks?';
  }

  @override
  String pasteManyBody(int count) {
    return 'The text you pasted has $count lines.';
  }

  @override
  String pasteManyAll(int count) {
    return 'Add $count tasks';
  }

  @override
  String get pasteManyOne => 'Keep as one task';

  @override
  String recognisedHint(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'day': 'date',
      'clock': 'time',
      'recurrence': 'repeat',
      'length': 'duration',
      'priority': 'priority',
      'tag': 'tag',
      'other': 'list',
    });
    return 'Recognised as $_temp0. Tap to keep it as text.';
  }

  @override
  String dayArcCount(int done, int total) {
    return '$done of $total';
  }

  @override
  String dayArcSemantics(int done, int total) {
    return '$done of $total tasks completed today';
  }

  @override
  String get dayDone => 'Day done.';

  @override
  String get rescheduleAll => 'Reschedule all';

  @override
  String movedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks moved to today',
      one: 'Moved to today',
    );
    return '$_temp0';
  }

  @override
  String get todaySummaryTitle => 'Today so far';

  @override
  String todaySummaryBody(int done, int left) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done tasks completed',
      one: '$done task completed',
    );
    return '$_temp0, $left left.';
  }

  @override
  String get emptyUpcomingDay => 'Nothing planned';

  @override
  String get addToDay => 'Add to this day';

  @override
  String get actionSkipOccurrence => 'Skip this occurrence';

  @override
  String occurrenceSkipped(String date) {
    return 'Skipped. Next: $date';
  }

  @override
  String get previousWeek => 'Previous week';

  @override
  String get nextWeek => 'Next week';

  @override
  String get notificationChannelReminders => 'Reminders';

  @override
  String get notificationChannelSummary => 'Daily summary';

  @override
  String get actionSnooze => 'Snooze';

  @override
  String reminderWhen(String day, String clock) {
    return '$day, $clock';
  }

  @override
  String get summaryTitle => 'Your day';

  @override
  String summaryToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks today',
      one: '1 task today',
      zero: 'Nothing planned today',
    );
    return '$_temp0';
  }

  @override
  String summaryOverdue(int count) {
    return '$count overdue';
  }

  @override
  String get testNotificationTitle => 'Test notification';

  @override
  String get testNotificationBody => 'Reminders will look like this.';

  @override
  String get fieldReminders => 'Reminders';

  @override
  String get reminderNone => 'None';

  @override
  String get reminderAtTime => 'At the time';

  @override
  String reminderBefore(String length) {
    return '$length before';
  }

  @override
  String reminderDaysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days before',
      one: '1 day before',
    );
    return '$_temp0';
  }

  @override
  String get reminderSpecificTime => 'At a specific time…';

  @override
  String get reminderLimit => 'Up to five reminders.';

  @override
  String get notificationPermissionTitle => 'Allow notifications?';

  @override
  String get notificationPermissionBody =>
      'Reminders reach you as notifications, and nothing else is sent.';

  @override
  String get actionAllow => 'Allow';

  @override
  String get actionNotNow => 'Not now';

  @override
  String get snoozeTitle => 'Remind me again';

  @override
  String snoozeIn(String length) {
    return 'In $length';
  }

  @override
  String get snoozeThisEvening => 'This evening';

  @override
  String get snoozeTomorrowMorning => 'Tomorrow morning';

  @override
  String get snoozePickTime => 'Pick a time…';

  @override
  String snoozedUntil(String when) {
    return 'Snoozed until $when.';
  }

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsDefaultReminder => 'Default reminder';

  @override
  String get settingsDailySummary => 'Daily summary';

  @override
  String get settingsDailySummaryTime => 'Summary time';

  @override
  String get settingsAllDayReminderTime => 'Reminder time for all-day tasks';

  @override
  String get settingsSnoozeLength => 'Snooze length';

  @override
  String get settingsRemindersTrouble => 'Reminders not arriving?';

  @override
  String get troubleSendTest => 'Send a test notification';

  @override
  String get troubleAllowed => 'Allowed';

  @override
  String get troubleBlocked => 'Blocked';

  @override
  String get troubleExactAlarms => 'Exact alarms';

  @override
  String get troubleExactDenied =>
      'Not allowed: reminders may arrive a few minutes late.';

  @override
  String get troubleAllowExact => 'Allow exact alarms';

  @override
  String get troubleBattery =>
      'Some phones stop apps in the background to save battery. If reminders arrive late or not at all, set this app\'s battery use to Unrestricted in the system settings.';

  @override
  String get troubleOpenSystem => 'Open system notification settings';

  @override
  String get troubleWindowsButtons =>
      'Reminders are handed to Windows, so they appear on time even when the app is closed. Their Complete and Snooze buttons work while the app is running, also from the tray.';
}
