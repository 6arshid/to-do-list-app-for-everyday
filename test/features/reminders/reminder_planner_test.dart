import 'package:everyday_todo/core/time/day.dart';
import 'package:everyday_todo/features/reminders/data/tz_wall_clock_zone.dart';
import 'package:everyday_todo/features/reminders/domain/reminder_planner.dart';
import 'package:everyday_todo/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// A zone with a fixed offset and no daylight saving.
class FixedZone extends WallClockZone {
  const FixedZone([this.offsetMinutes = 0]);

  final int offsetMinutes;

  @override
  DateTime instantOf(Day day, int minutes) =>
      DateTime.utc(day.year, day.month, day.day, 0, minutes - offsetMinutes);
}

final _t0 = DateTime.utc(2026, 1, 1);

Task task(
  String id, {
  Day? due,
  int? minutes,
  TaskStatus status = TaskStatus.open,
  String? rrule,
  RepeatBase? base,
  String title = 'Task',
  TaskKind kind = TaskKind.task,
}) =>
    Task(
      id: id,
      listId: 'inbox',
      title: title,
      kind: kind,
      status: status,
      dueDate: due,
      dueMinutes: minutes,
      rrule: rrule,
      repeatBase: base,
      seriesAnchor: rrule == null ? null : due,
      position: 1,
      createdAt: _t0,
      updatedAt: _t0,
    );

Reminder relative(String id, String taskId, int offset) => Reminder(
      id: id,
      taskId: taskId,
      kind: ReminderKind.relative,
      offsetMinutes: offset,
      createdAt: _t0,
      updatedAt: _t0,
    );

Reminder at(String id, String taskId, Day day, int minutes,
        {ReminderKind kind = ReminderKind.absolute}) =>
    Reminder(
      id: id,
      taskId: taskId,
      kind: kind,
      atDate: day,
      atMinutes: minutes,
      createdAt: _t0,
      updatedAt: _t0,
    );

const noSummary = PlannerSettings(dailySummaryEnabled: false);
const today = Day(2026, 3, 10);
final now = DateTime.utc(2026, 3, 10, 12); // noon, zone offset 0

List<PlannedNotification> plan(List<PlannerTask> tasks,
        {PlannerSettings settings = noSummary,
        WallClockZone zone = const FixedZone(),
        DateTime? at,
        Day? on}) =>
    planReminders(
      tasks: tasks,
      nowUtc: at ?? now,
      today: on ?? today,
      zone: zone,
      settings: settings,
    );

