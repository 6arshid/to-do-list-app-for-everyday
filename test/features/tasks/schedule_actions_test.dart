import 'package:everyday_todo/app/wiring.dart';
import 'package:everyday_todo/core/l10n/calendar/calendar_system.dart';
import 'package:everyday_todo/core/time/day.dart';
import 'package:everyday_todo/core/undo/undo_stack.dart';
import 'package:everyday_todo/features/lists/domain/task_list.dart';
import 'package:everyday_todo/features/tasks/application/task_actions.dart';
import 'package:everyday_todo/features/tasks/application/task_providers.dart';
import 'package:everyday_todo/features/tasks/application/task_ui_state.dart';
import 'package:everyday_todo/features/tasks/domain/recurrence.dart';
import 'package:everyday_todo/features/tasks/domain/schedule.dart';
import 'package:everyday_todo/features/tasks/domain/task.dart';
import 'package:everyday_todo/features/tasks/domain/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/harness.dart';

void main() {
  late TestData data;
  late ProviderContainer container;
  late TaskActions actions;

  // Saturday 28 November 2026.
  final today = Day.fromDateTime(referenceNow);

  setUp(() async {
    data = TestData();
    await data.init();
    container = ProviderContainer(
      overrides: repositoryOverrides(
          database: data.database, clock: data.clock, newId: data.newId),
    );
    container.listen(listsProvider, (_, _) {});
    await container.read(listsProvider.future);
    actions = container.read(taskActionsProvider);
  });

  tearDown(() async {
    container.dispose();
    await data.close();
  });

  Future<Task> add(String title,
          {Day? due,
          int? minutes,
          String? rrule,
          RepeatBase? base,
          CalendarKind? calendar,
          String? parent,
          List<String> tags = const []}) =>
      actions.add(TaskDraft(
        title: title,
        listId: inboxListId,
        parentId: parent,
        dueDate: due,
        dueMinutes: minutes,
        rrule: rrule,
        repeatBase: base,
        repeatCalendar: calendar,
        tagIds: tags,
      ));

  Future<Task> get(String id) async => (await data.tasks.get(id))!;

  Future<bool> undo() => container.read(undoStackProvider.notifier).undo();

  Future<List<Task>> copiesOf(String id) async => [
        for (final item in await data.tasks.find(TaskQuery(seriesId: id)))
          item.task
      ];

  group('setSchedule', () {
    test('writes date, time, duration and repeat, anchored at the date',
        () async {
      final task = await add('Stand-up');
      const rule = RecurrenceRule(
          frequency: Frequency.weekly, weekdays: {DateTime.monday});
      await actions.setSchedule(
        [task.id],
        const Schedule(
          date: Day(2026, 11, 30),
          minutes: 9 * 60,
          durationMinutes: 15,
          rule: rule,
        ),
      );
      final stored = await get(task.id);
      expect(stored.dueDate, const Day(2026, 11, 30));
      expect(stored.dueMinutes, 9 * 60);
      expect(stored.durationMinutes, 15);
      expect(stored.rrule, 'FREQ=WEEKLY;BYDAY=MO');
      expect(stored.repeatBase, RepeatBase.dueDate);
      expect(stored.repeatCalendar, CalendarKind.gregorian);
      expect(stored.seriesAnchor, const Day(2026, 11, 30));

      await undo();
      final restored = await get(task.id);
      expect(restored.dueDate, isNull);
      expect(restored.rrule, isNull);
    });

    test('moving only the date of a repeat keeps its anchor', () async {
      final task = await add('Stand-up',
          due: const Day(2026, 11, 30), rrule: 'FREQ=WEEKLY;BYDAY=MO');
      final postponed =
          Schedule.of(await get(task.id)).copyWith(date: const Opt(Day(2026, 12, 2)));
      await actions.setSchedule([task.id], postponed);
      final stored = await get(task.id);
      expect(stored.dueDate, const Day(2026, 12, 2));
      expect(stored.seriesAnchor, const Day(2026, 11, 30));
    });

    test('a changed repeat starts again from the new date', () async {
      final task = await add('Stand-up',
          due: const Day(2026, 11, 30), rrule: 'FREQ=WEEKLY;BYDAY=MO');
      await actions.setSchedule(
        [task.id],
        const Schedule(
          date: Day(2026, 12, 2),
          rule: RecurrenceRule(
              frequency: Frequency.weekly, weekdays: {DateTime.wednesday}),
        ),
      );
      expect((await get(task.id)).seriesAnchor, const Day(2026, 12, 2));
    });

    test('no time drops the duration; no date drops everything', () async {
      final task = await add('Call');
      await actions.setSchedule([task.id],
          Schedule(date: today, durationMinutes: 30));
      expect((await get(task.id)).durationMinutes, isNull);

      await actions.setSchedule(
          [task.id],
          const Schedule(
              minutes: 600,
              rule: RecurrenceRule(frequency: Frequency.daily)));
      final stored = await get(task.id);
      expect(stored.dueDate, isNull);
      expect(stored.dueMinutes, isNull);
      expect(stored.rrule, isNull);
    });
  });

  test('clearing the date of a repeating task ends the repeat', () async {
    final task = await add('Water plants',
        due: today, minutes: 600, rrule: 'FREQ=DAILY');
    await actions.setDue([task.id], null);
    final stored = await get(task.id);
    expect(stored.dueDate, isNull);
    expect(stored.dueMinutes, isNull);
    expect(stored.rrule, isNull);
    expect(stored.seriesAnchor, isNull);
  });

  test('reschedule all to today keeps times and says how many', () async {
    final a = await add('a', due: today.addDays(-3), minutes: 8 * 60);
    final b = await add('b', due: today.addDays(-1));
    await actions.rescheduleToToday([a.id, b.id]);
    expect((await get(a.id)).dueDate, today);
    expect((await get(a.id)).dueMinutes, 8 * 60);
    expect((await get(b.id)).dueDate, today);
    expect(container.read(undoStackProvider)!.message, '2 tasks moved to today');
  });

  group('completing a repeating task', () {
    test('records a done copy and moves the task to its next date', () async {
      final tag = await data.tags.findOrCreate('home');
      final task = await add('Water plants',
          due: today, minutes: 9 * 60, rrule: 'FREQ=DAILY', tags: [tag.id]);
      final sub = await add('Fill the can', parent: task.id);
      await actions.complete([sub.id]);

      await actions.complete([task.id]);

      final stored = await get(task.id);
      expect(stored.isOpen, isTrue);
      expect(stored.dueDate, today.addDays(1));
      expect(stored.dueMinutes, 9 * 60);
      expect(stored.seriesAnchor, today);
      expect((await get(sub.id)).isOpen, isTrue, reason: 'subtasks reset');

      final copies = await copiesOf(task.id);
      expect(copies, hasLength(1));
      final copy = copies.single;
      expect(copy.status, TaskStatus.done);
      expect(copy.completedAt, isNotNull);
      expect(copy.dueDate, today);
      expect(copy.dueMinutes, 9 * 60);
      expect(copy.rrule, isNull);
      expect(copy.title, 'Water plants');
      expect((await data.tags.tagIdsForTasks([copy.id]))[copy.id], [tag.id]);

      // The copy lingers in the task's place.
      expect(container.read(lingeringProvider), contains(copy.id));
      expect(container.read(rowStandInsProvider), {copy.id: task.id});
      expect(container.read(undoStackProvider)!.message, 'Task completed');

      await undo();
      expect(await copiesOf(task.id), isEmpty);
      final restored = await get(task.id);
      expect(restored.dueDate, today);
      expect((await get(sub.id)).isDone, isTrue);
      expect(container.read(lingeringProvider), isNot(contains(copy.id)));
      expect(container.read(rowStandInsProvider), isEmpty);
    });

    test('missed occurrences do not pile up', () async {
      // Every Monday, last due a week and a half ago.
      final task = await add('Bins',
          due: const Day(2026, 11, 16), rrule: 'FREQ=WEEKLY;BYDAY=MO');
      await actions.complete([task.id]);
      expect((await get(task.id)).dueDate, const Day(2026, 11, 30));
    });

    test('a postponed occurrence returns to the pattern', () async {
      final task = await add('Stand-up',
          due: const Day(2026, 11, 23), rrule: 'FREQ=WEEKLY;BYDAY=MO');
      // Moved from Monday 23rd to Saturday 28th (today), then done.
      await actions.setDue([task.id], today);
      await actions.complete([task.id]);
      final stored = await get(task.id);
      expect(stored.dueDate, const Day(2026, 11, 30));
      expect(stored.seriesAnchor, const Day(2026, 11, 23));
    });

    test('counting from completion adds the interval to today', () async {
      final task = await add('Haircut',
          due: today.addDays(-10),
          rrule: 'FREQ=WEEKLY;INTERVAL=3',
          base: RepeatBase.completion);
      await actions.complete([task.id]);
      expect((await get(task.id)).dueDate, today.addDays(21));
    });

    test('a Jalali monthly repeat lands on the first of the next month',
        () async {
      // 1 Dey 1405 is 22 December 2026.
      final task = await add('Rent',
          due: const Day(2026, 12, 22),
          rrule: 'FREQ=MONTHLY;BYMONTHDAY=1',
          calendar: CalendarKind.jalali);
      await actions.complete([task.id]);
      // 1 Bahman 1405 is 21 January 2027.
      expect((await get(task.id)).dueDate, const Day(2027, 1, 21));
    });

    test('the last occurrence of a counted series closes the task', () async {
      final task =
          await add('Course', due: today, rrule: 'FREQ=DAILY;COUNT=2');
      await actions.complete([task.id]);
      var stored = await get(task.id);
      expect(stored.isOpen, isTrue);
      expect(stored.rrule, 'FREQ=DAILY;COUNT=1');

      await actions.complete([task.id]);
      stored = await get(task.id);
      expect(stored.isDone, isTrue);
      expect(await copiesOf(task.id), hasLength(1));
    });

    test("won't do records a won't-do copy", () async {
      final task = await add('Gym', due: today, rrule: 'FREQ=DAILY');
      await actions.markWontDo([task.id]);
      expect((await copiesOf(task.id)).single.status, TaskStatus.wontDo);
      expect((await get(task.id)).dueDate, today.addDays(1));
    });

    test('completing with subtasks resets the subtasks of a series',
        () async {
      final task = await add('Morning', due: today, rrule: 'FREQ=DAILY');
      final sub = await add('Stretch', parent: task.id);
      await actions.complete([task.id], withSubtasks: true);
      expect((await get(sub.id)).isOpen, isTrue);
      expect((await get(task.id)).dueDate, today.addDays(1));
    });
  });

  test('skip moves to the next occurrence without a copy', () async {
    final task = await add('Gym', due: today, rrule: 'FREQ=DAILY');
    final next = await actions.skipOccurrence(task.id);
    expect(next, today.addDays(1));
    expect((await get(task.id)).dueDate, today.addDays(1));
    expect(await copiesOf(task.id), isEmpty);
    expect(container.read(undoStackProvider)!.message,
        'Skipped. Next: Tomorrow');
    await undo();
    expect((await get(task.id)).dueDate, today);
  });

  test("Today's query: what is left plus what was closed today", () async {
    final overdue = await add('Overdue', due: today.addDays(-2));
    final open = await add('Open', due: today);
    final doneToday = await add('Done today', due: today);
    final doneEarlierForToday = await add('Done before', due: today);
    final oldDone = await add('Old', due: today.addDays(-5));
    final lateDoneToday = await add('Late', due: today.addDays(-3));
    final future = await add('Future', due: today.addDays(2));

    await data.tasks.update(
        oldDone.id,
        TaskPatch(
            status: TaskStatus.done,
            completedAt: Opt(referenceNow.subtract(const Duration(days: 4)))));
    await data.tasks.update(
        doneEarlierForToday.id,
        TaskPatch(
            status: TaskStatus.done,
            completedAt: Opt(referenceNow.subtract(const Duration(days: 1)))));
    await actions.complete([doneToday.id, lateDoneToday.id]);

    final startOfToday = DateTime(2026, 11, 28).toUtc();
    final items = await data.tasks.find(TaskQuery(
        dueTo: today, closedDueFrom: today, closedSince: startOfToday));
    expect({for (final item in items) item.task.title}, {
      overdue.title,
      open.title,
      doneToday.title,
      doneEarlierForToday.title,
      lateDoneToday.title,
    });
    expect(items.any((item) => item.id == future.id), isFalse);
  });
}
