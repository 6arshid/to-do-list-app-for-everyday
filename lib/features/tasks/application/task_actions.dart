import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/calendar/calendar_system.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/text/positions.dart';
import '../../../core/time/day.dart';
import '../../../core/undo/undo_stack.dart';
import '../../lists/domain/task_list.dart';
import '../../settings/application/settings_controller.dart';
import '../../tags/domain/tag.dart';
import '../domain/recurrence.dart';
import '../domain/schedule.dart';
import '../domain/task.dart';
import '../domain/task_repository.dart';
import '../domain/task_view.dart';
import 'task_providers.dart';
import 'task_ui_state.dart';

final taskActionsProvider = Provider<TaskActions>(TaskActions.new);

/// Every change a person can make to tasks. Each one is undoable: it keeps
/// the rows as they were and pushes an entry on the undo stack.
class TaskActions {
  TaskActions(this._ref);

  final Ref _ref;

  TaskRepository get _tasks => _ref.read(taskRepositoryProvider);
  TagRepository get _tags => _ref.read(tagRepositoryProvider);
  AppLocalizations get _l10n => _ref.read(l10nProvider);
  UndoStack get _undo => _ref.read(undoStackProvider.notifier);
  DateTime get _now => _ref.read(clockProvider).nowUtc();

  String _digits(String text) => _ref.read(fmtProvider).digits(text);

  void _pushUndo(
    String message,
    List<Task> before, {
    List<String> created = const [],
    bool silent = false,
    Future<void> Function()? also,
  }) {
    _undo.push(UndoEntry(
      message: message,
      silent: silent,
      undo: () async {
        await _tasks.hardDelete(created);
        await _tasks.putAll(before);
        await also?.call();
      },
    ));
  }

  // ------------------------------------------------------------- creating

  Future<Task> add(TaskDraft draft) async {
    final task = await _tasks.create(draft);
    if (draft.reminders.isEmpty) await _addDefaultReminders([task]);
    _undo.push(UndoEntry(
      message: _l10n.taskAdded,
      silent: true,
      undo: () => _tasks.hardDelete([task.id]),
    ));
    return task;
  }

  /// Adds one task per draft, as pasting several lines does.
  Future<List<Task>> addAll(List<TaskDraft> drafts) async {
    final created = <Task>[];
    for (final draft in drafts) {
      final task = await _tasks.create(draft);
      created.add(task);
      if (draft.reminders.isEmpty) await _addDefaultReminders([task]);
    }
    if (created.isNotEmpty) {
      final ids = [for (final task in created) task.id];
      _undo.push(UndoEntry(
        message: _digits(_l10n.tasksAdded(created.length)),
        undo: () => _tasks.hardDelete(ids),
      ));
    }
    return created;
  }

  /// Adds a subtask under [parent], in the parent's list and section.
  Future<Task?> addSubtask(Task parent, String title) async {
    final clean = title.trim();
    if (clean.isEmpty) return null;
    final parents = {
      for (final task in await _tasks.subtree(await _rootOf(parent)))
        task.id: task.parentId
    };
    if (depthOf(parent.id, parents) >= maxSubtaskDepth) return null;
    return add(TaskDraft(
      title: clean,
      listId: parent.listId,
      sectionId: parent.sectionId,
      parentId: parent.id,
    ));
  }

  Future<String> _rootOf(Task task) async {
    var current = task;
    final seen = <String>{task.id};
    while (current.parentId != null && seen.add(current.parentId!)) {
      final parent = await _tasks.get(current.parentId!);
      if (parent == null) break;
      current = parent;
    }
    return current.id;
  }

  // --------------------------------------------------------------- status

  /// How many open tasks sit under [id], at any depth.
  Future<int> openSubtaskCount(String id) async {
    final tree = await _tasks.subtree(id);
    return tree.where((t) => t.id != id && t.isOpen && !t.isNote).length;
  }

  /// Completes the tasks. With [withSubtasks], their open subtasks too.
  Future<void> complete(List<String> ids, {bool withSubtasks = false}) =>
      _close(ids, TaskStatus.done, withSubtasks: withSubtasks);

  Future<void> markWontDo(List<String> ids) =>
      _close(ids, TaskStatus.wontDo, withSubtasks: false);

