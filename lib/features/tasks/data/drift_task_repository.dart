import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/text/normalise.dart';
import '../../../core/text/positions.dart';
import '../../../core/time/clock.dart';
import '../../../core/time/day.dart';
import '../domain/task.dart';
import '../domain/task_repository.dart';

typedef IdGenerator = String Function();

class DriftTaskRepository implements TaskRepository {
  DriftTaskRepository(this._db, this._clock, this._newId);

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _newId;

  /// Per-row extras computed in the same statement, so a list needs one query.
  static const _extras = '''
    (SELECT group_concat(tt.tag_id) FROM task_tags tt
       WHERE tt.task_id = t.id AND tt.deleted_at IS NULL) AS x_tag_ids,
    (SELECT count(*) FROM tasks c
       WHERE c.parent_id = t.id AND c.deleted_at IS NULL AND c.kind = 'task') AS x_sub_total,
    (SELECT count(*) FROM tasks c
       WHERE c.parent_id = t.id AND c.deleted_at IS NULL AND c.kind = 'task'
         AND c.status <> 'open') AS x_sub_done,
    (SELECT count(*) FROM reminders r
       WHERE r.task_id = t.id AND r.deleted_at IS NULL AND r.kind <> 'snooze') AS x_reminders,
    (SELECT count(*) FROM attachments a
       WHERE a.task_id = t.id AND a.deleted_at IS NULL) AS x_attachments
  ''';

  Set<ResultSetImplementation<dynamic, dynamic>> get _reads =>
      {_db.tasks, _db.taskTags, _db.reminders, _db.attachments, _db.taskLists};

  Selectable<TaskItem> _select(TaskQuery q) {
    final where = <String>[];
    final args = <Variable<Object>>[];

    if (q.trashed) {
      where.add('t.deleted_at IS NOT NULL');
      // Only the top of each deleted subtree; children follow their parent.
      where.add('(t.parent_id IS NULL OR NOT EXISTS (SELECT 1 FROM tasks p '
          'WHERE p.id = t.parent_id AND p.deleted_at IS NOT NULL))');
    } else {
      where.add('t.deleted_at IS NULL');
    }
    if (q.listId != null) {
      where.add('t.list_id = ?');
      args.add(Variable.withString(q.listId!));
    } else if (!q.includeArchivedLists && !q.trashed) {
      where.add('t.list_id NOT IN (SELECT l.id FROM lists l '
          'WHERE l.archived = 1 OR l.deleted_at IS NOT NULL)');
    }
    if (q.sectionId != null) {
      where.add('t.section_id = ?');
      args.add(Variable.withString(q.sectionId!));
    }
    if (q.parentId != null) {
      where.add('t.parent_id = ?');
      args.add(Variable.withString(q.parentId!));
    }
    if (q.rootsOnly) where.add('t.parent_id IS NULL');
    if (q.tagId != null) {
      where.add('EXISTS (SELECT 1 FROM task_tags tt WHERE tt.task_id = t.id '
          'AND tt.tag_id = ? AND tt.deleted_at IS NULL)');
      args.add(Variable.withString(q.tagId!));
    }
    final statuses = q.statuses;
    if (statuses != null) {
      if (statuses.isEmpty) {
        where.add('0');
      } else {
        where.add('t.status IN (${List.filled(statuses.length, '?').join(', ')})');
        args.addAll(statuses.map((s) => Variable.withString(s.name)));
      }
    }
    if (q.dueFrom != null) {
      where.add('t.due_date >= ?');
      args.add(Variable.withString(q.dueFrom!.toIso()));
    }
    if (q.dueTo != null) {
      where.add('t.due_date <= ?');
      args.add(Variable.withString(q.dueTo!.toIso()));
    }
    if (q.hasDueDate != null) {
      where.add(q.hasDueDate! ? 't.due_date IS NOT NULL' : 't.due_date IS NULL');
    }
    if (q.completedFrom != null) {
      where.add('t.completed_at >= ?');
      args.add(Variable.withInt(q.completedFrom!.toUtc().millisecondsSinceEpoch));
    }
    if (q.completedTo != null) {
      where.add('t.completed_at < ?');
      args.add(Variable.withInt(q.completedTo!.toUtc().millisecondsSinceEpoch));
    }
    if (q.seriesId != null) {
      where.add('t.series_id = ?');
      args.add(Variable.withString(q.seriesId!));
    }
    if (q.closedDueFrom != null || q.closedSince != null) {
      final either = <String>["t.status = 'open'"];
      if (q.closedDueFrom != null) {
        either.add('t.due_date >= ?');
        args.add(Variable.withString(q.closedDueFrom!.toIso()));
      }
      if (q.closedSince != null) {
        either.add('t.completed_at >= ?');
        args.add(
            Variable.withInt(q.closedSince!.toUtc().millisecondsSinceEpoch));
      }
      where.add('(${either.join(' OR ')})');
    }
    final ids = q.ids;
    if (ids != null) {
      if (ids.isEmpty) {
        where.add('0');
      } else {
        where.add('t.id IN (${List.filled(ids.length, '?').join(', ')})');
        args.addAll(ids.map(Variable.withString));
      }
    }
    final text = q.text;
    if (text != null) {
      for (final term in searchTerms(text)) {
        where.add("t.search_text LIKE ? ESCAPE '\\'");
        args.add(Variable.withString('%${_escapeLike(term)}%'));
      }
    }

    final limit = q.limit == null ? '' : ' LIMIT ${q.limit}';
    final sql = 'SELECT t.*, $_extras FROM tasks t '
        'WHERE ${where.join(' AND ')} '
        'ORDER BY t.position, t.created_at$limit';

    return _db
        .customSelect(sql, variables: args, readsFrom: _reads)
        .map(_toItem);
  }

