import '../../../core/text/normalise.dart';
import '../../../core/time/day.dart';
import '../../lists/domain/task_list.dart';
import 'task.dart';

/// Subtasks nest this many levels below a top-level task.
const maxSubtaskDepth = 4;

/// One row of a task list: the task, how deep it sits and whether it has
/// rows under it.
class TaskRowModel {
  const TaskRowModel({
    required this.item,
    this.depth = 0,
    this.hasChildren = false,
    this.collapsed = false,
    this.projected = false,
  });

  final TaskItem item;
  final int depth;
  final bool hasChildren;

  /// The row's children are hidden.
  final bool collapsed;

  /// A future occurrence of a recurring task: lighter and read-only.
  final bool projected;

  Task get task => item.task;
  String get id => item.id;
}

enum GroupKind {
  /// Rows without a header.
  plain,
  section,
  overdue,
  today,
  tomorrow,
  nextDays,
  later,
  day,
  noDate,
  priority,
  tag,
  noTag,
  list,
  timed,
  allDay,
  completed,
}

/// A headed run of rows. The interface turns [kind] and its payload into a
/// localised title.
class TaskGroupModel {
  const TaskGroupModel({
    required this.key,
    required this.kind,
    required this.rows,
    this.section,
    this.day,
    this.priority,
    this.tagId,
    this.listId,
  });

  /// Stable across rebuilds; identifies the group for collapsing and drops.
  final String key;
  final GroupKind kind;
  final List<TaskRowModel> rows;
  final Section? section;
  final Day? day;
  final Priority? priority;
  final String? tagId;
  final String? listId;

  bool get hasHeader => kind != GroupKind.plain;

  /// Top-level rows, which is what a header count reports.
  int get rootCount => rows.where((row) => row.depth == 0).length;
}

/// Orders tasks for a sort mode. Pinned tasks always come first.
Comparator<TaskItem> taskComparator(SortMode mode) {
  int byPosition(TaskItem a, TaskItem b) {
    final c = a.task.position.compareTo(b.task.position);
    return c != 0 ? c : a.task.createdAt.compareTo(b.task.createdAt);
  }

  int byDue(TaskItem a, TaskItem b) {
    final da = a.task.dueDate;
    final db = b.task.dueDate;
    if (da == null || db == null) {
      if (da == db) return 0;
      return da == null ? 1 : -1; // undated last
    }
    final c = da.compareTo(db);
    if (c != 0) return c;
    final ma = a.task.dueMinutes;
    final mb = b.task.dueMinutes;
    if (ma == null || mb == null) {
      if (ma == mb) return 0;
      return ma == null ? 1 : -1; // timed before all-day
    }
    return ma.compareTo(mb);
  }

  int byPriority(TaskItem a, TaskItem b) =>
      b.task.priority.index.compareTo(a.task.priority.index);

  int body(TaskItem a, TaskItem b) {
    switch (mode) {
      case SortMode.manual:
        return byPosition(a, b);
      case SortMode.dueDate:
        var c = byDue(a, b);
        if (c == 0) c = byPriority(a, b);
        return c != 0 ? c : byPosition(a, b);
      case SortMode.priority:
        var c = byPriority(a, b);
        if (c == 0) c = byDue(a, b);
        return c != 0 ? c : byPosition(a, b);
      case SortMode.title:
        final c = normaliseForSearch(a.task.title)
            .compareTo(normaliseForSearch(b.task.title));
        return c != 0 ? c : byPosition(a, b);
      case SortMode.created:
        final c = b.task.createdAt.compareTo(a.task.createdAt);
        return c != 0 ? c : byPosition(a, b);
    }
  }

  return (a, b) {
    if (a.task.pinned != b.task.pinned) return a.task.pinned ? -1 : 1;
    return body(a, b);
  };
}

/// Builds the groups and rows of a list, tag page or filter result.
class TaskViewBuilder {
  TaskViewBuilder({
    required this.items,
    required this.today,
    this.sort = SortMode.manual,
    this.group = GroupMode.none,
    this.sections = const [],
    this.showCompleted = true,
    this.lingering = const {},
    this.collapsedTasks = const {},
    this.tagOrder = const [],
    this.listOrder = const [],
    this.minutesNow = 0,
    this.nest = true,
  });

