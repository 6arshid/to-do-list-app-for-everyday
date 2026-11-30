import 'package:everyday_todo/app/wiring.dart';
import 'package:everyday_todo/core/platform/notification_gateway.dart';
import 'package:everyday_todo/core/time/day.dart';
import 'package:everyday_todo/core/undo/undo_stack.dart';
import 'package:everyday_todo/features/lists/domain/task_list.dart';
import 'package:everyday_todo/features/reminders/application/reminder_responses.dart';
import 'package:everyday_todo/features/reminders/application/reminder_scheduler.dart';
import 'package:everyday_todo/features/reminders/domain/reminder_planner.dart';
import 'package:everyday_todo/features/settings/application/settings_controller.dart';
import 'package:everyday_todo/features/settings/domain/app_settings.dart';
import 'package:everyday_todo/features/tasks/application/task_actions.dart';
import 'package:everyday_todo/features/tasks/application/task_providers.dart';
import 'package:everyday_todo/features/tasks/domain/schedule.dart';
import 'package:everyday_todo/features/tasks/domain/task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/harness.dart';

void main() {
  late TestData data;
  late ProviderContainer container;
  late TaskActions actions;
  late NoopNotificationGateway gateway;
  late ReminderScheduler scheduler;

  // Saturday 28 November 2026, 10:00 local time.
  final today = Day.fromDateTime(referenceNow);

  Future<void> start({Map<String, String> settings = const {}}) async {
    data = TestData();
    await data.init();
    final values = {SettingKeys.timeFormat: 'h24', ...settings};
    for (final e in values.entries) {
      await data.settings.write(e.key, e.value);
    }
    settings = values;
    gateway = NoopNotificationGateway();
    container = ProviderContainer(
      overrides: [
        ...repositoryOverrides(
            database: data.database, clock: data.clock, newId: data.newId),
        notificationGatewayProvider.overrideWithValue(gateway),
        wallClockZoneProvider.overrideWithValue(const _LocalZone()),
        initialSettingsProvider.overrideWithValue(settings),
      ],
    );
    container.listen(listsProvider, (_, _) {});
    await container.read(listsProvider.future);
    actions = container.read(taskActionsProvider);
    scheduler = container.read(reminderSchedulerProvider);
  }

  tearDown(() async {
    container.dispose();
    await data.close();
  });

  Future<Task> add(String title, {Day? due, int? minutes}) => actions.add(
      TaskDraft(title: title, listId: inboxListId, dueDate: due, dueMinutes: minutes));

  List<OsNotification> scheduledTasks() => [
        for (final n in gateway.scheduled.values)
          if (n.channel == NotificationChannel.reminders) n,
      ]..sort((a, b) => a.fireAt!.compareTo(b.fireAt!));

  group('default reminder', () {
    test('a task added with a time gets one at the time', () async {
      await start();
      final task = await add('Call the dentist', due: today, minutes: 15 * 60);
      final reminders = await data.tasks.remindersFor([task.id]);
      expect(reminders.single.spec, const ReminderSpec.relative(0));
    });

    test('follows the setting, and "none" adds nothing', () async {
      await start(settings: {SettingKeys.defaultReminderOffset: '15'});
      final a = await add('A', due: today, minutes: 15 * 60);
      expect((await data.tasks.remindersFor([a.id])).single.offsetMinutes, 15);

      container.dispose();
      await data.close();
      await start(settings: {SettingKeys.defaultReminderOffset: 'none'});
      final b = await add('B', due: today, minutes: 15 * 60);
      expect(await data.tasks.remindersFor([b.id]), isEmpty);
    });

    test('an all-day task gets none', () async {
      await start();
      final task = await add('Groceries', due: today);
      expect(await data.tasks.remindersFor([task.id]), isEmpty);
    });

    test('giving a task a time adds one, and undo takes it away again',
        () async {
      await start();
      final task = await add('Groceries', due: today);
      await actions.setSchedule(
          [task.id], Schedule(date: today, minutes: 18 * 60));
      expect(await data.tasks.remindersFor([task.id]), hasLength(1));
      await container.read(undoStackProvider.notifier).undo();
      expect(await data.tasks.remindersFor([task.id]), isEmpty);
    });

    test('changing the time keeps the reminders the task has', () async {
      await start();
      final task = await add('Run', due: today, minutes: 15 * 60);
      await actions.setReminders(task.id, const [ReminderSpec.relative(30)]);
      await actions.setSchedule(
          [task.id], Schedule(date: today, minutes: 16 * 60));
      final reminders = await data.tasks.remindersFor([task.id]);
      expect(reminders.single.offsetMinutes, 30);
    });
  });

  group('sync', () {
    test('schedules what the plan holds, with text and buttons', () async {
      await start();
      await add('Call the dentist', due: today, minutes: 15 * 60);
      await scheduler.sync();
      final n = scheduledTasks().single;
      expect(n.title, 'Call the dentist');
      expect(n.body, '15:00');
      expect(n.fireAt, local(2026, 11, 28, 15));
      expect(n.actions.map((a) => a.id), ['complete', 'snooze']);
    });

    test('cancels what is no longer wanted', () async {
      await start();
      final task = await add('Call the dentist', due: today, minutes: 15 * 60);
      await scheduler.sync();
      expect(scheduledTasks(), hasLength(1));
      await actions.complete([task.id]);
      await scheduler.sync();
      expect(scheduledTasks(), isEmpty);
    });

    test('a moved task is rescheduled under a new id', () async {
      await start();
      final task = await add('Call', due: today, minutes: 15 * 60);
      await scheduler.sync();
      final before = scheduledTasks().single.id;
      await actions.setSchedule(
          [task.id], Schedule(date: today.addDays(1), minutes: 9 * 60));
      await scheduler.sync();
      final after = scheduledTasks().single;
      expect(after.id, isNot(before));
      expect(after.fireAt, local(2026, 11, 29, 9));
      expect(after.body, '09:00');
    });

    test('a reminder a day before says which day', () async {
      await start();
      final task = await add('Flight', due: today.addDays(2), minutes: 9 * 60);
      await actions.setReminders(task.id, const [ReminderSpec.relative(24 * 60)]);
      await scheduler.sync();
      final n = scheduledTasks().single;
      expect(n.fireAt, local(2026, 11, 29, 9));
      expect(n.body, 'Tomorrow, 09:00');
    });

    test('the daily summary counts today and overdue', () async {
      await start();
      await add('Late', due: today.addDays(-1));
      await add('Next', due: today.addDays(1));
      await scheduler.sync();
      final summaries = [
        for (final n in gateway.scheduled.values)
          if (n.channel == NotificationChannel.summary) n,
      ]..sort((a, b) => a.fireAt!.compareTo(b.fireAt!));
      // 08:00 today has passed at 10:00; the first is tomorrow's.
      expect(summaries.first.fireAt, local(2026, 11, 29, 8));
      expect(summaries.first.body, '1 task today, 1 overdue');
    });

    test('Persian text uses Persian digits', () async {
      await start(settings: {SettingKeys.language: 'fa'});
      await add('تماس', due: today, minutes: 15 * 60);
      await scheduler.sync();
      expect(scheduledTasks().single.body, '۱۵:۰۰');
    });
  });

  group('buttons', () {
    test('Complete closes the task', () async {
      await start();
      final task = await add('Call', due: today, minutes: 15 * 60);
      final handled = await runReminderAction(
        OsResponse(payload: ReminderPayload.task(task.id), actionId: 'complete'),
        actions: actions,
        settings: container.read(settingsProvider),
        clock: data.clock,
      );
      expect(handled, isTrue);
      expect((await data.tasks.get(task.id))!.isDone, isTrue);
    });

    test('Snooze reminds again after the snooze length', () async {
      await start(settings: {SettingKeys.snoozeMinutes: '15'});
      final task = await add('Call', due: today, minutes: 15 * 60);
      await runReminderAction(
        OsResponse(payload: ReminderPayload.task(task.id), actionId: 'snooze'),
        actions: actions,
        settings: container.read(settingsProvider),
        clock: data.clock,
      );
      await scheduler.sync();
      expect(scheduledTasks().map((n) => n.fireAt), [
        local(2026, 11, 28, 10, 15),
        local(2026, 11, 28, 15),
      ]);
    });

    test('pressing the body is not a button', () async {
      await start();
      final task = await add('Call', due: today, minutes: 15 * 60);
      final handled = await runReminderAction(
        OsResponse(payload: ReminderPayload.task(task.id)),
        actions: actions,
        settings: container.read(settingsProvider),
        clock: data.clock,
      );
      expect(handled, isFalse);
    });
  });
}

/// The machine's own zone, matching the local time the test clock keeps.
class _LocalZone extends WallClockZone {
  const _LocalZone();

  @override
  DateTime instantOf(Day day, int minutes) =>
      DateTime(day.year, day.month, day.day, 0, minutes).toUtc();
}

DateTime local(int y, int m, int d, [int h = 0, int min = 0]) =>
    DateTime(y, m, d, h, min).toUtc();