  static String _escapeLike(String term) => term
      .replaceAll('\\', '\\\\')
      .replaceAll('%', '\\%')
      .replaceAll('_', '\\_');

  TaskItem _toItem(QueryRow row) {
    final tagIds = row.read<String?>('x_tag_ids');
    return TaskItem(
      task: _db.tasks.map(row.data),
      tagIds: tagIds == null || tagIds.isEmpty ? const [] : tagIds.split(','),
      subtaskTotal: row.read<int>('x_sub_total'),
      subtaskDone: row.read<int>('x_sub_done'),
      reminderCount: row.read<int>('x_reminders'),
      attachmentCount: row.read<int>('x_attachments'),
    );
  }

  @override
  Future<T> transaction<T>(Future<T> Function() action) =>
      _db.transaction(action);

  @override
  Stream<List<TaskItem>> watch(TaskQuery query) => _select(query).watch();

  @override
  Future<List<TaskItem>> find(TaskQuery query) => _select(query).get();

  @override
  Stream<TaskItem?> watchTask(String id) => _db
      .customSelect(
        'SELECT t.*, $_extras FROM tasks t WHERE t.id = ?',
        variables: [Variable.withString(id)],
        readsFrom: _reads,
      )
      .map(_toItem)
      .watchSingleOrNull();

  @override
  Future<Task?> get(String id) =>
      (_db.select(_db.tasks)..where((t) => t.id.equals(id))).getSingleOrNull();

  @override
  Future<List<Task>> getMany(List<String> ids) {
    if (ids.isEmpty) return Future.value(const []);
    return (_db.select(_db.tasks)..where((t) => t.id.isIn(ids))).get();
  }

  @override
  Future<List<Task>> subtree(String rootId, {bool includeDeleted = false}) =>
      _db
          .customSelect(
        'WITH RECURSIVE sub(id) AS ('
        '  SELECT ? UNION ALL '
        '  SELECT c.id FROM tasks c JOIN sub ON c.parent_id = sub.id'
        '${includeDeleted ? '' : ' WHERE c.deleted_at IS NULL'}'
        ') SELECT t.* FROM tasks t JOIN sub ON t.id = sub.id',
        variables: [Variable.withString(rootId)],
        readsFrom: {_db.tasks},
      )
      .map((row) => _db.tasks.map(row.data))
      .get();

  @override
  Stream<TaskCounts> watchCounts(Day today) {
    const open = "t.deleted_at IS NULL AND t.status = 'open' AND t.kind = 'task'";
    const live = 't.list_id NOT IN (SELECT l.id FROM lists l '
        'WHERE l.archived = 1 OR l.deleted_at IS NOT NULL)';
    final iso = today.toIso();
    return _db
        .customSelect(
          "SELECT 'list' AS k, t.list_id AS id, count(*) AS n FROM tasks t "
          'WHERE $open GROUP BY t.list_id '
          "UNION ALL SELECT 'tag', tt.tag_id, count(*) FROM task_tags tt "
          'JOIN tasks t ON t.id = tt.task_id '
          'WHERE tt.deleted_at IS NULL AND $open AND $live GROUP BY tt.tag_id '
          "UNION ALL SELECT 'today', '', count(*) FROM tasks t "
          'WHERE $open AND $live AND t.due_date <= ? '
          "UNION ALL SELECT 'overdue', '', count(*) FROM tasks t "
          'WHERE $open AND $live AND t.due_date < ?',
          variables: [Variable.withString(iso), Variable.withString(iso)],
          readsFrom: {_db.tasks, _db.taskTags, _db.taskLists},
        )
        .watch()
        .map((rows) {
      final byList = <String, int>{};
      final byTag = <String, int>{};
      var todayCount = 0;
      var overdue = 0;
      for (final row in rows) {
        final n = row.read<int>('n');
        switch (row.read<String>('k')) {
          case 'list':
            byList[row.read<String>('id')] = n;
          case 'tag':
            byTag[row.read<String>('id')] = n;
          case 'today':
            todayCount = n;
          case 'overdue':
            overdue = n;
        }
      }
      return TaskCounts(
          byList: byList, byTag: byTag, today: todayCount, overdue: overdue);
    });
  }

