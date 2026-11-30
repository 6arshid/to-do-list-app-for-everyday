// End-to-end reminder check on a device, through the app's own code.
// ignore_for_file: avoid_print
//
//   flutter run -d <device> -t tool/reminder_probe_main.dart --dart-define=PROBE=add
//     adds "Reminder probe" due in 2 minutes (it gets the default reminder),
//     schedules it and exits, so the reminder must fire with the app gone.
//   flutter run -d <device> -t tool/reminder_probe_main.dart --dart-define=PROBE=check
//     prints the probe task's status (after pressing Complete on the
//     notification, it should be done).
import 'dart:io' show exit;

import 'package:everyday_todo/app/notifications_wiring.dart';
import 'package:everyday_todo/app/wiring.dart';
import 'package:everyday_todo/core/database/open_database.dart';
import 'package:everyday_todo/core/platform/notification_gateway.dart';
import 'package:everyday_todo/core/providers.dart';
import 'package:everyday_todo/core/time/clock.dart';
import 'package:everyday_todo/features/lists/data/drift_list_repository.dart';
import 'package:everyday_todo/features/lists/domain/task_list.dart';
import 'package:everyday_todo/features/reminders/application/reminder_scheduler.dart';
import 'package:everyday_todo/features/reminders/data/device_zone.dart';
import 'package:everyday_todo/features/settings/application/settings_controller.dart';
import 'package:everyday_todo/features/settings/data/drift_settings_repository.dart';
import 'package:everyday_todo/features/tasks/application/task_actions.dart';
import 'package:everyday_todo/features/tasks/application/task_providers.dart';
import 'package:everyday_todo/features/tasks/domain/task.dart';
import 'package:everyday_todo/features/tasks/domain/task_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

const _mode = String.fromEnvironment('PROBE', defaultValue: 'add');
const _title = 'Reminder probe';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const clock = SystemClock();
  const uuid = Uuid();
  final database = openAppDatabase();
  await DriftListRepository(database, clock, uuid.v4).ensureInbox('Inbox');
  final gateway = createNotificationGateway();
  final container = ProviderContainer(overrides: [
    ...repositoryOverrides(database: database, clock: clock, newId: uuid.v4),
    initialSettingsProvider.overrideWithValue(
        await DriftSettingsRepository(database, clock).loadAll()),
    notificationGatewayProvider.overrideWithValue(gateway),
    wallClockZoneProvider.overrideWithValue(await DeviceZone.load()),
  ]);
  container.listen(listsProvider, (_, _) {});
  await container.read(listsProvider.future);
  final l10n = container.read(l10nProvider);
  await gateway.init(onResponse: (_) {}, channelNames: {
    NotificationChannel.reminders: l10n.notificationChannelReminders,
    NotificationChannel.summary: l10n.notificationChannelSummary,
  });
  final tasks = container.read(taskRepositoryProvider);
  final found = await tasks.find(const TaskQuery(statuses: {TaskStatus.open}));
  final probes = [for (final t in found) if (t.task.title == _title) t.task];

  if (_mode == 'check') {
    final all = await tasks.find(const TaskQuery());
    for (final t in all) {
      if (t.task.title == _title) {
        print('PROBE ${t.task.id} status=${t.task.status.name}');
      }
    }
    print('PROBE pending ${await gateway.pendingIds()}');
  } else {
    print('PROBE notifications ${await gateway.notificationPermission()}'
        ' exact ${await gateway.exactAlarmPermission()}');
    if (await gateway.notificationPermission() == PermissionState.denied) {
      print('PROBE asking for permission');
      await gateway.requestNotificationPermission();
    }
    final actions = container.read(taskActionsProvider);
    if (probes.isNotEmpty) await actions.complete([for (final p in probes) p.id]);
    final at = clock.now().add(const Duration(minutes: 2));
    final task = await actions.add(TaskDraft(
      title: _title,
      listId: inboxListId,
      dueDate: clock.today(),
      dueMinutes: at.hour * 60 + at.minute,
    ));
    await container.read(reminderSchedulerProvider).sync();
    print('PROBE added ${task.id} for ${at.hour}:${at.minute}');
    print('PROBE pending ${await gateway.pendingIds()}');
  }
  container.dispose();
  await database.close();
  // The plugin saves its schedule (restored after a reboot) asynchronously;
  // let that reach the disk before the process goes.
  await Future<void>.delayed(const Duration(seconds: 3));
  print('PROBE done');
  exit(0);
}
