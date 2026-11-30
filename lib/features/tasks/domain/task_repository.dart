import '../../../core/time/day.dart';
import 'task.dart';

/// Which tasks a view wants. The repository turns this into one indexed
/// query; everything is optional and combined with AND.
class TaskQuery {
  const TaskQuery({
    this.listId,
    this.sectionId,
    this.parentId,
    this.rootsOnly = false,
    this.tagId,
    this.statuses,
    this.dueFrom,
    this.dueTo,
    this.hasDueDate,
    this.completedFrom,
    this.completedTo,
    this.trashed = false,
    this.includeArchivedLists = false,
    this.text,
    this.ids,
    this.seriesId,
    this.limit,
    this.closedDueFrom,
    this.closedSince,
  }) : assert(statuses == null || (closedDueFrom == null && closedSince == null),
            'closedDueFrom and closedSince choose the closed tasks themselves');

  final String? listId;
  final String? sectionId;
  final String? parentId;

  /// Only tasks without a parent.
  final bool rootsOnly;
  final String? tagId;

  /// Null means every status.
  final Set<TaskStatus>? statuses;

  /// Inclusive bounds on the planned date.
  final Day? dueFrom;
  final Day? dueTo;

  /// True: only dated tasks. False: only undated ones. Null: both.
  final bool? hasDueDate;

  /// Half-open UTC bounds on the completion instant.
  final DateTime? completedFrom;
  final DateTime? completedTo;

  /// True selects the Trash; false (the default) hides deleted tasks.
  final bool trashed;

  /// Views that span lists leave out tasks of archived lists.
  final bool includeArchivedLists;

  /// Normalised search text; matches title and notes.
  final String? text;
  final List<String>? ids;
  final String? seriesId;
  final int? limit;

  /// With either of these set, every open task matches but a closed task
  /// only when it is planned on or after [closedDueFrom] or was closed at or
  /// after [closedSince] (UTC). Today uses this to show what is left plus
  /// what was done today in one live query.
  final Day? closedDueFrom;
  final DateTime? closedSince;

  @override
  bool operator ==(Object other) =>
      other is TaskQuery &&
      other.listId == listId &&
      other.sectionId == sectionId &&
      other.parentId == parentId &&
      other.rootsOnly == rootsOnly &&
      other.tagId == tagId &&
      _sameSet(other.statuses, statuses) &&
      other.dueFrom == dueFrom &&
      other.dueTo == dueTo &&
      other.hasDueDate == hasDueDate &&
      other.completedFrom == completedFrom &&
      other.completedTo == completedTo &&
      other.trashed == trashed &&
      other.includeArchivedLists == includeArchivedLists &&
      other.text == text &&
      other.seriesId == seriesId &&
      other.limit == limit &&
      other.closedDueFrom == closedDueFrom &&
      other.closedSince == closedSince &&
      _sameList(other.ids, ids);

  @override
  int get hashCode => Object.hash(
      listId,
      sectionId,
      parentId,
      rootsOnly,
      tagId,
      statuses == null ? null : Object.hashAllUnordered(statuses!),
      dueFrom,
      dueTo,
      hasDueDate,
      completedFrom,
      completedTo,
      trashed,
      includeArchivedLists,
      text,
      seriesId,
      limit,
      ids == null ? null : Object.hashAll(ids!),
      closedDueFrom,
      closedSince);

  static bool _sameSet(Set<TaskStatus>? a, Set<TaskStatus>? b) {
    if (a == null || b == null) return a == b;
    return a.length == b.length && a.containsAll(b);
  }

  static bool _sameList(List<String>? a, List<String>? b) {
    if (a == null || b == null) return a == b;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Open-task counts for the navigation.
class TaskCounts {
  const TaskCounts({
    this.byList = const {},
    this.byTag = const {},
    this.today = 0,
    this.overdue = 0,
  });

  final Map<String, int> byList;
  final Map<String, int> byTag;

  /// Open tasks planned for today, overdue ones included.
  final int today;
  final int overdue;
}

abstract class TaskRepository {
  /// Runs [action] so that all of its writes land together or not at all,
  /// and watchers see them in one update.
  Future<T> transaction<T>(Future<T> Function() action);

  Stream<List<TaskItem>> watch(TaskQuery query);

  Future<List<TaskItem>> find(TaskQuery query);

  Stream<TaskItem?> watchTask(String id);

  Future<Task?> get(String id);

  Future<List<Task>> getMany(List<String> ids);

  /// The task and every task under it, at any depth. Deleted descendants
  /// are left out unless [includeDeleted] is set.
  Future<List<Task>> subtree(String rootId, {bool includeDeleted = false});

  Stream<TaskCounts> watchCounts(Day today);

  /// Inserts a task with a fresh id, timestamps and search text.
  Future<Task> create(TaskDraft draft);

  /// Changes fields of one task and stamps `updatedAt`.
  Future<void> update(String id, TaskPatch patch);

  /// Applies the same patch to several tasks in one transaction.
  Future<void> updateMany(List<String> ids, TaskPatch patch);

  /// Writes whole rows back exactly as given, for undo and restore.
  Future<void> putAll(List<Task> tasks);

  /// Removes rows for good: undo of a create, emptying the Trash, purging.
  Future<void> hardDelete(List<String> ids);

  /// Deletes tasks that have been in the Trash since before [cutoff] (UTC).
  /// Returns how many were removed.
  Future<int> purgeDeletedBefore(DateTime cutoff);

  /// The highest manual position among the siblings in a list (and parent),
  /// or 0 when there are none.
  Future<double> lastPosition(String listId, {String? parentId});

  // Reminders

  Stream<List<Reminder>> watchReminders(String taskId);

  Future<List<Reminder>> remindersFor(List<String> taskIds);

  /// Replaces the user-set reminders of a task. Snoozes are left alone.
  Future<void> setReminders(String taskId, List<ReminderSpec> reminders);

  /// Sets or clears the task's single snooze.
  Future<void> setSnooze(String taskId, ReminderSpec? snooze);

  /// Open, live tasks that could ring: those with a date and those with a
  /// reminder of their own.
  Future<List<Task>> reminderCandidates();

  /// Fires after any write to tasks or reminders.
  Stream<void> watchReminderInputs();
}