  /// Every candidate task: any status, not deleted.
  final List<TaskItem> items;
  final Day today;
  final SortMode sort;
  final GroupMode group;
  final List<Section> sections;
  final bool showCompleted;

  /// Ids of tasks that were just completed and stay in place for a moment.
  final Set<String> lingering;
  final Set<String> collapsedTasks;

  /// Tag ids and list ids in display order, for those group modes.
  final List<String> tagOrder;
  final List<String> listOrder;
  final int minutesNow;

  /// False lists every task flat, as smart views across lists do.
  final bool nest;

  late final Map<String, TaskItem> _byId = {
    for (final item in items) item.id: item
  };

  late final Map<String, List<TaskItem>> _children = () {
    final map = <String, List<TaskItem>>{};
    if (!nest) return map;
    for (final item in items) {
      final parent = item.task.parentId;
      if (parent != null && _byId.containsKey(parent)) {
        map.putIfAbsent(parent, () => []).add(item);
      }
    }
    return map;
  }();

  bool _isRoot(TaskItem item) {
    if (!nest) return true;
    final parent = item.task.parentId;
    return parent == null || !_byId.containsKey(parent);
  }

  bool _countsAsOpen(TaskItem item) =>
      item.task.isOpen || lingering.contains(item.id);

  List<TaskGroupModel> build() {
    final compare = taskComparator(sort);
    final open = <TaskItem>[];
    final closed = <TaskItem>[];
    for (final item in items) {
      if (!_isRoot(item)) continue;
      (_countsAsOpen(item) ? open : closed).add(item);
    }

    final groups = <TaskGroupModel>[];
    for (final bucket in _bucket(open)) {
      bucket.items.sort(compare);
      final rows = <TaskRowModel>[];
      for (final item in bucket.items) {
        _flatten(item, 0, rows, compare);
      }
      // Empty sections still show, so tasks can be added and dropped into
      // them; other empty groups are left out.
      if (rows.isEmpty && bucket.kind != GroupKind.section) continue;
      groups.add(TaskGroupModel(
        key: bucket.key,
        kind: bucket.kind,
        rows: rows,
        section: bucket.section,
        day: bucket.day,
        priority: bucket.priority,
        tagId: bucket.tagId,
        listId: bucket.listId,
      ));
    }

    if (showCompleted && closed.isNotEmpty) {
      closed.sort((a, b) {
        final ca = a.task.completedAt;
        final cb = b.task.completedAt;
        if (ca == null || cb == null) return ca == cb ? 0 : (ca == null ? 1 : -1);
        return cb.compareTo(ca);
      });
      final rows = <TaskRowModel>[];
      for (final item in closed) {
        _flatten(item, 0, rows, compare);
      }
      groups.add(TaskGroupModel(
          key: 'completed', kind: GroupKind.completed, rows: rows));
    }
    return groups;
  }

  void _flatten(TaskItem item, int depth, List<TaskRowModel> out,
      Comparator<TaskItem> compare) {
    var children = _children[item.id] ?? const <TaskItem>[];
    if (!showCompleted) {
      children = children.where(_countsAsOpen).toList();
    }
    final hasChildren = children.isNotEmpty && depth < maxSubtaskDepth;
    final collapsed = hasChildren && collapsedTasks.contains(item.id);
    out.add(TaskRowModel(
      item: item,
      depth: depth,
      hasChildren: hasChildren,
      collapsed: collapsed,
    ));
    if (!hasChildren || collapsed) return;
    final sorted = [...children]..sort(compare);
    for (final child in sorted) {
      _flatten(child, depth + 1, out, compare);
    }
  }