  static String _searchText(String title, String notes) =>
      normaliseForSearch('$title $notes');

  @override
  Future<Task> create(TaskDraft draft) {
    return _db.transaction(() async {
      final now = _clock.nowUtc();
      final position = draft.position ??
          Positions.after(await _lastPositionOrNull(draft.listId,
              parentId: draft.parentId));
      final task = Task(
        id: draft.id ?? _newId(),
        listId: draft.listId,
        sectionId: draft.sectionId,
        parentId: draft.parentId,
        title: draft.title,
        notes: draft.notes,
        kind: draft.kind,
        status: draft.status,
        completedAt: draft.status == TaskStatus.open ? null : draft.completedAt,
        seriesId: draft.seriesId,
        priority: draft.priority,
        dueDate: draft.dueDate,
        dueMinutes: draft.dueDate == null ? null : draft.dueMinutes,
        durationMinutes: draft.durationMinutes,
        deadlineDate: draft.deadlineDate,
        rrule: draft.rrule,
        repeatBase: draft.rrule == null
            ? null
            : (draft.repeatBase ?? RepeatBase.dueDate),
        repeatCalendar: draft.rrule == null ? null : draft.repeatCalendar,
        seriesAnchor: draft.rrule == null ? null : draft.dueDate,
        position: position,
        pinned: draft.pinned,
        persistentReminder: draft.persistentReminder,
        estimatedRounds: draft.estimatedRounds,
        searchText: _searchText(draft.title, draft.notes),
        createdAt: now,
        updatedAt: now,
      );
      await _db.into(_db.tasks).insert(task.toInsertable());
      for (final tagId in draft.tagIds.toSet()) {
        await _db.into(_db.taskTags).insert(TaskTagsCompanion.insert(
              id: _newId(),
              createdAt: now,
              updatedAt: now,
              taskId: task.id,
              tagId: tagId,
            ));
      }
      for (final spec in draft.reminders) {
        await _insertReminder(task.id, spec, now);
      }
      return task;
    });
  }

  @override
  Future<void> update(String id, TaskPatch patch) => updateMany([id], patch);

  @override
  Future<void> updateMany(List<String> ids, TaskPatch patch) {
    if (ids.isEmpty) return Future.value();
    return _db.transaction(() async {
      final now = _clock.nowUtc();
      final current = await getMany(ids);
      for (final task in current) {
        var next = task.apply(patch).copyWith(updatedAt: now);
        if (next.dueDate == null && next.dueMinutes != null) {
          next = next.copyWith(dueMinutes: const Opt(null));
        }
        if (patch.title != null || patch.notes != null) {
          next = next.copyWith(searchText: _searchText(next.title, next.notes));
        }
        await (_db.update(_db.tasks)..where((t) => t.id.equals(task.id)))
            .write(next.toInsertable());
      }
    });
  }

  @override
  Future<void> putAll(List<Task> tasks) {
    if (tasks.isEmpty) return Future.value();
    return _db.batch((batch) {
      batch.insertAllOnConflictUpdate(
          _db.tasks, [for (final task in tasks) task.toInsertable()]);
    });
  }

  @override
  Future<void> hardDelete(List<String> ids) {
    if (ids.isEmpty) return Future.value();
    return _db.transaction(() async {
      for (final chunk in _chunks(ids)) {
        await (_db.delete(_db.taskTags)..where((t) => t.taskId.isIn(chunk))).go();
        await (_db.delete(_db.reminders)..where((t) => t.taskId.isIn(chunk))).go();
        await (_db.delete(_db.attachments)..where((t) => t.taskId.isIn(chunk)))
            .go();
        await (_db.delete(_db.tasks)..where((t) => t.id.isIn(chunk))).go();
      }
    });
  }

  @override
  Future<int> purgeDeletedBefore(DateTime cutoff) async {
    final rows = await (_db.selectOnly(_db.tasks)
          ..addColumns([_db.tasks.id])
          ..where(_db.tasks.deletedAt
              .isSmallerThanValue(cutoff.toUtc().millisecondsSinceEpoch)))
        .get();
    final ids = [for (final row in rows) row.read(_db.tasks.id)!];
    await hardDelete(ids);
    return ids.length;
  }

