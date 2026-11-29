import '../../../core/l10n/calendar/calendar_system.dart';
import '../../../core/time/day.dart';

enum TaskStatus { open, done, wontDo }

/// Stored as its index: none 0, low 1, medium 2, high 3.
enum Priority {
  none,
  low,
  medium,
  high;

  static Priority fromIndex(int? index) =>
      index == null || index < 0 || index >= values.length ? none : values[index];
}

/// A note item is a row without a checkbox inside a list.
enum TaskKind { task, note }

/// What a recurring task's next date is counted from.
enum RepeatBase { dueDate, completion }

/// A wrapper that tells "leave unchanged" (null) from "set to null"
/// (`Opt(null)`) in patches and `copyWith`.
class Opt<T> {
  const Opt(this.value);

  final T value;
}

class Task {
  const Task({
    required this.id,
    required this.listId,
    this.sectionId,
    this.parentId,
    required this.title,
    this.notes = '',
    this.kind = TaskKind.task,
    this.status = TaskStatus.open,
    this.priority = Priority.none,
    this.dueDate,
    this.dueMinutes,
    this.durationMinutes,
    this.deadlineDate,
    this.rrule,
    this.repeatBase,
    this.repeatCalendar,
    this.seriesAnchor,
    this.seriesId,
    this.completedAt,
    required this.position,
    this.pinned = false,
    this.persistentReminder = false,
    this.estimatedRounds,
    this.searchText = '',
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String listId;
  final String? sectionId;
  final String? parentId;
  final String title;

  /// Markdown.
  final String notes;
  final TaskKind kind;
  final TaskStatus status;
  final Priority priority;

  /// The day the user intends to do the task. A wall-clock date.
  final Day? dueDate;

  /// Minutes after midnight, or null for an all-day task.
  final int? dueMinutes;
  final int? durationMinutes;

  /// An optional hard limit. Never moves when the task is rescheduled.
  final Day? deadlineDate;

  /// RFC 5545 recurrence rule, or null when the task does not repeat.
  final String? rrule;
  final RepeatBase? repeatBase;
  final CalendarKind? repeatCalendar;

  /// The date the recurrence pattern is anchored to. Postponing one
  /// occurrence changes [dueDate] but not this.
  final Day? seriesAnchor;

  /// On a completed copy of a recurring task: the id of the task that
  /// keeps recurring.
  final String? seriesId;

  /// UTC instant the task was completed or marked won't do.
  final DateTime? completedAt;

  /// Fractional manual order within its siblings.
  final double position;
  final bool pinned;
  final bool persistentReminder;

  /// Focus estimate in rounds.
  final int? estimatedRounds;

  /// Normalised title and notes, maintained by the repository.
  final String searchText;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  bool get isOpen => status == TaskStatus.open;
  bool get isDone => status == TaskStatus.done;
  bool get isClosed => status != TaskStatus.open;
  bool get isDeleted => deletedAt != null;
  bool get isNote => kind == TaskKind.note;
  bool get isRecurring => rrule != null && rrule!.isNotEmpty;
  bool get hasTime => dueDate != null && dueMinutes != null;

  /// Whether the planned date (and time, when it has one) has passed.
  bool isOverdue(Day today, int minutesNow) {
    final due = dueDate;
    if (!isOpen || due == null || isNote) return false;
    if (due < today) return true;
    if (due > today) return false;
    final minutes = dueMinutes;
    return minutes != null && minutes < minutesNow;
  }

  Task copyWith({
    String? listId,
    Opt<String?>? sectionId,
    Opt<String?>? parentId,
    String? title,
    String? notes,
    TaskKind? kind,
    TaskStatus? status,
    Priority? priority,
    Opt<Day?>? dueDate,
    Opt<int?>? dueMinutes,
    Opt<int?>? durationMinutes,
    Opt<Day?>? deadlineDate,
    Opt<String?>? rrule,
    Opt<RepeatBase?>? repeatBase,
    Opt<CalendarKind?>? repeatCalendar,
    Opt<Day?>? seriesAnchor,
    Opt<String?>? seriesId,
    Opt<DateTime?>? completedAt,
    double? position,
    bool? pinned,
    bool? persistentReminder,
    Opt<int?>? estimatedRounds,
    String? searchText,
    DateTime? updatedAt,
    Opt<DateTime?>? deletedAt,
  }) =>
      Task(
        id: id,
        listId: listId ?? this.listId,
        sectionId: sectionId == null ? this.sectionId : sectionId.value,
        parentId: parentId == null ? this.parentId : parentId.value,
        title: title ?? this.title,
        notes: notes ?? this.notes,
        kind: kind ?? this.kind,
        status: status ?? this.status,
        priority: priority ?? this.priority,
        dueDate: dueDate == null ? this.dueDate : dueDate.value,
        dueMinutes: dueMinutes == null ? this.dueMinutes : dueMinutes.value,
        durationMinutes: durationMinutes == null
            ? this.durationMinutes
            : durationMinutes.value,
        deadlineDate:
            deadlineDate == null ? this.deadlineDate : deadlineDate.value,
        rrule: rrule == null ? this.rrule : rrule.value,
        repeatBase: repeatBase == null ? this.repeatBase : repeatBase.value,
        repeatCalendar:
            repeatCalendar == null ? this.repeatCalendar : repeatCalendar.value,
        seriesAnchor:
            seriesAnchor == null ? this.seriesAnchor : seriesAnchor.value,
        seriesId: seriesId == null ? this.seriesId : seriesId.value,
        completedAt: completedAt == null ? this.completedAt : completedAt.value,
        position: position ?? this.position,
        pinned: pinned ?? this.pinned,
        persistentReminder: persistentReminder ?? this.persistentReminder,
        estimatedRounds:
            estimatedRounds == null ? this.estimatedRounds : estimatedRounds.value,
        searchText: searchText ?? this.searchText,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt == null ? this.deletedAt : deletedAt.value,
      );

  /// Applies [patch] and returns the changed task.
  Task apply(TaskPatch patch) => copyWith(
        listId: patch.listId,
        sectionId: patch.sectionId,
        parentId: patch.parentId,
        title: patch.title,
        notes: patch.notes,
        kind: patch.kind,
        status: patch.status,
        priority: patch.priority,
        dueDate: patch.dueDate,
        dueMinutes: patch.dueMinutes,
        durationMinutes: patch.durationMinutes,
        deadlineDate: patch.deadlineDate,
        rrule: patch.rrule,
        repeatBase: patch.repeatBase,
        repeatCalendar: patch.repeatCalendar,
        seriesAnchor: patch.seriesAnchor,
        seriesId: patch.seriesId,
        completedAt: patch.completedAt,
        position: patch.position,
        pinned: patch.pinned,
        persistentReminder: patch.persistentReminder,
        estimatedRounds: patch.estimatedRounds,
        deletedAt: patch.deletedAt,
      );

  @override
  bool operator ==(Object other) =>
      other is Task &&
      other.id == id &&
      other.updatedAt == updatedAt &&
      other.listId == listId &&
      other.sectionId == sectionId &&
      other.parentId == parentId &&
      other.title == title &&
      other.notes == notes &&
      other.kind == kind &&
      other.status == status &&
      other.priority == priority &&
      other.dueDate == dueDate &&
      other.dueMinutes == dueMinutes &&
      other.durationMinutes == durationMinutes &&
      other.deadlineDate == deadlineDate &&
      other.rrule == rrule &&
      other.repeatBase == repeatBase &&
      other.repeatCalendar == repeatCalendar &&
      other.seriesAnchor == seriesAnchor &&
      other.seriesId == seriesId &&
      other.completedAt == completedAt &&
      other.position == position &&
      other.pinned == pinned &&
      other.persistentReminder == persistentReminder &&
      other.estimatedRounds == estimatedRounds &&
      other.deletedAt == deletedAt;

  @override
  int get hashCode => Object.hash(id, updatedAt, title, status, position);

  @override
  String toString() => 'Task($id, "$title", $status, due $dueDate)';
}

/// A set of field changes. Null fields are left alone.
class TaskPatch {
  const TaskPatch({
    this.listId,
    this.sectionId,
    this.parentId,
    this.title,
    this.notes,
    this.kind,
    this.status,
    this.priority,
    this.dueDate,
    this.dueMinutes,
    this.durationMinutes,
    this.deadlineDate,
    this.rrule,
    this.repeatBase,
    this.repeatCalendar,
    this.seriesAnchor,
    this.seriesId,
    this.completedAt,
    this.position,
    this.pinned,
    this.persistentReminder,
    this.estimatedRounds,
    this.deletedAt,
  });

  final String? listId;
  final Opt<String?>? sectionId;
  final Opt<String?>? parentId;
  final String? title;
  final String? notes;
  final TaskKind? kind;
  final TaskStatus? status;
  final Priority? priority;
  final Opt<Day?>? dueDate;
  final Opt<int?>? dueMinutes;
  final Opt<int?>? durationMinutes;
  final Opt<Day?>? deadlineDate;
  final Opt<String?>? rrule;
  final Opt<RepeatBase?>? repeatBase;
  final Opt<CalendarKind?>? repeatCalendar;
  final Opt<Day?>? seriesAnchor;
  final Opt<String?>? seriesId;
  final Opt<DateTime?>? completedAt;
  final double? position;
  final bool? pinned;
  final bool? persistentReminder;
  final Opt<int?>? estimatedRounds;
  final Opt<DateTime?>? deletedAt;
}

/// Everything needed to create a task. The repository assigns the id,
/// timestamps, position and search text.
class TaskDraft {
  const TaskDraft({
    required this.title,
    required this.listId,
    this.sectionId,
    this.parentId,
    this.notes = '',
    this.kind = TaskKind.task,
    this.priority = Priority.none,
    this.dueDate,
    this.dueMinutes,
    this.durationMinutes,
    this.deadlineDate,
    this.rrule,
    this.repeatBase,
    this.repeatCalendar,
    this.tagIds = const [],
    this.reminders = const [],
    this.position,
    this.id,
    this.pinned = false,
    this.persistentReminder = false,
    this.estimatedRounds,
    this.status = TaskStatus.open,
    this.completedAt,
    this.seriesId,
  });

  final String title;
  final String listId;
  final String? sectionId;
  final String? parentId;
  final String notes;
  final TaskKind kind;
  final Priority priority;

  /// Open for anything typed; a completed copy of a recurring task is
  /// written already closed, with its [completedAt] and [seriesId].
  final TaskStatus status;
  final DateTime? completedAt;
  final String? seriesId;
  final Day? dueDate;
  final int? dueMinutes;
  final int? durationMinutes;
  final Day? deadlineDate;
  final String? rrule;
  final RepeatBase? repeatBase;
  final CalendarKind? repeatCalendar;
  final List<String> tagIds;
  final List<ReminderSpec> reminders;

  /// Null appends after the last sibling.
  final double? position;

  /// Null lets the repository generate one.
  final String? id;
  final bool pinned;
  final bool persistentReminder;
  final int? estimatedRounds;
}

enum ReminderKind { relative, absolute, snooze }

/// A reminder before it is saved.
class ReminderSpec {
  const ReminderSpec.relative(int this.offsetMinutes)
      : kind = ReminderKind.relative,
        atDate = null,
        atMinutes = null;

  const ReminderSpec.absolute(Day this.atDate, int this.atMinutes)
      : kind = ReminderKind.absolute,
        offsetMinutes = null;

  const ReminderSpec.snooze(Day this.atDate, int this.atMinutes)
      : kind = ReminderKind.snooze,
        offsetMinutes = null;

  final ReminderKind kind;

  /// Minutes before the planned time (0 is "at the time").
  final int? offsetMinutes;
  final Day? atDate;
  final int? atMinutes;

  @override
  bool operator ==(Object other) =>
      other is ReminderSpec &&
      other.kind == kind &&
      other.offsetMinutes == offsetMinutes &&
      other.atDate == atDate &&
      other.atMinutes == atMinutes;

  @override
  int get hashCode => Object.hash(kind, offsetMinutes, atDate, atMinutes);
}

class Reminder {
  const Reminder({
    required this.id,
    required this.taskId,
    required this.kind,
    this.offsetMinutes,
    this.atDate,
    this.atMinutes,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String taskId;
  final ReminderKind kind;
  final int? offsetMinutes;
  final Day? atDate;
  final int? atMinutes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  ReminderSpec get spec => switch (kind) {
        ReminderKind.relative => ReminderSpec.relative(offsetMinutes ?? 0),
        ReminderKind.absolute => ReminderSpec.absolute(atDate!, atMinutes ?? 0),
        ReminderKind.snooze => ReminderSpec.snooze(atDate!, atMinutes ?? 0),
      };
}

class Attachment {
  const Attachment({
    required this.id,
    required this.taskId,
    required this.fileName,
    required this.relativePath,
    required this.mimeType,
    required this.sizeBytes,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String taskId;
  final String fileName;

  /// Relative to the app's data folder: `attachments/<taskId>/<file>`.
  final String relativePath;
  final String mimeType;
  final int sizeBytes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
}

/// A task with what a row needs to draw itself: its tags, subtask progress
/// and whether it has reminders or attachments.
class TaskItem {
  const TaskItem({
    required this.task,
    this.tagIds = const [],
    this.subtaskTotal = 0,
    this.subtaskDone = 0,
    this.reminderCount = 0,
    this.attachmentCount = 0,
  });

  final Task task;
  final List<String> tagIds;
  final int subtaskTotal;
  final int subtaskDone;
  final int reminderCount;
  final int attachmentCount;

  String get id => task.id;
  bool get hasSubtasks => subtaskTotal > 0;

  @override
  bool operator ==(Object other) =>
      other is TaskItem &&
      other.task == task &&
      other.subtaskTotal == subtaskTotal &&
      other.subtaskDone == subtaskDone &&
      other.reminderCount == reminderCount &&
      other.attachmentCount == attachmentCount &&
      _sameIds(other.tagIds, tagIds);

  @override
  int get hashCode => Object.hash(task, subtaskTotal, subtaskDone);

  static bool _sameIds(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