  List<_Bucket> _bucket(List<TaskItem> roots) {
    switch (group) {
      case GroupMode.none:
        return [_Bucket('all', GroupKind.plain)..items.addAll(roots)];

      case GroupMode.section:
        final none = _Bucket('section:', GroupKind.plain);
        final bySection = {
          for (final section in sections)
            section.id: _Bucket('section:${section.id}', GroupKind.section,
                section: section)
        };
        for (final item in roots) {
          (bySection[item.task.sectionId] ?? none).items.add(item);
        }
        return [none, ...bySection.values];

      case GroupMode.dueDate:
        final overdue = _Bucket('due:overdue', GroupKind.overdue);
        final todayBucket = _Bucket('due:today', GroupKind.today, day: today);
        final tomorrow = _Bucket('due:tomorrow', GroupKind.tomorrow,
            day: today.addDays(1));
        final next = _Bucket('due:next', GroupKind.nextDays);
        final later = _Bucket('due:later', GroupKind.later);
        final none = _Bucket('due:none', GroupKind.noDate);
        for (final item in roots) {
          final due = item.task.dueDate;
          if (due == null) {
            none.items.add(item);
          } else if (due < today) {
            overdue.items.add(item);
          } else if (due == today) {
            todayBucket.items.add(item);
          } else if (due == today.addDays(1)) {
            tomorrow.items.add(item);
          } else if (due <= today.addDays(7)) {
            next.items.add(item);
          } else {
            later.items.add(item);
          }
        }
        return [overdue, todayBucket, tomorrow, next, later, none];

      case GroupMode.priority:
        final byPriority = {
          for (final priority in Priority.values.reversed)
            priority: _Bucket('priority:${priority.name}', GroupKind.priority,
                priority: priority)
        };
        for (final item in roots) {
          byPriority[item.task.priority]!.items.add(item);
        }
        return byPriority.values.toList();

      case GroupMode.tag:
        final byTag = {
          for (final tagId in tagOrder)
            tagId: _Bucket('tag:$tagId', GroupKind.tag, tagId: tagId)
        };
        final none = _Bucket('tag:', GroupKind.noTag);
        for (final item in roots) {
          // A task with several tags is listed under the first in tag order.
          _Bucket? target;
          for (final tagId in tagOrder) {
            if (item.tagIds.contains(tagId)) {
              target = byTag[tagId];
              break;
            }
          }
          (target ?? none).items.add(item);
        }
        return [...byTag.values, none];

      case GroupMode.list:
        final byList = {
          for (final listId in listOrder)
            listId: _Bucket('list:$listId', GroupKind.list, listId: listId)
        };
        for (final item in roots) {
          byList
              .putIfAbsent(
                  item.task.listId,
                  () => _Bucket('list:${item.task.listId}', GroupKind.list,
                      listId: item.task.listId))
              .items
              .add(item);
        }
        return byList.values.toList();
    }
  }
}

class _Bucket {
  _Bucket(this.key, this.kind,
      {this.section, this.day, this.priority, this.tagId, this.listId});

  final String key;
  final GroupKind kind;
  final Section? section;
  final Day? day;
  final Priority? priority;
  final String? tagId;
  final String? listId;
  final List<TaskItem> items = [];
}

/// Buckets [items] under one header per day from [from] to [to] inclusive,
/// flat and in time order (timed first), as the "Next 7 days" view shows them.
/// Days without tasks are left out unless [keepEmpty] is set.
List<TaskGroupModel> groupByDay(
  List<TaskItem> items, {
  required Day from,
  required Day to,
  Set<String> lingering = const {},
  bool keepEmpty = false,
}) {
  final compare = taskComparator(SortMode.dueDate);
  final byDay = <Day, List<TaskItem>>{};
  for (final item in items) {
    final due = item.task.dueDate;
    if (due == null || due < from || due > to) continue;
    if (!item.task.isOpen && !lingering.contains(item.id)) continue;
    byDay.putIfAbsent(due, () => []).add(item);
  }
  final groups = <TaskGroupModel>[];
  for (var day = from; day <= to; day = day.addDays(1)) {
    final rows = (byDay[day] ?? <TaskItem>[])..sort(compare);
    if (rows.isEmpty && !keepEmpty) continue;
    groups.add(TaskGroupModel(
      key: 'day:${day.toIso()}',
      kind: GroupKind.day,
      day: day,
      rows: [for (final item in rows) TaskRowModel(item: item)],
    ));
  }
  return groups;
}

/// How deep [taskId] sits below its top-level ancestor, given every task's
/// parent. A top-level task is at depth 0.
int depthOf(String taskId, Map<String, String?> parentOf) {
  var depth = 0;
  var current = parentOf[taskId];
  final seen = <String>{taskId};
  while (current != null && seen.add(current)) {
    depth++;
    current = parentOf[current];
  }
  return depth;
}

/// The height of the subtree under [taskId]: 0 for a task without subtasks.
int heightOf(String taskId, Map<String, List<String>> childrenOf) {
  var height = 0;
  for (final child in childrenOf[taskId] ?? const <String>[]) {
    final h = 1 + heightOf(child, childrenOf);
    if (h > height) height = h;
  }
  return height;
}
