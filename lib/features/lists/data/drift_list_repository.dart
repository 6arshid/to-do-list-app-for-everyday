import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/text/positions.dart';
import '../../../core/time/clock.dart';
import '../../tasks/domain/task.dart';
import '../domain/list_repository.dart';
import '../domain/task_list.dart';

class DriftListRepository implements ListRepository {
  DriftListRepository(this._db, this._clock, this._newId);

  final AppDatabase _db;
  final Clock _clock;
  final String Function() _newId;

  @override
  Stream<List<TaskList>> watchLists() => (_db.select(_db.taskLists)
        ..where((l) => l.deletedAt.isNull())
        ..orderBy([(l) => OrderingTerm.asc(l.position)]))
      .watch();

  @override
  Future<List<TaskList>> getLists() => (_db.select(_db.taskLists)
        ..where((l) => l.deletedAt.isNull())
        ..orderBy([(l) => OrderingTerm.asc(l.position)]))
      .get();

  @override
  Future<TaskList?> getList(String id) =>
      (_db.select(_db.taskLists)..where((l) => l.id.equals(id)))
          .getSingleOrNull();

  @override
  Stream<List<Folder>> watchFolders() => (_db.select(_db.folders)
        ..where((f) => f.deletedAt.isNull())
        ..orderBy([(f) => OrderingTerm.asc(f.position)]))
      .watch();

  @override
  Stream<List<Section>> watchSections(String listId) =>
      (_db.select(_db.sections)
            ..where((s) => s.listId.equals(listId) & s.deletedAt.isNull())
            ..orderBy([(s) => OrderingTerm.asc(s.position)]))
          .watch();

  @override
  Stream<List<Section>> watchAllSections() => (_db.select(_db.sections)
        ..where((s) => s.deletedAt.isNull())
        ..orderBy([(s) => OrderingTerm.asc(s.position)]))
      .watch();

  @override
  Future<List<Section>> getSections(String listId) =>
      (_db.select(_db.sections)
            ..where((s) => s.listId.equals(listId) & s.deletedAt.isNull())
            ..orderBy([(s) => OrderingTerm.asc(s.position)]))
          .get();

  @override
  Future<void> ensureInbox(String name) async {
    final existing = await getList(inboxListId);
    final now = _clock.nowUtc();
    if (existing == null) {
      await _db.into(_db.taskLists).insert(TaskList(
            id: inboxListId,
            name: name,
            color: 'slate',
            position: 0,
            groupMode: GroupMode.none,
            createdAt: now,
            updatedAt: now,
          ).toInsertable());
    } else if (existing.deletedAt != null || existing.archived) {
      // The Inbox can never be deleted or archived; repair it if a restore
      // or merge left it that way.
      await (_db.update(_db.taskLists)..where((l) => l.id.equals(inboxListId)))
          .write(TaskListsCompanion(
        deletedAt: const Value(null),
        archived: const Value(false),
        updatedAt: Value(now),
      ));
    }
  }

  Future<double> _nextListPosition() async {
    final max = _db.taskLists.position.max();
    final row = await (_db.selectOnly(_db.taskLists)..addColumns([max]))
        .getSingleOrNull();
    return Positions.after(row?.read(max));
  }

  @override
  Future<TaskList> createList({
    required String name,
    String color = 'firoozeh',
    String? emoji,
    String? folderId,
    ListKind kind = ListKind.regular,
    String? id,
  }) async {
    final now = _clock.nowUtc();
    final list = TaskList(
      id: id ?? _newId(),
      name: name,
      color: color,
      emoji: emoji,
      folderId: folderId,
      position: await _nextListPosition(),
      kind: kind,
      createdAt: now,
      updatedAt: now,
    );
    await _db.into(_db.taskLists).insert(list.toInsertable());
    return list;
  }

  @override
  Future<void> saveList(TaskList list) =>
      (_db.update(_db.taskLists)..where((l) => l.id.equals(list.id))).write(list
          .copyWith(
            updatedAt: _clock.nowUtc(),
            // The Inbox stays visible whatever is asked.
            archived: list.isInbox ? false : list.archived,
          )
          .toInsertable());

  @override
  Future<void> deleteList(String id) {
    if (id == inboxListId) return Future.value();
    return _db.transaction(() async {
      final now = _clock.nowUtc();
      await (_db.update(_db.taskLists)..where((l) => l.id.equals(id))).write(
          TaskListsCompanion(deletedAt: Value(now), updatedAt: Value(now)));
      await (_db.update(_db.tasks)
            ..where((t) => t.listId.equals(id) & t.deletedAt.isNull()))
          .write(TasksCompanion(deletedAt: Value(now), updatedAt: Value(now)));
    });
  }

  @override
  Future<void> restoreList(String id) {
    return _db.transaction(() async {
      final list = await getList(id);
      final deletedAt = list?.deletedAt;
      if (list == null || deletedAt == null) return;
      final now = _clock.nowUtc();
      await (_db.update(_db.taskLists)..where((l) => l.id.equals(id))).write(
          TaskListsCompanion(
              deletedAt: const Value(null), updatedAt: Value(now)));
      // Bring back the tasks that went to Trash together with the list.
      await (_db.update(_db.tasks)
            ..where((t) =>
                t.listId.equals(id) &
                t.deletedAt.equals(deletedAt.millisecondsSinceEpoch)))
          .write(TasksCompanion(
              deletedAt: const Value(null), updatedAt: Value(now)));
    });
  }

