import 'package:drift/drift.dart';

import '../../features/lists/domain/task_list.dart';
import '../../features/tags/domain/tag.dart';
import '../../features/tasks/domain/task.dart';
import '../l10n/calendar/calendar_system.dart';
import 'converters.dart';

/// Columns every table carries so sync stays possible later: a UUID key,
/// creation and change instants, and a deletion tombstone.
mixin SyncColumns on Table {
  TextColumn get id => text()();
  IntColumn get createdAt => integer().map(const UtcConverter())();
  IntColumn get updatedAt => integer().map(const UtcConverter())();
  IntColumn get deletedAt => integer().map(const UtcConverter()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@UseRowClass(Folder, generateInsertable: true)
class Folders extends Table with SyncColumns {
  TextColumn get name => text()();
  RealColumn get position => real()();
  BoolColumn get collapsed => boolean().withDefault(const Constant(false))();
}

@UseRowClass(TaskList, generateInsertable: true)
class TaskLists extends Table with SyncColumns {
  @override
  String get tableName => 'lists';

  TextColumn get name => text()();
  TextColumn get color => text().withDefault(const Constant('firoozeh'))();
  TextColumn get emoji => text().nullable()();
  TextColumn get folderId => text().nullable()();
  RealColumn get position => real()();
  TextColumn get kind => textEnum<ListKind>()();
  TextColumn get viewMode => textEnum<ListViewMode>()();
  TextColumn get sortMode => textEnum<SortMode>()();
  TextColumn get groupMode => textEnum<GroupMode>()();
  BoolColumn get showCompleted => boolean().withDefault(const Constant(true))();
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

@UseRowClass(Section, generateInsertable: true)
@TableIndex(name: 'sections_list', columns: {#listId})
class Sections extends Table with SyncColumns {
  TextColumn get listId => text()();
  TextColumn get name => text()();
  RealColumn get position => real()();
  BoolColumn get collapsed => boolean().withDefault(const Constant(false))();
}

@UseRowClass(Task, generateInsertable: true)
@TableIndex(name: 'tasks_status_due', columns: {#deletedAt, #status, #dueDate})
@TableIndex(name: 'tasks_list', columns: {#listId})
@TableIndex(name: 'tasks_parent', columns: {#parentId})
@TableIndex(name: 'tasks_series', columns: {#seriesId})
class Tasks extends Table with SyncColumns {
  TextColumn get listId => text()();
  TextColumn get sectionId => text().nullable()();
  TextColumn get parentId => text().nullable()();
  TextColumn get title => text()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get kind => textEnum<TaskKind>()();
  TextColumn get status => textEnum<TaskStatus>()();
  IntColumn get priority => intEnum<Priority>()();
  TextColumn get dueDate => text().map(const DayConverter()).nullable()();
  IntColumn get dueMinutes => integer().nullable()();
  IntColumn get durationMinutes => integer().nullable()();
  TextColumn get deadlineDate => text().map(const DayConverter()).nullable()();
  TextColumn get rrule => text().nullable()();
  TextColumn get repeatBase => textEnum<RepeatBase>().nullable()();
  TextColumn get repeatCalendar => textEnum<CalendarKind>().nullable()();
  TextColumn get seriesAnchor => text().map(const DayConverter()).nullable()();
  TextColumn get seriesId => text().nullable()();
  IntColumn get completedAt => integer().map(const UtcConverter()).nullable()();
  RealColumn get position => real()();
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
  BoolColumn get persistentReminder =>
      boolean().withDefault(const Constant(false))();
  IntColumn get estimatedRounds => integer().nullable()();
  TextColumn get searchText => text().withDefault(const Constant(''))();
}

@UseRowClass(Tag, generateInsertable: true)
class Tags extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get color => text().withDefault(const Constant('slate'))();
  RealColumn get position => real()();
}

@DataClassName('TaskTagRow')
@TableIndex(name: 'task_tags_task', columns: {#taskId})
@TableIndex(name: 'task_tags_tag', columns: {#tagId})
class TaskTags extends Table with SyncColumns {
  TextColumn get taskId => text()();
  TextColumn get tagId => text()();
}

@UseRowClass(Reminder, generateInsertable: true)
@TableIndex(name: 'reminders_task', columns: {#taskId})
class Reminders extends Table with SyncColumns {
  TextColumn get taskId => text()();
  TextColumn get kind => textEnum<ReminderKind>()();
  IntColumn get offsetMinutes => integer().nullable()();
  TextColumn get atDate => text().map(const DayConverter()).nullable()();
  IntColumn get atMinutes => integer().nullable()();
}

@UseRowClass(Attachment, generateInsertable: true)
@TableIndex(name: 'attachments_task', columns: {#taskId})
class Attachments extends Table with SyncColumns {
  TextColumn get taskId => text()();
  TextColumn get fileName => text()();
  TextColumn get relativePath => text()();
  TextColumn get mimeType => text()();
  IntColumn get sizeBytes => integer()();
}

@DataClassName('FilterRow')
class Filters extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get color => text().withDefault(const Constant('lapis'))();
  TextColumn get icon => text().nullable()();

  /// JSON-encoded criteria.
  TextColumn get criteria => text()();
  RealColumn get position => real()();
}

@DataClassName('HabitRow')
class Habits extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get emoji => text().nullable()();
  TextColumn get color => text().withDefault(const Constant('firoozeh'))();

  /// daily, weekdays, timesPerWeek or everyNDays.
  TextColumn get frequencyKind => text()();

  /// ISO weekdays, comma-separated, for `weekdays`.
  TextColumn get frequencyDays => text().withDefault(const Constant(''))();

  /// N for `timesPerWeek` and `everyNDays`.
  IntColumn get frequencyCount => integer().withDefault(const Constant(1))();

  /// check or amount.
  TextColumn get goalKind => text()();
  RealColumn get goalAmount => real().withDefault(const Constant(1))();
  TextColumn get goalUnit => text().withDefault(const Constant(''))();

  /// morning, afternoon, evening or any.
  TextColumn get dayPart => text().withDefault(const Constant('any'))();

  /// JSON array of minutes after midnight.
  TextColumn get reminderTimes => text().withDefault(const Constant('[]'))();
  TextColumn get startDate => text().map(const DayConverter())();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  RealColumn get position => real()();
}

@DataClassName('HabitLogRow')
@TableIndex(name: 'habit_logs_habit_date', columns: {#habitId, #date})
class HabitLogs extends Table with SyncColumns {
  TextColumn get habitId => text()();
  TextColumn get date => text().map(const DayConverter())();
  RealColumn get value => real().withDefault(const Constant(1))();

  /// done or skipped.
  TextColumn get status => text()();
  TextColumn get note => text().withDefault(const Constant(''))();
}

@DataClassName('FocusSessionRow')
@TableIndex(name: 'focus_sessions_started', columns: {#startedAt})
class FocusSessions extends Table with SyncColumns {
  TextColumn get taskId => text().nullable()();

  /// pomodoro or stopwatch.
  TextColumn get mode => text()();
  IntColumn get startedAt => integer().map(const UtcConverter())();
  IntColumn get endedAt => integer().map(const UtcConverter())();
  IntColumn get durationSeconds => integer()();
}

@DataClassName('CountdownRow')
class Countdowns extends Table with SyncColumns {
  TextColumn get title => text()();

  /// The Gregorian date of the next or only occurrence's anchor.
  TextColumn get date => text().map(const DayConverter())();
  TextColumn get calendar => textEnum<CalendarKind>()();

  /// birthday, anniversary, holiday, deadline or other.
  TextColumn get kind => text()();
  TextColumn get color => text().withDefault(const Constant('saffron'))();
  TextColumn get emoji => text().nullable()();
  BoolColumn get repeatYearly => boolean().withDefault(const Constant(false))();

  /// JSON array of day counts.
  TextColumn get remindDaysBefore => text().withDefault(const Constant('[]'))();
}

@DataClassName('TemplateRow')
class Templates extends Table with SyncColumns {
  TextColumn get name => text()();

  /// task or list.
  TextColumn get kind => text()();

  /// JSON payload.
  TextColumn get payload => text()();
}

/// Key/value settings. The key is the identity, so there is no UUID here.
@DataClassName('SettingRow')
class SettingsEntries extends Table {
  @override
  String get tableName => 'settings';

  TextColumn get key => text()();
  TextColumn get value => text()();
  IntColumn get updatedAt => integer().map(const UtcConverter())();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
