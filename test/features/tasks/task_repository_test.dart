import 'package:everyday_todo/core/time/day.dart';
import 'package:everyday_todo/features/lists/domain/task_list.dart';
import 'package:everyday_todo/features/tasks/domain/task.dart';
import 'package:everyday_todo/features/tasks/domain/task_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/harness.dart';

void main() {
  late TestData data;

  setUp(() async {
    data = TestData();
    await data.init();
  });

  tearDown(() => data.close());

  Future<Task> add(String title, {String list = inboxListId, String? parent}) =>
      data.tasks.create(TaskDraft(title: title, listId: list, parentId: parent));

  final today = Day.fromDateTime(referenceNow);

  test('create fills id, timestamps, position and search text', () async {
    final a = await add('Buy Milk');
    final b = await add('خرید نان');
    expect(a.id, isNotEmpty);
    expect(a.createdAt.isUtc, isTrue);
    expect(b.position, greaterThan(a.position));
    final stored = await data.tasks.get(a.id);
    expect(stored!.searchText, 'buy milk');
    expect(stored.status, TaskStatus.open);
  });

  test('wall-clock dates survive a round trip untouched', () async {
    final task = await data.tasks.create(TaskDraft(
      title: 'Dentist',
      listId: inboxListId,
      dueDate: today,
      dueMinutes: 17 * 60,
      deadlineDate: today.addDays(3),
    ));
    final stored = (await data.tasks.get(task.id))!;
    expect(stored.dueDate, today);
    expect(stored.dueMinutes, 1020);
    expect(stored.deadlineDate, today.addDays(3));
  });

  test('update changes fields, stamps the row and refreshes search text',
      () async {
    final task = await add('Old');
    data.clock.advance(const Duration(minutes: 5));
    await data.tasks.update(
        task.id,
        const TaskPatch(
            title: 'New title', priority: Priority.high, notes: 'Locker 14'));
    final stored = (await data.tasks.get(task.id))!;
    expect(stored.title, 'New title');
    expect(stored.priority, Priority.high);
    expect(stored.searchText, 'new title locker 14');
    expect(stored.updatedAt.isAfter(task.updatedAt), isTrue);
    expect(stored.createdAt, task.createdAt);
  });

  test('clearing the date clears the time with it', () async {
    final task = await data.tasks.create(TaskDraft(
        title: 'x', listId: inboxListId, dueDate: today, dueMinutes: 600));
    await data.tasks.update(task.id, const TaskPatch(dueDate: Opt(null)));
    final stored = (await data.tasks.get(task.id))!;
    expect(stored.dueDate, isNull);
    expect(stored.dueMinutes, isNull);
  });

  group('queries', () {
    late TaskList work;

    setUp(() async {
      work = await data.lists.createList(name: 'Work');
      await data.tasks.create(TaskDraft(
          title: 'Overdue report',
          listId: work.id,
          dueDate: today.addDays(-2),
          priority: Priority.high));
      await data.tasks.create(
          TaskDraft(title: 'Today call', listId: work.id, dueDate: today));
      await data.tasks.create(TaskDraft(
          title: 'Next week',
          listId: inboxListId,
          dueDate: today.addDays(7)));
      await data.tasks
          .create(const TaskDraft(title: 'Someday', listId: inboxListId));
    });

    Future<List<String>> titles(TaskQuery query) async =>
        [for (final item in await data.tasks.find(query)) item.task.title];

    test('by list', () async {
      expect(await titles(TaskQuery(listId: work.id)),
          ['Overdue report', 'Today call']);
    });

    test('by date window', () async {
      expect(await titles(TaskQuery(dueTo: today)),
          ['Overdue report', 'Today call']);
      expect(await titles(TaskQuery(dueFrom: today, dueTo: today.addDays(7))),
          unorderedEquals(['Today call', 'Next week']));
      expect(await titles(const TaskQuery(hasDueDate: false)), ['Someday']);
    });

    test('by status', () async {
      final item = (await data.tasks.find(TaskQuery(listId: work.id))).first;
      await data.tasks.update(
          item.id,
          TaskPatch(
              status: TaskStatus.done, completedAt: Opt(data.clock.nowUtc())));
      expect(await titles(const TaskQuery(statuses: {TaskStatus.done})),
          ['Overdue report']);
      expect(
          await titles(const TaskQuery(statuses: {TaskStatus.open})),
          isNot(contains('Overdue report')));
    });

    test('by text ignores case, letter variants and digit script', () async {
      await data.tasks
          .create(const TaskDraft(title: 'اتاق ۱۴ كتابخانه', listId: inboxListId));
      expect(await titles(const TaskQuery(text: 'REPORT')), ['Overdue report']);
      expect(await titles(const TaskQuery(text: 'کتابخانه 14')),
          ['اتاق ۱۴ كتابخانه']);
      expect(await titles(const TaskQuery(text: 'nothing here')), isEmpty);
      // LIKE wildcards in the query are literal.
      expect(await titles(const TaskQuery(text: '%')), isEmpty);
    });

    test('tasks of archived lists stay out of cross-list views', () async {
      await data.lists.saveList(work.copyWith(archived: true));
      expect(await titles(const TaskQuery()), ['Next week', 'Someday']);
      expect(await titles(TaskQuery(listId: work.id)), hasLength(2));
    });

    test('limit', () async {
      expect(await titles(const TaskQuery(limit: 2)), hasLength(2));
    });

    test('counts for the navigation', () async {
      final counts = await data.tasks.watchCounts(today).first;
      expect(counts.byList[work.id], 2);
      expect(counts.byList[inboxListId], 2);
      expect(counts.today, 2);
      expect(counts.overdue, 1);
    });
  });

  test('items carry tags, subtask progress and reminder counts', () async {
    final tag = await data.tags.findOrCreate('home');
    final parent = await data.tasks.create(TaskDraft(
      title: 'Parent',
      listId: inboxListId,
      dueDate: today,
      dueMinutes: 600,
      tagIds: [tag.id],
      reminders: const [ReminderSpec.relative(0), ReminderSpec.relative(15)],
    ));
    final c1 = await add('c1', parent: parent.id);
    await add('c2', parent: parent.id);
    await data.tasks.update(
        c1.id,
        TaskPatch(
            status: TaskStatus.done, completedAt: Opt(data.clock.nowUtc())));

    final item = (await data.tasks.watchTask(parent.id).first)!;
    expect(item.tagIds, [tag.id]);
    expect(item.subtaskTotal, 2);
    expect(item.subtaskDone, 1);
    expect(item.reminderCount, 2);
  });

  test('subtree returns every level', () async {
    final a = await add('a');
    final b = await add('b', parent: a.id);
    final c = await add('c', parent: b.id);
    await add('unrelated');
    final tree = await data.tasks.subtree(a.id);
    expect(tree.map((t) => t.id).toSet(), {a.id, b.id, c.id});
  });

  test('trash lists the top of each deleted subtree; purge removes old ones',
      () async {
    final a = await add('a');
    final b = await add('b', parent: a.id);
    final now = data.clock.nowUtc();
    await data.tasks.updateMany([a.id, b.id], TaskPatch(deletedAt: Opt(now)));

    expect(await data.tasks.find(const TaskQuery()), isEmpty);
    final trash = await data.tasks.find(const TaskQuery(trashed: true));
    expect(trash.map((i) => i.id), [a.id]);

    expect(
        await data.tasks.purgeDeletedBefore(now.subtract(const Duration(days: 30))),
        0);
    expect(
        await data.tasks.purgeDeletedBefore(now.add(const Duration(seconds: 1))),
        2);
    expect(await data.tasks.get(a.id), isNull);
    expect(await data.tasks.get(b.id), isNull);
  });

  test('reminders: at most five, snooze kept apart', () async {
    final task = await data.tasks.create(TaskDraft(
        title: 't', listId: inboxListId, dueDate: today, dueMinutes: 600));
    await data.tasks.setReminders(task.id, const [
      ReminderSpec.relative(0),
      ReminderSpec.relative(5),
      ReminderSpec.relative(10),
      ReminderSpec.relative(15),
      ReminderSpec.relative(30),
      ReminderSpec.relative(60),
      ReminderSpec.relative(0), // duplicate
    ]);
    expect(await data.tasks.remindersFor([task.id]), hasLength(5));

    await data.tasks.setSnooze(task.id, ReminderSpec.snooze(today, 700));
    await data.tasks.setReminders(task.id, const [ReminderSpec.relative(0)]);
    final reminders = await data.tasks.remindersFor([task.id]);
    expect(reminders.map((r) => r.kind).toSet(),
        {ReminderKind.relative, ReminderKind.snooze});

    await data.tasks.setSnooze(task.id, null);
    expect((await data.tasks.remindersFor([task.id])).single.kind,
        ReminderKind.relative);
  });

  test('watch emits again when a matching task changes', () async {
    final seen = <List<String>>[];
    final sub = data.tasks
        .watch(const TaskQuery(listId: inboxListId))
        .listen((items) => seen.add([for (final i in items) i.task.title]));
    await add('first');
    await add('second');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await sub.cancel();
    expect(seen.last, ['first', 'second']);
  });
}