void main() {
  group('relative reminders', () {
    test('at the time and before it', () {
      final t = task('a', due: today, minutes: 15 * 60);
      final result = plan([
        PlannerTask(task: t, reminders: [relative('r0', 'a', 0), relative('r1', 'a', 30)]),
      ]);
      expect(result.map((p) => p.fireAt), [
        DateTime.utc(2026, 3, 10, 14, 30),
        DateTime.utc(2026, 3, 10, 15),
      ]);
      expect(result.first.taskId, 'a');
      expect(result.first.dueMinutes, 15 * 60);
    });

    test('a day before', () {
      final t = task('a', due: today.addDays(1), minutes: 13 * 60);
      final result = plan([
        PlannerTask(task: t, reminders: [relative('r', 'a', 24 * 60)]),
      ]);
      expect(result.single.fireAt, DateTime.utc(2026, 3, 10, 13));
    });

    test('an offset past midnight moves to the previous day', () {
      final t = task('a', due: today.addDays(2), minutes: 1 * 60);
      final result = plan([
        PlannerTask(task: t, reminders: [relative('r', 'a', 2 * 60)]),
      ]);
      expect(result.single.fireAt, DateTime.utc(2026, 3, 11, 23));
      expect(result.single.day, today.addDays(1));
      expect(result.single.minutes, 23 * 60);
    });

    test('an all-day task is reminded at the all-day time', () {
      final t = task('a', due: today.addDays(1));
      final result = plan([
        PlannerTask(task: t, reminders: [relative('r', 'a', 0)]),
      ], settings: const PlannerSettings(dailySummaryEnabled: false, allDayReminderMinutes: 8 * 60));
      expect(result.single.fireAt, DateTime.utc(2026, 3, 11, 8));
      expect(result.single.dueMinutes, isNull);
    });

    test('a task without a date has no relative reminder', () {
      final result = plan([
        PlannerTask(task: task('a'), reminders: [relative('r', 'a', 0)]),
      ]);
      expect(result, isEmpty);
    });
  });

  group('what is left out', () {
    test('past fire times', () {
      final t = task('a', due: today, minutes: 11 * 60);
      expect(plan([PlannerTask(task: t, reminders: [relative('r', 'a', 0)])]), isEmpty);
    });

    test('closed, deleted and note items, and deleted reminders', () {
      final due = today.addDays(1);
      final deleted = Reminder(
        id: 'x',
        taskId: 'e',
        kind: ReminderKind.relative,
        offsetMinutes: 0,
        createdAt: _t0,
        updatedAt: _t0,
        deletedAt: _t0,
      );
      final result = plan([
        PlannerTask(task: task('b', due: due, minutes: 600, status: TaskStatus.done), reminders: [relative('r1', 'b', 0)]),
        PlannerTask(task: task('c', due: due, minutes: 600, status: TaskStatus.wontDo), reminders: [relative('r2', 'c', 0)]),
        PlannerTask(task: task('d', due: due, minutes: 600, kind: TaskKind.note), reminders: [relative('r3', 'd', 0)]),
        PlannerTask(task: task('e', due: due, minutes: 600), reminders: [deleted]),
      ]);
      expect(result, isEmpty);
    });

    test('beyond the window', () {
      final t = task('a', due: today.addDays(15), minutes: 600);
      expect(plan([PlannerTask(task: t, reminders: [relative('r', 'a', 0)])]), isEmpty);
      final u = task('b', due: today.addDays(13), minutes: 600);
      expect(plan([PlannerTask(task: u, reminders: [relative('r', 'b', 0)])]), hasLength(1));
    });

    test('the cap keeps the soonest', () {
      final tasks = [
        for (var i = 0; i < 300; i++)
          PlannerTask(
            task: task('t$i', due: today.addDays(1 + i % 10), minutes: i),
            reminders: [relative('r$i', 't$i', 0)],
          ),
      ];
      final result = plan(tasks);
      expect(result, hasLength(200));
      for (var i = 1; i < result.length; i++) {
        expect(result[i].fireAt.isBefore(result[i - 1].fireAt), isFalse);
      }
      final latest = result.last.fireAt;
      final all = plan(tasks, settings: const PlannerSettings(dailySummaryEnabled: false, cap: 1000));
      expect(all.where((p) => p.fireAt.isBefore(latest)).length, lessThanOrEqualTo(200));
    });
  });

  group('absolute reminders and snooze', () {
    test('fire once at their own time, with or without a due date', () {
      final result = plan([
        PlannerTask(task: task('a'), reminders: [at('r', 'a', today, 18 * 60)]),
        PlannerTask(
          task: task('b', due: today.addDays(3), minutes: 600),
          reminders: [at('s', 'b', today, 12 * 60 + 10, kind: ReminderKind.snooze)],
        ),
      ]);
      expect(result.map((p) => (p.taskId, p.fireAt)), [
        ('b', DateTime.utc(2026, 3, 10, 12, 10)),
        ('a', DateTime.utc(2026, 3, 10, 18)),
      ]);
    });
  });

  group('recurring tasks', () {
    test('counted from the due date ring at each occurrence in the window', () {
      final t = task('a', due: today, minutes: 20 * 60, rrule: 'FREQ=DAILY', base: RepeatBase.dueDate);
      final result = plan([PlannerTask(task: t, reminders: [relative('r', 'a', 0)])]);
      // The window is 14 days from now: 20:00 on day 14 is past it.
      expect(result, hasLength(14));
      expect(result.first.day, today);
      expect(result.last.day, today.addDays(13));
    });

    test('a count limits the occurrences left', () {
      final t = task('a', due: today, minutes: 20 * 60, rrule: 'FREQ=DAILY;COUNT=3', base: RepeatBase.dueDate);
      final result = plan([PlannerTask(task: t, reminders: [relative('r', 'a', 0)])]);
      expect(result.map((p) => p.day), [today, today.addDays(1), today.addDays(2)]);
    });

    test('counted from completion ring only for the current occurrence', () {
      final t = task('a', due: today, minutes: 20 * 60, rrule: 'FREQ=DAILY', base: RepeatBase.completion);
      final result = plan([PlannerTask(task: t, reminders: [relative('r', 'a', 0)])]);
      expect(result.single.day, today);
    });
  });

  group('daily summary', () {
    const settings = PlannerSettings(dailySummaryMinutes: 8 * 60);

    test('counts today and overdue for each day, and skips empty days', () {
      final result = plan([
        PlannerTask(task: task('a', due: today.addDays(-1))),
        PlannerTask(task: task('b', due: today.addDays(1))),
        PlannerTask(task: task('c', due: today.addDays(1), status: TaskStatus.done)),
      ], settings: settings, at: DateTime.utc(2026, 3, 10, 6));
      final summaries = result.where((p) => p.kind == PlannedKind.summary).toList();
      expect(summaries.first.day, today);
      expect((summaries.first.todayCount, summaries.first.overdueCount), (0, 1));
      expect((summaries[1].todayCount, summaries[1].overdueCount), (1, 1));
      expect((summaries[2].todayCount, summaries[2].overdueCount), (0, 2));
      expect(summaries, hasLength(14));
    });

    test('nothing to do means no summary', () {
      final result = plan([PlannerTask(task: task('a'))], settings: settings);
      expect(result, isEmpty);
    });

    test('off', () {
      final result = plan([PlannerTask(task: task('a', due: today))],
          settings: const PlannerSettings(dailySummaryEnabled: false));
      expect(result, isEmpty);
    });
  });

  group('ids', () {
    test('are stable for the same content and change with it', () {
      final t = task('a', due: today, minutes: 15 * 60, title: 'Call');
      final r = [relative('r', 'a', 0)];
      final one = plan([PlannerTask(task: t, reminders: r)]).single.id;
      final two = plan([PlannerTask(task: t, reminders: r)]).single.id;
      final renamed = plan([
        PlannerTask(task: task('a', due: today, minutes: 15 * 60, title: 'Call mum'), reminders: r),
      ]).single.id;
      final moved = plan([
        PlannerTask(task: task('a', due: today, minutes: 16 * 60, title: 'Call'), reminders: r),
      ]).single.id;
      expect(one, two);
      expect(renamed, isNot(one));
      expect(moved, isNot(one));
      expect(one, inInclusiveRange(0, 0x7fffffff));
    });

    test('are unique within a plan', () {
      final tasks = [
        for (var i = 0; i < 150; i++)
          PlannerTask(
            task: task('t$i', due: today.addDays(1), minutes: 600),
            reminders: [relative('r$i', 't$i', 0)],
          ),
      ];
      final ids = plan(tasks).map((p) => p.id).toSet();
      expect(ids, hasLength(150));
    });
  });

  group('time zones', () {
    setUpAll(tzdata.initializeTimeZones);

    test('Copenhagen: a skipped minute moves to the end of the gap', () {
      final zone = TzWallClockZone(tz.getLocation('Europe/Copenhagen'));
      // 29 March 2026: 02:00 becomes 03:00.
      expect(zone.instantOf(const Day(2026, 3, 29), 2 * 60 + 30),
          DateTime.utc(2026, 3, 29, 1)); // 03:00 CEST
      expect(zone.instantOf(const Day(2026, 3, 29), 9 * 60),
          DateTime.utc(2026, 3, 29, 7)); // CEST, +2
      expect(zone.instantOf(const Day(2026, 3, 28), 9 * 60),
          DateTime.utc(2026, 3, 28, 8)); // CET, +1
      // 25 October 2026: back to +1.
      expect(zone.instantOf(const Day(2026, 10, 25), 9 * 60),
          DateTime.utc(2026, 10, 25, 8));
    });

    test('Tehran has no daylight saving since 2022', () {
      final zone = TzWallClockZone(tz.getLocation('Asia/Tehran'));
      expect(zone.instantOf(const Day(2026, 6, 1), 9 * 60),
          DateTime.utc(2026, 6, 1, 5, 30));
      expect(zone.instantOf(const Day(2026, 1, 1), 9 * 60),
          DateTime.utc(2026, 1, 1, 5, 30));
    });

    test('a daily task keeps its wall-clock time across the change', () {
      final zone = TzWallClockZone(tz.getLocation('Europe/Copenhagen'));
      final t = task('a', due: const Day(2026, 3, 27), minutes: 9 * 60, rrule: 'FREQ=DAILY', base: RepeatBase.dueDate);
      final result = planReminders(
        tasks: [PlannerTask(task: t, reminders: [relative('r', 'a', 0)])],
        nowUtc: DateTime.utc(2026, 3, 27, 0),
        today: const Day(2026, 3, 27),
        zone: zone,
        settings: const PlannerSettings(dailySummaryEnabled: false, windowDays: 3),
      );
      expect(result.map((p) => p.fireAt), [
        DateTime.utc(2026, 3, 27, 8),
        DateTime.utc(2026, 3, 28, 8),
        DateTime.utc(2026, 3, 29, 7),
      ]);
    });
  });
}