  /// Closes tasks. A repeating task is not closed: its current occurrence is
  /// recorded as a closed copy and the task moves to its next date with its
  /// subtasks open again. When its series has ended it closes like any other.
  Future<void> _close(List<String> ids, TaskStatus status,
      {required bool withSubtasks}) async {
    final today = _today;
    final requested = <String, Task>{};
    for (final task in await _tasks.getMany(ids)) {
      if (task.isOpen && !task.isDeleted) requested[task.id] = task;
    }
    if (requested.isEmpty) return;

    final series = <Task, RecurrenceStep>{
      for (final task in requested.values) task: ?_nextStep(task, today),
    };
    final advancing = {for (final task in series.keys) task.id};

    final targets = <String, Task>{};
    for (final task in requested.values) {
      if (advancing.contains(task.id)) continue;
      if (!withSubtasks) {
        targets[task.id] = task;
        continue;
      }
      for (final t in await _tasks.subtree(task.id)) {
        if (t.isOpen && !advancing.contains(t.id)) targets[t.id] = t;
      }
    }

    final now = _now;
    final before = <Task>[...targets.values];
    final created = <String>[];
    final standIns = <String, String>{};
    await _tasks.transaction(() async {
      if (targets.isNotEmpty) {
        await _tasks.updateMany(targets.keys.toList(),
            TaskPatch(status: status, completedAt: Opt(now)));
      }
      for (final MapEntry(key: task, value: step) in series.entries) {
        final copy = await _recordOccurrence(task, status, now);
        created.add(copy.id);
        standIns[copy.id] = task.id;
        before.addAll(await _advance(task, step));
      }
    });

    final held = [...targets.keys, ...created];
    _ref.read(lingeringProvider.notifier).hold(held, standIns: standIns);
    final count = requested.length;
    _pushUndo(
      status == TaskStatus.done
          ? (count == 1
              ? _l10n.taskCompleted
              : _digits(_l10n.tasksCompleted(count)))
          : _digits(_l10n.tasksMarkedWontDo(count)),
      before,
      created: created,
      also: () async => _ref.read(lingeringProvider.notifier).release(held),
    );
  }

  Day get _today => _ref.read(todayProvider);

  /// Where [task] goes next when its current occurrence is done or skipped
  /// today; null when it does not repeat or its series has ended.
  RecurrenceStep? _nextStep(Task task, Day today) {
    if (task.isNote) return null;
    final rule = RecurrenceRule.parse(task.rrule);
    if (rule == null) return null;
    final due = task.dueDate ?? today;
    return advanceRecurrence(
      rule: rule,
      calendar: task.repeatCalendar ?? CalendarKind.gregorian,
      fromCompletion: task.repeatBase == RepeatBase.completion,
      anchor: task.seriesAnchor ?? due,
      currentDue: due,
      today: today,
    );
  }

  /// Writes the closed copy that keeps a done occurrence in history. It
  /// takes the task's place, tags and date, and points back at the series.
  Future<Task> _recordOccurrence(
      Task task, TaskStatus status, DateTime now) async {
    final tagIds =
        (await _tags.tagIdsForTasks([task.id]))[task.id] ?? const <String>[];
    return _tasks.create(TaskDraft(
      title: task.title,
      notes: task.notes,
      listId: task.listId,
      sectionId: task.sectionId,
      parentId: task.parentId,
      kind: task.kind,
      priority: task.priority,
      dueDate: task.dueDate,
      dueMinutes: task.dueMinutes,
      durationMinutes: task.durationMinutes,
      deadlineDate: task.deadlineDate,
      tagIds: tagIds,
      position: task.position,
      estimatedRounds: task.estimatedRounds,
      status: status,
      completedAt: now,
      seriesId: task.id,
    ));
  }

  /// Moves a repeating task to its next occurrence and reopens its closed
  /// subtasks. Returns the rows as they were, for undo.
  Future<List<Task>> _advance(Task task, RecurrenceStep step) async {
    final below = [
      for (final t in await _tasks.subtree(task.id))
        if (t.id != task.id && t.isClosed) t
    ];
    if (below.isNotEmpty) {
      await _tasks.updateMany([for (final t in below) t.id],
          const TaskPatch(
              status: TaskStatus.open, completedAt: Opt<DateTime?>(null)));
    }
    await _tasks.update(
        task.id,
        TaskPatch(
          dueDate: Opt(step.nextDue),
          rrule: Opt(step.rule.toRRule()),
          seriesAnchor: Opt(task.seriesAnchor ?? task.dueDate),
        ));
    return [task, ...below];
  }

