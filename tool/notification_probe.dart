// Checks how Windows treats the app's toasts: shown now, scheduled ahead,
// and whether a scheduled one still appears after the process has exited.
//
//   flutter run -d windows -t tool/notification_probe.dart
//
// Prints PROBE lines, schedules a toast 40 seconds ahead and exits.
import 'dart:io';

import 'package:everyday_todo/app/notifications_wiring.dart';
import 'package:everyday_todo/core/platform/notification_gateway.dart';
import 'package:flutter/widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final gateway = createNotificationGateway();
  await gateway.init(
    onResponse: (r) => stdout.writeln('PROBE response ${r.actionId} ${r.payload}'),
    channelNames: const {},
  );
  stdout.writeln('PROBE pending before: ${await gateway.pendingIds()}');
  await gateway.show(const OsNotification(
    id: 777001,
    channel: NotificationChannel.reminders,
    title: 'Probe: shown now',
    body: 'Immediate toast',
    payload: 'task:probe',
    actions: [OsAction('complete', 'Complete'), OsAction('snooze', 'Snooze')],
  ));
  final at = DateTime.now().toUtc().add(const Duration(seconds: 40));
  await gateway.schedule(OsNotification(
    id: 777002,
    channel: NotificationChannel.reminders,
    title: 'Probe: scheduled',
    body: 'Fired at ${at.toLocal()}',
    payload: 'task:probe',
    fireAt: at,
    actions: const [OsAction('complete', 'Complete'), OsAction('snooze', 'Snooze')],
  ));
  stdout.writeln('PROBE scheduled for ${at.toLocal()}');
  stdout.writeln('PROBE pending after: ${await gateway.pendingIds()}');
  await Future<void>.delayed(const Duration(seconds: 3));
  stdout.writeln('PROBE exiting');
  exit(0);
}