  @override
  Future<TaskList> duplicateList(String id, String newName) {
    return _db.transaction(() async {
      final source = await getList(id);
      if (source == null) throw StateError('No list $id');
      final now = _clock.nowUtc();
      final copy = TaskList(
        id: _newId(),
        name: newName,
        color: source.color,
        emoji: source.emoji,
        folderId: source.folderId,
        position: await _nextListPosition(),
        kind: source.kind,
        viewMode: source.viewMode,
        sortMode: source.sortMode,
        groupMode: source.groupMode,
        showCompleted: source.showCompleted,
        createdAt: now,
        updatedAt: now,
      );
      await _db.into(_db.taskLists).insert(copy.toInsertable());

      final sectionIds = <String, String>{};
      for (final section in await getSections(id)) {
        final newId = _newId();
        sectionIds[section.id] = newId;
        await _db.into(_db.sections).insert(Section(
              id: newId,
              listId: copy.id,
              name: section.name,
              position: section.position,
              collapsed: section.collapsed,
              createdAt: now,
              updatedAt: now,
            ).toInsertable());
      }

      final tasks = await (_db.select(_db.tasks)
            ..where((t) =>
                t.listId.equals(id) &
                t.deletedAt.isNull() &
                t.status.equalsValue(TaskStatus.open)))
          .get();
      final taskIds = {for (final task in tasks) task.id: _newId()};
      for (final task in tasks) {
        final parent = task.parentId;
        await _db.into(_db.tasks).insert(Task(
              id: taskIds[task.id]!,
              listId: copy.id,
              sectionId: sectionIds[task.sectionId],
              // A subtask whose parent was not copied (already done) becomes
              // a top-level task.
              parentId: parent == null ? null : taskIds[parent],
              title: task.title,
              notes: task.notes,
              kind: task.kind,
              priority: task.priority,
              dueDate: task.dueDate,
              dueMinutes: task.dueMinutes,
              durationMinutes: task.durationMinutes,
              deadlineDate: task.deadlineDate,
              rrule: task.rrule,
              repeatBase: task.repeatBase,
              repeatCalendar: task.repeatCalendar,
              seriesAnchor: task.seriesAnchor,
              position: task.position,
              pinned: task.pinned,
              persistentReminder: task.persistentReminder,
              estimatedRounds: task.estimatedRounds,
              searchText: task.searchText,
              createdAt: now,
              updatedAt: now,
            ).toInsertable());
      }
      if (taskIds.isNotEmpty) {
        final links = await (_db.select(_db.taskTags)
              ..where((l) => l.deletedAt.isNull()))
            .get();
        for (final link in links) {
          final newTaskId = taskIds[link.taskId];
          if (newTaskId == null) continue;
          await _db.into(_db.taskTags).insert(TaskTagsCompanion.insert(
                id: _newId(),
                createdAt: now,
                updatedAt: now,
                taskId: newTaskId,
                tagId: link.tagId,
              ));
        }
      }
      return copy;
    });
  }

  @override
  Future<Folder> createFolder(String name) async {
    final max = _db.folders.position.max();
    final row = await (_db.selectOnly(_db.folders)..addColumns([max]))
        .getSingleOrNull();
    final now = _clock.nowUtc();
    final folder = Folder(
      id: _newId(),
      name: name,
      position: Positions.after(row?.read(max)),
      createdAt: now,
      updatedAt: now,
    );
    await _db.into(_db.folders).insert(folder.toInsertable());
    return folder;
  }

  @override
  Future<void> saveFolder(Folder folder) =>
      (_db.update(_db.folders)..where((f) => f.id.equals(folder.id)))
          .write(folder.copyWith(updatedAt: _clock.nowUtc()).toInsertable());

  @override
  Future<void> deleteFolder(String id) {
    return _db.transaction(() async {
      final now = _clock.nowUtc();
      await (_db.update(_db.folders)..where((f) => f.id.equals(id))).write(
          FoldersCompanion(deletedAt: Value(now), updatedAt: Value(now)));
      await (_db.update(_db.taskLists)..where((l) => l.folderId.equals(id)))
          .write(TaskListsCompanion(
              folderId: const Value(null), updatedAt: Value(now)));
    });
  }

  @override
  Future<Section> createSection(String listId, String name,
      {double? position}) async {
    final max = _db.sections.position.max();
    final row = await (_db.selectOnly(_db.sections)
          ..addColumns([max])
          ..where(_db.sections.listId.equals(listId) &
              _db.sections.deletedAt.isNull()))
        .getSingleOrNull();
    final now = _clock.nowUtc();
    final section = Section(
      id: _newId(),
      listId: listId,
      name: name,
      position: position ?? Positions.after(row?.read(max)),
      createdAt: now,
      updatedAt: now,
    );
    await _db.into(_db.sections).insert(section.toInsertable());
    return section;
  }

  @override
  Future<void> saveSection(Section section) =>
      (_db.update(_db.sections)..where((s) => s.id.equals(section.id)))
          .write(section.copyWith(updatedAt: _clock.nowUtc()).toInsertable());

  @override
  Future<void> deleteSection(String id) {
    return _db.transaction(() async {
      final now = _clock.nowUtc();
      await (_db.update(_db.sections)..where((s) => s.id.equals(id))).write(
          SectionsCompanion(deletedAt: Value(now), updatedAt: Value(now)));
      await (_db.update(_db.tasks)..where((t) => t.sectionId.equals(id))).write(
          TasksCompanion(sectionId: const Value(null), updatedAt: Value(now)));
    });
  }
}