  /// Moves a repeating task past its current occurrence without recording
  /// it as done. Returns the new date, or null when nothing follows.
  Future<Day?> skipOccurrence(String id) async {
    final task = await _tasks.get(id);
    if (task == null || !task.isOpen) return null;
    final step = _nextStep(task, _today);
    if (step == null) return null;
    final before = await _tasks.transaction(() => _advance(task, step));
    final fmt = _ref.read(fmtProvider);
    _pushUndo(
      _l10n.occurrenceSkipped(fmt.relativeDay(step.nextDue, today: _today)),
      before,
    );
    return step.nextDue;
  }

  Future<void> reopen(List<String> ids) async {
    final before =
        (await _tasks.getMany(ids)).where((t) => t.isClosed).toList();
    if (before.isEmpty) return;
    final targetIds = [for (final task in before) task.id];
    _ref.read(lingeringProvider.notifier).release(targetIds);
    await _tasks.updateMany(
        targetIds,
        const TaskPatch(
            status: TaskStatus.open, completedAt: Opt<DateTime?>(null)));
    _pushUndo(_digits(_l10n.tasksReopened(before.length)), before);
  }

  // --------------------------------------------------------------- fields

  /// Saves a title edit. Typing is not announced.
  Future<void> rename(String id, String title) =>
      _tasks.update(id, TaskPatch(title: title.trim()));

  Future<void> setNotes(String id, String notes) =>
      _tasks.update(id, TaskPatch(notes: notes));

  Future<void> setPriority(List<String> ids, Priority priority) async {
    final before = await _tasks.getMany(ids);
    if (before.isEmpty) return;
    await _tasks.updateMany(ids, TaskPatch(priority: priority));
    _pushUndo(_l10n.priorityChanged, before, silent: ids.length == 1);
  }

  /// Sets or clears the planned date, keeping the time unless [minutes]
  /// says otherwise. Postponing a recurring task moves only this occurrence;
  /// its pattern keeps its anchor. Clearing the date also ends the repeat,
  /// which cannot exist without one.
  Future<void> setDue(List<String> ids, Day? date,
      {Opt<int?>? minutes, String? message}) async {
    final before = await _tasks.getMany(ids);
    if (before.isEmpty) return;
    await _tasks.updateMany(
        ids,
        date == null
            ? const TaskPatch(
                dueDate: Opt(null),
                dueMinutes: Opt(null),
                durationMinutes: Opt(null),
                rrule: Opt(null),
                repeatBase: Opt(null),
                repeatCalendar: Opt(null),
                seriesAnchor: Opt(null),
              )
            : TaskPatch(dueDate: Opt(date), dueMinutes: minutes));
    final added = await _addDefaultReminders(await _tasks.getMany(ids),
        before: before);
    _pushUndo(
      message ?? (date == null ? _l10n.dateCleared : _l10n.dateChanged),
      before,
      silent: message == null && ids.length == 1,
      also: () => _clearReminders(added),
    );
  }

  /// Moves overdue tasks to today, keeping their times.
  Future<void> rescheduleToToday(List<String> ids) => setDue(ids, _today,
      message: _digits(_l10n.movedToToday(ids.length)));

  /// Writes a whole schedule: date, time, duration and repeat. When only the
  /// date of a repeating task changes, that occurrence moves and the pattern
  /// keeps its anchor; a new or changed repeat starts from the new date.
  Future<void> setSchedule(List<String> ids, Schedule schedule) async {
    final before = await _tasks.getMany(ids);
    if (before.isEmpty) return;
    final wanted = schedule.normalised;
    await _tasks.transaction(() async {
      for (final task in before) {
        final keepAnchor = wanted.repeats &&
            task.seriesAnchor != null &&
            Schedule.of(task).sameRepeat(wanted);
        await _tasks.update(
            task.id,
            TaskPatch(
              dueDate: Opt(wanted.date),
              dueMinutes: Opt(wanted.minutes),
              durationMinutes: Opt(wanted.durationMinutes),
              rrule: Opt(wanted.rule?.toRRule()),
              repeatBase: Opt(wanted.repeats ? wanted.base : null),
              repeatCalendar: Opt(wanted.repeats ? wanted.calendar : null),
              seriesAnchor: Opt(wanted.repeats
                  ? (keepAnchor ? task.seriesAnchor : wanted.date)
                  : null),
            ));
      }
    });
    final added = await _addDefaultReminders(await _tasks.getMany(ids),
        before: before);
    _pushUndo(
      wanted.date == null ? _l10n.dateCleared : _l10n.dateChanged,
      before,
      silent: ids.length == 1,
      also: () => _clearReminders(added),
    );
  }

