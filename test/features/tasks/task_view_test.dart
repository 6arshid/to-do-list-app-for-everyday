import 'package:everyday_todo/core/time/day.dart';
import 'package:everyday_todo/features/lists/domain/task_list.dart';
import 'package:everyday_todo/features/tasks/domain/task.dart';
import 'package:everyday_todo/features/tasks/domain/task_view.dart';
import 'package:flutter_test/flutter_test.dart';

final _t0 = DateTime.utc(2026, 11, 1);
const _today = Day(2026, 11, 28);

TaskItem item(
  String id, {
  String? parent,
  String? section,
  double position = 0,
  TaskStatus status = TaskStatus.open,
  Priority priority = Priority.none,
  Day? due,
  int? minutes,
  String? title,
  bool pinned = false,
  List<String> tags = const [],
  String list = 'l1',
  int createdOffset = 0,
  DateTime? completedAt,
}) =>
    TaskItem(
      task: Task(
        id: id,
        listId: list,
        sectionId: section,
        parentId: parent,
        title: title ?? id,
        status: status,
        priority: priority,
        dueDate: due,
        dueMinutes: minutes,
        position: position,
        pinned: pinned,
        completedAt: completedAt,
        createdAt: _t0.add(Duration(minutes: createdOffset)),
        updatedAt: _t0,
      ),
      tagIds: tags,
    );

Section section(String id, double position) => Section(
    id: id,
    listId: 'l1',
    name: id,
    position: position,
    createdAt: _t0,
    updatedAt: _t0);

List<String> ids(List<TaskGroupModel> groups) => [
      for (final group in groups)
        for (final row in group.rows) row.id
    ];

List<String> keys(List<TaskGroupModel> groups) =>
    [for (final group in groups) group.key];