  Future<double?> _lastPositionOrNull(String listId, {String? parentId}) async {
    final max = _db.tasks.position.max();
    final query = _db.selectOnly(_db.tasks)
      ..addColumns([max])
      ..where(_db.tasks.listId.equals(listId) &
          _db.tasks.deletedAt.isNull() &
          (parentId == null
              ? _db.tasks.parentId.isNull()
              : _db.tasks.parentId.equals(parentId)));
    final row = await query.getSingleOrNull();
    return row?.read(max);
  }

  @override
  Future<double> lastPosition(String listId, {String? parentId}) async =>
      await _lastPositionOrNull(listId, parentId: parentId) ?? 0;

  // ------------------------------------------------------------- reminders

  @override
  Stream<List<Reminder>> watchReminders(String taskId) =>
      (_db.select(_db.reminders)
            ..where((r) => r.taskId.equals(taskId) & r.deletedAt.isNull())
            ..orderBy([(r) => OrderingTerm.asc(r.createdAt)]))
          .watch();

  @override
  Future<List<Reminder>> remindersFor(List<String> taskIds) async {
    if (taskIds.isEmpty) return const [];
    final result = <Reminder>[];
    for (final chunk in _chunks(taskIds)) {
      result.addAll(await (_db.select(_db.reminders)
            ..where((r) => r.taskId.isIn(chunk) & r.deletedAt.isNull()))
          .get());
    }
    return result;
  }

  @override
  Future<List<Task>> reminderCandidates() => (_db.select(_db.tasks)
        ..where((t) =>
            t.deletedAt.isNull() &
            t.status.equalsValue(TaskStatus.open) &
            t.kind.equalsValue(TaskKind.task) &
            (t.dueDate.isNotNull() |
                existsQuery(_db.selectOnly(_db.reminders)
                  ..addColumns([_db.reminders.id])
                  ..where(_db.reminders.taskId.equalsExp(t.id) &
                      _db.reminders.deletedAt.isNull())))))
      .get();

  @override
  Stream<void> watchReminderInputs() => _db.tableUpdates(
      TableUpdateQuery.onAllTables([_db.tasks, _db.reminders]));

  Future<void> _insertReminder(String taskId, ReminderSpec spec, DateTime now) =>
      _db.into(_db.reminders).insert(Reminder(
            id: _newId(),
            taskId: taskId,
            kind: spec.kind,
            offsetMinutes: spec.offsetMinutes,
            atDate: spec.atDate,
            atMinutes: spec.atMinutes,
            createdAt: now,
            updatedAt: now,
          ).toInsertable());

  @override
  Future<void> setReminders(String taskId, List<ReminderSpec> reminders) {
    return _db.transaction(() async {
      final now = _clock.nowUtc();
      await _retireReminders(taskId, now, snooze: false);
      for (final spec in reminders.toSet().take(5)) {
        await _insertReminder(taskId, spec, now);
      }
      await _touch(taskId, now);
    });
  }

  @override
  Future<void> setSnooze(String taskId, ReminderSpec? snooze) {
    return _db.transaction(() async {
      final now = _clock.nowUtc();
      await _retireReminders(taskId, now, snooze: true);
      if (snooze != null) await _insertReminder(taskId, snooze, now);
      await _touch(taskId, now);
    });
  }

  /// Tombstones a task's reminders: either its snooze or everything else.
  Future<void> _retireReminders(String taskId, DateTime now,
      {required bool snooze}) {
    final isSnooze = _db.reminders.kind.equalsValue(ReminderKind.snooze);
    return (_db.update(_db.reminders)
          ..where((r) =>
              r.taskId.equals(taskId) &
              r.deletedAt.isNull() &
              (snooze ? isSnooze : isSnooze.not())))
        .write(RemindersCompanion(
            deletedAt: Value(now), updatedAt: Value(now)));
  }

  /// Stamps the task so watchers of its row (and the reminder planner) wake.
  Future<void> _touch(String taskId, DateTime now) =>
      (_db.update(_db.tasks)..where((t) => t.id.equals(taskId)))
          .write(TasksCompanion(updatedAt: Value(now)));

  /// SQLite caps bound variables per statement; stay well under it.
  static Iterable<List<String>> _chunks(List<String> ids) sync* {
    const size = 500;
    for (var i = 0; i < ids.length; i += size) {
      yield ids.sublist(i, i + size > ids.length ? ids.length : i + size);
    }
  }
}