  Future<void> setPinned(String id, bool pinned) async {
    final before = await _tasks.getMany([id]);
    await _tasks.update(id, TaskPatch(pinned: pinned));
    _pushUndo(pinned ? _l10n.taskPinned : _l10n.taskUnpinned, before,
        silent: true);
  }

  Future<void> setKind(String id, TaskKind kind) async {
    final before = await _tasks.getMany([id]);
    await _tasks.update(id, TaskPatch(kind: kind));
    _pushUndo(_l10n.taskChanged, before, silent: true);
  }

  Future<void> patch(String id, TaskPatch patch, {String? message}) async {
    final before = await _tasks.getMany([id]);
    await _tasks.update(id, patch);
    _pushUndo(message ?? _l10n.taskChanged, before, silent: message == null);
  }

  // ------------------------------------------------------------ reminders

  /// Replaces the reminders a person set on a task (at most five).
  Future<void> setReminders(String id, List<ReminderSpec> reminders) async {
    final before = [
      for (final r in await _tasks.remindersFor([id]))
        if (r.kind != ReminderKind.snooze && r.deletedAt == null) r.spec,
    ];
    await _tasks.setReminders(id, reminders);
    _undo.push(UndoEntry(
      message: _l10n.taskChanged,
      silent: true,
      undo: () => _tasks.setReminders(id, before),
    ));
  }

  /// Reminds again at [day] [minutes], replacing an earlier snooze.
  /// [message] announces it with an undo; without one it is silent.
  Future<void> snooze(String id, Day day, int minutes, {String? message}) async {
    final before = [
      for (final r in await _tasks.remindersFor([id]))
        if (r.kind == ReminderKind.snooze) r.spec,
    ];
    await _tasks.setSnooze(id, ReminderSpec.snooze(day, minutes));
    _undo.push(UndoEntry(
      message: message ?? _l10n.taskChanged,
      silent: message == null,
      undo: () => _tasks.setSnooze(id, before.isEmpty ? null : before.first),
    ));
  }

  /// Gives tasks that have just got a time, and have no reminders, the
  /// default reminder from Settings. Returns the ids it changed.
  Future<List<String>> _addDefaultReminders(List<Task> tasks,
      {List<Task> before = const []}) async {
    final offset = _ref.read(settingsProvider).defaultReminderOffset;
    if (offset == null) return const [];
    final hadTime = {
      for (final t in before)
        if (t.dueMinutes != null) t.id,
    };
    final candidates = [
      for (final t in tasks)
        if (t.hasTime && t.isOpen && !t.isNote && !hadTime.contains(t.id)) t.id,
    ];
    if (candidates.isEmpty) return const [];
    final existing = {
      for (final r in await _tasks.remindersFor(candidates))
        if (r.kind != ReminderKind.snooze && r.deletedAt == null) r.taskId,
    };
    final added = <String>[];
    for (final id in candidates) {
      if (existing.contains(id)) continue;
      await _tasks.setReminders(id, [ReminderSpec.relative(offset)]);
      added.add(id);
    }
    return added;
  }

  Future<void> _clearReminders(List<String> ids) async {
    for (final id in ids) {
      await _tasks.setReminders(id, const []);
    }
  }

  // ----------------------------------------------------------------- tags

  Future<void> setTags(String taskId, List<String> tagIds) async {
    final before = (await _tags.tagIdsForTasks([taskId]))[taskId] ?? const [];
    await _tags.setTaskTags(taskId, tagIds);
    _undo.push(UndoEntry(
      message: _l10n.tagsChanged,
      silent: true,
      undo: () => _tags.setTaskTags(taskId, before),
    ));
  }

  Future<void> addTag(List<String> taskIds, String tagId) async {
    final before = await _tags.tagIdsForTasks(taskIds);
    final changed = [
      for (final id in taskIds)
        if (!(before[id] ?? const []).contains(tagId)) id
    ];
    if (changed.isEmpty) return;
    await _tags.addTagToTasks(tagId, changed);
    _undo.push(UndoEntry(
      message: _l10n.tagsChanged,
      undo: () => _tags.removeTagFromTasks(tagId, changed),
    ));
  }