void main() {
  group('sorting', () {
    final items = [
      item('b', position: 2, priority: Priority.low, due: _today.addDays(2), title: 'Banana', createdOffset: 1),
      item('a', position: 1, priority: Priority.high, title: 'apple', createdOffset: 3),
      item('c', position: 3, priority: Priority.medium, due: _today, minutes: 600, title: 'Cherry', createdOffset: 2),
      item('d', position: 4, due: _today, title: 'date', createdOffset: 0),
    ];

    List<String> sorted(SortMode mode) =>
        ([...items]..sort(taskComparator(mode))).map((i) => i.id).toList();

    test('manual follows position', () {
      expect(sorted(SortMode.manual), ['a', 'b', 'c', 'd']);
    });

    test('by date: timed first on a day, undated last', () {
      expect(sorted(SortMode.dueDate), ['c', 'd', 'b', 'a']);
    });

    test('by priority: high first, then date', () {
      expect(sorted(SortMode.priority), ['a', 'c', 'b', 'd']);
    });

    test('by name ignores case', () {
      expect(sorted(SortMode.title), ['a', 'b', 'c', 'd']);
    });

    test('by date added: newest first', () {
      expect(sorted(SortMode.created), ['a', 'c', 'b', 'd']);
    });

    test('pinned tasks lead in every mode', () {
      final withPin = [...items, item('z', position: 99, pinned: true, title: 'zebra')];
      for (final mode in SortMode.values) {
        final first = ([...withPin]..sort(taskComparator(mode))).first.id;
        expect(first, 'z', reason: mode.name);
      }
    });

    test('Persian titles sort regardless of letter variants', () {
      final persian = [
        item('1', title: 'کتاب'),
        item('2', title: 'آب'),
        item('3', title: 'كار'), // Arabic kaf
      ]..sort(taskComparator(SortMode.title));
      expect(persian.map((i) => i.id), ['2', '3', '1']);
    });
  });

  group('tree', () {
    test('subtasks sit under their parent, indented', () {
      final groups = TaskViewBuilder(today: _today, items: [
        item('p', position: 1),
        item('c2', parent: 'p', position: 2),
        item('c1', parent: 'p', position: 1),
        item('g', parent: 'c1', position: 1),
        item('q', position: 2),
      ]).build();
      final rows = groups.single.rows;
      expect(rows.map((r) => r.id), ['p', 'c1', 'g', 'c2', 'q']);
      expect(rows.map((r) => r.depth), [0, 1, 2, 1, 0]);
      expect(rows.first.hasChildren, isTrue);
      expect(rows.last.hasChildren, isFalse);
    });

    test('a collapsed parent hides everything under it', () {
      final groups = TaskViewBuilder(today: _today, collapsedTasks: {'p'}, items: [
        item('p', position: 1),
        item('c', parent: 'p'),
        item('g', parent: 'c'),
      ]).build();
      expect(ids(groups), ['p']);
      expect(groups.single.rows.single.collapsed, isTrue);
    });

    test('a subtask whose parent is not in the view becomes a top row', () {
      final groups = TaskViewBuilder(today: _today, items: [
        item('orphan', parent: 'elsewhere'),
      ]).build();
      expect(groups.single.rows.single.depth, 0);
    });

    test('flat views do not nest', () {
      final groups = TaskViewBuilder(today: _today, nest: false, items: [
        item('p', position: 1),
        item('c', parent: 'p', position: 2),
      ]).build();
      expect(groups.single.rows.map((r) => r.depth), [0, 0]);
    });

    test('nesting stops at four levels below the top', () {
      final groups = TaskViewBuilder(today: _today, items: [
        item('0'),
        item('1', parent: '0'),
        item('2', parent: '1'),
        item('3', parent: '2'),
        item('4', parent: '3'),
        item('5', parent: '4'),
      ]).build();
      expect(ids(groups), ['0', '1', '2', '3', '4']);
      expect(groups.single.rows.last.depth, maxSubtaskDepth);
    });
  });

  group('completed tasks', () {
    final items = [
      item('open', position: 1),
      item('done', position: 2, status: TaskStatus.done, completedAt: _t0),
      item('dropped', position: 3, status: TaskStatus.wontDo, completedAt: _t0.add(const Duration(hours: 1))),
      item('child-done', parent: 'open', status: TaskStatus.done),
    ];

    test('go to their own group at the end, newest first', () {
      final groups = TaskViewBuilder(today: _today, items: items).build();
      expect(keys(groups), ['all', 'completed']);
      expect(groups.last.rows.map((r) => r.id), ['dropped', 'done']);
      // A completed subtask stays under its open parent.
      expect(groups.first.rows.map((r) => r.id), ['open', 'child-done']);
    });

    test('are hidden when the view hides completed', () {
      final groups =
          TaskViewBuilder(today: _today, items: items, showCompleted: false).build();
      expect(ids(groups), ['open']);
    });

    test('a task that was just completed lingers in place', () {
      final groups =
          TaskViewBuilder(today: _today, items: items, lingering: {'done'}).build();
      expect(groups.first.rows.map((r) => r.id), ['open', 'child-done', 'done']);
      expect(groups.last.rows.map((r) => r.id), ['dropped']);
    });
  });

  group('grouping', () {
    test('by section: unsectioned first, then sections in order, empty ones kept', () {
      final groups = TaskViewBuilder(
        today: _today,
        group: GroupMode.section,
        sections: [section('s1', 1), section('s2', 2)],
        items: [
          item('a', section: 's2'),
          item('b'),
        ],
      ).build();
      expect(keys(groups), ['section:', 'section:s1', 'section:s2']);
      expect(groups[1].rows, isEmpty);
      expect(groups[2].rows.single.id, 'a');
    });

    test('by date', () {
      final groups = TaskViewBuilder(
        today: _today,
        group: GroupMode.dueDate,
        items: [
          item('late', due: _today.addDays(-3)),
          item('now', due: _today),
          item('next', due: _today.addDays(1)),
          item('week', due: _today.addDays(5)),
          item('far', due: _today.addDays(30)),
          item('never'),
        ],
      ).build();
      expect(groups.map((g) => g.kind), [
        GroupKind.overdue,
        GroupKind.today,
        GroupKind.tomorrow,
        GroupKind.nextDays,
        GroupKind.later,
        GroupKind.noDate,
      ]);
      expect(ids(groups), ['late', 'now', 'next', 'week', 'far', 'never']);
    });

    test('by priority, high first, empty levels left out', () {
      final groups = TaskViewBuilder(
        today: _today,
        group: GroupMode.priority,
        items: [
          item('n'),
          item('h', priority: Priority.high),
          item('l', priority: Priority.low),
        ],
      ).build();
      expect(groups.map((g) => g.priority),
          [Priority.high, Priority.low, Priority.none]);
    });

    test('by tag: first tag in tag order wins', () {
      final groups = TaskViewBuilder(
        today: _today,
        group: GroupMode.tag,
        tagOrder: ['t1', 't2'],
        items: [
          item('both', tags: ['t2', 't1']),
          item('second', tags: ['t2']),
          item('none'),
        ],
      ).build();
      expect(groups.map((g) => g.tagId), ['t1', 't2', null]);
      expect(ids(groups), ['both', 'second', 'none']);
    });

    test('by list keeps list order', () {
      final groups = TaskViewBuilder(
        today: _today,
        group: GroupMode.list,
        listOrder: ['l2', 'l1'],
        items: [item('a', list: 'l1'), item('b', list: 'l2')],
      ).build();
      expect(groups.map((g) => g.listId), ['l2', 'l1']);
    });

    for (final sort in SortMode.values) {
      for (final group in GroupMode.values) {
        test('every task appears exactly once with ${sort.name}/${group.name}', () {
          final items = [
            for (var i = 0; i < 40; i++)
              item(
                't$i',
                position: (i * 7 % 40).toDouble(),
                priority: Priority.values[i % 4],
                due: i % 3 == 0 ? null : _today.addDays(i % 12 - 4),
                minutes: i % 5 == 0 ? i * 20 : null,
                section: i % 4 == 0 ? null : 's${i % 2 + 1}',
                tags: i % 3 == 0 ? ['t${i % 2 + 1}'] : const [],
                list: 'l${i % 3}',
                status: i % 7 == 0 ? TaskStatus.done : TaskStatus.open,
                createdOffset: i,
              ),
          ];
          final groups = TaskViewBuilder(
            today: _today,
            sort: sort,
            group: group,
            sections: [section('s1', 1), section('s2', 2)],
            tagOrder: ['t1', 't2'],
            listOrder: ['l0', 'l1', 'l2'],
            items: items,
          ).build();
          final seen = ids(groups);
          expect(seen.toSet().length, seen.length, reason: 'no duplicates');
          expect(seen.toSet(), {for (final i in items) i.id});
        });
      }
    }
  });

  group('by day', () {
    test('one group per day with tasks, timed first', () {
      final groups = groupByDay(
        [
          item('late', due: _today.addDays(-1)),
          item('b', due: _today),
          item('a', due: _today, minutes: 540),
          item('c', due: _today.addDays(2)),
          item('done', due: _today, status: TaskStatus.done),
          item('far', due: _today.addDays(9)),
        ],
        from: _today,
        to: _today.addDays(7),
      );
      expect(groups.map((g) => g.day), [_today, _today.addDays(2)]);
      expect(ids(groups), ['a', 'b', 'c']);
    });

    test('empty days can be kept for drop targets', () {
      final groups = groupByDay(const [],
          from: _today, to: _today.addDays(6), keepEmpty: true);
      expect(groups, hasLength(7));
    });
  });

  group('depth helpers', () {
    test('depthOf and heightOf', () {
      final parentOf = {'a': null, 'b': 'a', 'c': 'b', 'd': 'c'};
      expect(depthOf('a', parentOf), 0);
      expect(depthOf('d', parentOf), 3);
      final childrenOf = {
        'a': ['b'],
        'b': ['c'],
        'c': ['d'],
      };
      expect(heightOf('a', childrenOf), 3);
      expect(heightOf('d', childrenOf), 0);
    });

    test('a cycle does not loop forever', () {
      expect(depthOf('a', {'a': 'b', 'b': 'a'}), lessThan(3));
    });
  });
}
