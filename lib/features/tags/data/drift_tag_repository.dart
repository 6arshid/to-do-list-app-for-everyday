import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/text/normalise.dart';
import '../../../core/text/positions.dart';
import '../../../core/time/clock.dart';
import '../domain/tag.dart';

class DriftTagRepository implements TagRepository {
  DriftTagRepository(this._db, this._clock, this._newId);

  final AppDatabase _db;
  final Clock _clock;
  final String Function() _newId;

  static const _autoColors = [
    'lapis', 'pistachio', 'plum', 'sumac', 'sky', 'olive', 'rose', 'saffron',
    'firoozeh', 'slate',
  ];

  SimpleSelectStatement<$TagsTable, Tag> get _live => _db.select(_db.tags)
    ..where((t) => t.deletedAt.isNull())
    ..orderBy([(t) => OrderingTerm.asc(t.position)]);

  @override
  Stream<List<Tag>> watchTags() => _live.watch();

  @override
  Future<List<Tag>> getTags() => _live.get();

  @override
  Future<Tag> findOrCreate(String name, {String? color}) {
    return _db.transaction(() async {
      final clean = name.trim().replaceFirst(RegExp(r'^#+'), '');
      final wanted = normaliseForSearch(clean);
      final tags = await getTags();
      for (final tag in tags) {
        if (normaliseForSearch(tag.name) == wanted) return tag;
      }
      final now = _clock.nowUtc();
      final tag = Tag(
        id: _newId(),
        name: clean,
        color: color ?? _autoColors[tags.length % _autoColors.length],
        position: Positions.after(tags.isEmpty ? null : tags.last.position),
        createdAt: now,
        updatedAt: now,
      );
      await _db.into(_db.tags).insert(tag.toInsertable());
      return tag;
    });
  }

  @override
  Future<void> saveTag(Tag tag) =>
      (_db.update(_db.tags)..where((t) => t.id.equals(tag.id)))
          .write(tag.copyWith(updatedAt: _clock.nowUtc()).toInsertable());

  @override
  Future<void> deleteTag(String id) {
    return _db.transaction(() async {
      final now = _clock.nowUtc();
      await (_db.update(_db.tags)..where((t) => t.id.equals(id)))
          .write(TagsCompanion(deletedAt: Value(now), updatedAt: Value(now)));
      await (_db.update(_db.taskTags)
            ..where((l) => l.tagId.equals(id) & l.deletedAt.isNull()))
          .write(
              TaskTagsCompanion(deletedAt: Value(now), updatedAt: Value(now)));
    });
  }

  Future<void> _link(String taskId, String tagId, DateTime now) =>
      _db.into(_db.taskTags).insert(TaskTagsCompanion.insert(
            id: _newId(),
            createdAt: now,
            updatedAt: now,
            taskId: taskId,
            tagId: tagId,
          ));

  Future<void> _unlink(Expression<bool> Function($TaskTagsTable) where,
          DateTime now) =>
      (_db.update(_db.taskTags)..where((l) => where(l) & l.deletedAt.isNull()))
          .write(
              TaskTagsCompanion(deletedAt: Value(now), updatedAt: Value(now)));

  Future<void> _touchTasks(List<String> taskIds, DateTime now) =>
      (_db.update(_db.tasks)..where((t) => t.id.isIn(taskIds)))
          .write(TasksCompanion(updatedAt: Value(now)));

  @override
  Future<void> setTaskTags(String taskId, List<String> tagIds) {
    return _db.transaction(() async {
      final now = _clock.nowUtc();
      final current = (await tagIdsForTasks([taskId]))[taskId] ?? const [];
      final wanted = tagIds.toSet();
      for (final tagId in current) {
        if (!wanted.contains(tagId)) {
          await _unlink(
              (l) => l.taskId.equals(taskId) & l.tagId.equals(tagId), now);
        }
      }
      for (final tagId in wanted) {
        if (!current.contains(tagId)) await _link(taskId, tagId, now);
      }
      await _touchTasks([taskId], now);
    });
  }

  @override
  Future<void> addTagToTasks(String tagId, List<String> taskIds) {
    if (taskIds.isEmpty) return Future.value();
    return _db.transaction(() async {
      final now = _clock.nowUtc();
      final existing = await tagIdsForTasks(taskIds);
      for (final taskId in taskIds) {
        if (!(existing[taskId] ?? const []).contains(tagId)) {
          await _link(taskId, tagId, now);
        }
      }
      await _touchTasks(taskIds, now);
    });
  }

  @override
  Future<void> removeTagFromTasks(String tagId, List<String> taskIds) {
    if (taskIds.isEmpty) return Future.value();
    return _db.transaction(() async {
      final now = _clock.nowUtc();
      await _unlink((l) => l.tagId.equals(tagId) & l.taskId.isIn(taskIds), now);
      await _touchTasks(taskIds, now);
    });
  }

  @override
  Future<Map<String, List<String>>> tagIdsForTasks(List<String> taskIds) async {
    if (taskIds.isEmpty) return const {};
    final rows = await (_db.select(_db.taskTags)
          ..where((l) => l.taskId.isIn(taskIds) & l.deletedAt.isNull()))
        .get();
    final result = <String, List<String>>{};
    for (final row in rows) {
      result.putIfAbsent(row.taskId, () => []).add(row.tagId);
    }
    return result;
  }
}