  Future<void> removeTag(List<String> taskIds, String tagId) async {
    final before = await _tags.tagIdsForTasks(taskIds);
    final changed = [
      for (final id in taskIds)
        if ((before[id] ?? const []).contains(tagId)) id
    ];
    if (changed.isEmpty) return;
    await _tags.removeTagFromTasks(tagId, changed);
    _undo.push(UndoEntry(
      message: _l10n.tagsChanged,
      undo: () => _tags.addTagToTasks(tagId, changed),
    ));
  }

  // --------------------------------------------------------------- moving

  /// Moves tasks, with everything under them, to another list or section.
  Future<void> moveToList(List<String> ids, TaskList list,
      {String? sectionId}) async {
    final moving = <String, Task>{};
    for (final id in ids) {
      for (final task in await _tasks.subtree(id)) {
        moving[task.id] = task;
      }
    }
    if (moving.isEmpty) return;
    var position = await _tasks.lastPosition(list.id);
    final now = _now;
    final after = <Task>[];
    for (final task in moving.values) {
      final parentMoves = task.parentId != null && moving.containsKey(task.parentId);
      if (parentMoves) {
        after.add(task.copyWith(
            listId: list.id, sectionId: Opt(sectionId), updatedAt: now));
      } else {
        position = Positions.after(position);
        after.add(task.copyWith(
          listId: list.id,
          sectionId: Opt(sectionId),
          parentId: const Opt(null),
          position: position,
          updatedAt: now,
        ));
      }
    }
    await _tasks.putAll(after);
    _pushUndo(_l10n.movedToList(list.name), moving.values.toList());
  }

  /// Places [taskId] between two neighbours within a parent and section.
  /// Either neighbour may be null (the start or the end of the group).
  Future<void> reorder({
    required String taskId,
    required String? parentId,
    required String? sectionId,
    Task? before,
    Task? after,
  }) async {
    final task = await _tasks.get(taskId);
    if (task == null) return;
    var beforePosition = before?.position;
    var afterPosition = after?.position;

    if (Positions.exhausted(beforePosition, afterPosition)) {
      // The gap has run out: spread the siblings evenly and try again.
      final siblings = (await _tasks.find(TaskQuery(
        listId: task.listId,
        parentId: parentId,
        rootsOnly: parentId == null,
      )))
          .map((item) => item.task)
          .where((t) => t.id != taskId)
          .toList();
      final spread = Positions.spread(siblings.length);
      final now = _now;
      await _tasks.putAll([
        for (var i = 0; i < siblings.length; i++)
          siblings[i].copyWith(position: spread[i], updatedAt: now)
      ]);
      for (var i = 0; i < siblings.length; i++) {
        if (siblings[i].id == before?.id) beforePosition = spread[i];
        if (siblings[i].id == after?.id) afterPosition = spread[i];
      }
    }

    final snapshot = await _subtreeSnapshot(taskId);
    final sectionChanged = task.sectionId != sectionId;
    await _tasks.update(
        taskId,
        TaskPatch(
          parentId: Opt(parentId),
          sectionId: Opt(sectionId),
          position: Positions.between(beforePosition, afterPosition),
        ));
    if (sectionChanged) {
      // Subtasks follow their parent into the section.
      final descendants = [
        for (final t in snapshot)
          if (t.id != taskId) t.id
      ];
      await _tasks.updateMany(descendants, TaskPatch(sectionId: Opt(sectionId)));
    }
    _pushUndo(_l10n.taskMoved, snapshot, silent: true);
  }

  Future<List<Task>> _subtreeSnapshot(String id) => _tasks.subtree(id);

  /// Makes [taskId] a subtask of [newParentId]. Returns false when that
  /// would nest deeper than four levels.
  Future<bool> indent(String taskId, String newParentId) async {
    final task = await _tasks.get(taskId);
    final parent = await _tasks.get(newParentId);
    if (task == null || parent == null || task.id == parent.id) return false;
    final rootId = await _rootOf(parent);
    final parentTree = await _tasks.subtree(rootId);
    final parentOf = {for (final t in parentTree) t.id: t.parentId};
    final ownTree = await _tasks.subtree(taskId);
    if (ownTree.any((t) => t.id == newParentId)) return false; // no cycles
    final childrenOf = <String, List<String>>{};
    for (final t in ownTree) {
      if (t.parentId != null) {
        childrenOf.putIfAbsent(t.parentId!, () => []).add(t.id);
      }
    }
    final newDepth = depthOf(newParentId, parentOf) + 1;
    if (newDepth + heightOf(taskId, childrenOf) > maxSubtaskDepth) return false;

    final position =
        Positions.after(await _tasks.lastPosition(parent.listId, parentId: parent.id));
    await _tasks.update(
        taskId,
        TaskPatch(
          parentId: Opt(parent.id),
          listId: parent.listId,
          sectionId: Opt(parent.sectionId),
          position: position,
        ));
    final descendants = [
      for (final t in ownTree)
        if (t.id != taskId) t.id
    ];
    await _tasks.updateMany(descendants,
        TaskPatch(listId: parent.listId, sectionId: Opt(parent.sectionId)));
    _pushUndo(_l10n.taskMoved, ownTree, silent: true);
    return true;
  }

