import 'dart:io';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:workmanager/workmanager.dart';

import '../core/database/open_database.dart';
import '../core/platform/local_notifications_gateway.dart';
import '../core/platform/notification_gateway.dart';
import '../core/providers.dart';
import '../core/time/clock.dart';
import '../features/reminders/application/reminder_responses.dart';
import '../features/reminders/application/reminder_scheduler.dart';
import '../features/reminders/data/device_zone.dart';
import '../features/settings/application/settings_controller.dart';
import '../features/settings/data/drift_settings_repository.dart';
import '../features/tasks/application/task_actions.dart';
import 'app_info.dart';
import 'wiring.dart';

/// The COM class id Windows uses to bring toast activations back to the app.
/// Fixed for the life of the app; changing it orphans scheduled toasts.
const _windowsToastGuid = '44e5daf5-ef1c-4382-973a-4a3143fd9fe0';

LocalNotificationsGateway createNotificationGateway() {
  String? icon;
  if (Platform.isWindows) {
    final candidate = p.join(p.dirname(Platform.resolvedExecutable), 'data',
        'flutter_assets', 'assets', 'branding', 'app_icon.png');
    if (File(candidate).existsSync()) icon = candidate;
  }
  return LocalNotificationsGateway(
    appName: AppInfo.name,
    windowsAppUserModelId: AppInfo.windowsAppUserModelId,
    windowsGuid: _windowsToastGuid,
    windowsIconPath: icon,
    onBackgroundResponse: notificationBackground,
  );
}

/// Android runs this in a separate isolate when a notification button is
/// pressed while the app is not in the foreground: it opens the same
/// database, completes or snoozes the task, and re-plans.
@pragma('vm:entry-point')
void notificationBackground(NotificationResponse response) {
  _inBackground((container) => runReminderAction(
        LocalNotificationsGateway.decode(response),
        actions: container.read(taskActionsProvider),
        settings: container.read(settingsProvider),
        clock: container.read(clockProvider),
      ));
}

/// The daily Android job: extends the 14-day reminder window even when the
/// app is not opened.
@pragma('vm:entry-point')
void reminderJobDispatcher() {
  Workmanager().executeTask((task, input) async {
    await _inBackground((_) async {});
    return true;
  });
}

const _dailyJob = 'everyday.replan';

/// Registers the daily job once; Android keeps it across reboots.
Future<void> registerDailyReminderJob() async {
  if (!Platform.isAndroid) return;
  await Workmanager().initialize(reminderJobDispatcher);
  await Workmanager().registerPeriodicTask(
    _dailyJob,
    _dailyJob,
    frequency: const Duration(hours: 24),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
  );
}

/// Opens the database and the app's providers in a background isolate,
/// runs [action], re-plans, and closes everything again.
Future<void> _inBackground(
    Future<void> Function(ProviderContainer container) action) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  const clock = SystemClock();
  const uuid = Uuid();
  final database = openAppDatabase();
  final container = ProviderContainer(overrides: [
    ...repositoryOverrides(
        database: database, clock: clock, newId: () => uuid.v4()),
    initialSettingsProvider.overrideWithValue(
        await DriftSettingsRepository(database, clock).loadAll()),
    notificationGatewayProvider.overrideWithValue(createNotificationGateway()),
    wallClockZoneProvider.overrideWithValue(await DeviceZone.load()),
  ]);
  try {
    final l10n = container.read(l10nProvider);
    await container.read(notificationGatewayProvider).init(
      onResponse: (_) {},
      channelNames: {
        NotificationChannel.reminders: l10n.notificationChannelReminders,
        NotificationChannel.summary: l10n.notificationChannelSummary,
      },
    );
    await action(container);
    await container.read(reminderSchedulerProvider).sync();
  } finally {
    container.dispose();
    await database.close();
  }
}