  /// Moves [taskId] one level up, to sit right after its former parent.
  Future<bool> outdent(String taskId) async {
    final task = await _tasks.get(taskId);
    final parentId = task?.parentId;
    if (task == null || parentId == null) return false;
    final parent = await _tasks.get(parentId);
    if (parent == null) return false;
    final siblings = (await _tasks.find(TaskQuery(
      listId: parent.listId,
      parentId: parent.parentId,
      rootsOnly: parent.parentId == null,
    )))
        .map((item) => item.task)
        .toList()
      ..sort((a, b) => a.position.compareTo(b.position));
    final index = siblings.indexWhere((t) => t.id == parent.id);
    final next = index >= 0 && index + 1 < siblings.length
        ? siblings[index + 1].position
        : null;
    await _tasks.update(
        taskId,
        TaskPatch(
          parentId: Opt(parent.parentId),
          position: Positions.between(parent.position, next),
        ));
    _pushUndo(_l10n.taskMoved, [task], silent: true);
    return true;
  }

  // ------------------------------------------------------------- deleting

  /// Moves tasks, with everything under them, to the Trash.
  Future<void> delete(List<String> ids) async {
    final doomed = <String, Task>{};
    for (final id in ids) {
      for (final task in await _tasks.subtree(id)) {
        if (!task.isDeleted) doomed[task.id] = task;
      }
    }
    if (doomed.isEmpty) return;
    await _tasks.updateMany(
        doomed.keys.toList(), TaskPatch(deletedAt: Opt(_now)));
    final openTask = _ref.read(openTaskProvider);
    if (openTask != null && doomed.containsKey(openTask)) {
      _ref.read(openTaskProvider.notifier).close();
    }
    _ref.read(selectionProvider.notifier).clear();
    final count = ids.where(doomed.containsKey).length;
    _pushUndo(
      count == 1 ? _l10n.deletedInfo : _digits(_l10n.tasksDeleted(count)),
      doomed.values.toList(),
    );
  }

  /// Brings tasks back from the Trash together with the subtasks that were
  /// deleted with them. A task whose list is gone returns to the Inbox.
  Future<void> restore(List<String> ids) async {
    final lists = _ref.read(listsByIdProvider);
    final before = <Task>[];
    final after = <Task>[];
    final now = _now;
    for (final id in ids) {
      final root = await _tasks.get(id);
      if (root == null || root.deletedAt == null) continue;
      final tree = await _tasks.subtree(id, includeDeleted: true);
      final listAlive = lists.containsKey(root.listId);
      final parent =
          root.parentId == null ? null : await _tasks.get(root.parentId!);
      for (final task in tree) {
        if (task.deletedAt != root.deletedAt) continue;
        before.add(task);
        var restored =
            task.copyWith(deletedAt: const Opt(null), updatedAt: now);
        if (!listAlive) {
          restored = restored.copyWith(
              listId: inboxListId, sectionId: const Opt(null));
        }
        if (task.id == root.id && (parent == null || parent.isDeleted)) {
          restored = restored.copyWith(parentId: const Opt(null));
        }
        after.add(restored);
      }
    }
    if (after.isEmpty) return;
    await _tasks.putAll(after);
    _ref.read(selectionProvider.notifier).clear();
    _pushUndo(_digits(_l10n.tasksRestored(ids.length)), before);
  }

  /// Removes tasks from the Trash for good. This cannot be undone.
  Future<void> deleteForever(List<String> ids) async {
    final all = <String>{};
    for (final id in ids) {
      for (final task in await _tasks.subtree(id, includeDeleted: true)) {
        all.add(task.id);
      }
    }
    await _tasks.hardDelete(all.toList());
    _ref.read(selectionProvider.notifier).clear();
  }

  Future<void> emptyTrash() async {
    final trashed = await _tasks.find(const TaskQuery(trashed: true));
    await deleteForever([for (final item in trashed) item.id]);
  }
}
