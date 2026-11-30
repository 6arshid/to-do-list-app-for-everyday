import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/notification_gateway.dart';
import '../../../core/providers.dart';
import '../../../core/time/clock.dart';
import '../../../core/time/day.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/domain/app_settings.dart';
import '../../tasks/application/task_actions.dart';
import 'reminder_scheduler.dart';

/// Runs a notification button: Complete or Snooze. Used by the main isolate
/// and by the background isolate Android starts when the app is not
/// running. Returns whether [response] was a button it handled.
Future<bool> runReminderAction(
  OsResponse response, {
  required TaskActions actions,
  required AppSettings settings,
  required Clock clock,
}) async {
  final taskId = ReminderPayload.taskId(response.payload);
  if (taskId == null) return false;
  switch (response.actionId) {
    case ReminderAction.complete:
      await actions.complete([taskId]);
      return true;
    case ReminderAction.snooze:
      final (day, minutes) = snoozeTarget(clock, settings.snoozeMinutes);
      await actions.snooze(taskId, day, minutes);
      return true;
  }
  return false;
}

/// The wall-clock minute [minutes] from now.
(Day, int) snoozeTarget(Clock clock, int minutes) {
  final at = clock.now().add(Duration(minutes: minutes));
  return (Day.fromDateTime(at), at.hour * 60 + at.minute);
}

/// A notification was opened (its body pressed): the shell shows the task
/// and the snooze choices, then clears this.
class OpenedReminder extends Notifier<String?> {
  @override
  String? build() => null;

  void opened(String taskId) => state = taskId;

  void clear() => state = null;
}

final openedReminderProvider =
    NotifierProvider<OpenedReminder, String?>(OpenedReminder.new);

/// What the main isolate does with a pressed notification.
Future<void> handleResponse(Ref ref, OsResponse response) async {
  final handled = await runReminderAction(
    response,
    actions: ref.read(taskActionsProvider),
    settings: ref.read(settingsProvider),
    clock: ref.read(clockProvider),
  );
  if (handled) return;
  final taskId = ReminderPayload.taskId(response.payload);
  if (taskId != null) {
    ref.read(openedReminderProvider.notifier).opened(taskId);
  }
}

/// Starts notifications: initialises the gateway, handles a notification
/// that launched the app, and keeps the schedule in sync from then on.
final reminderBootProvider = FutureProvider<void>((ref) async {
  final gateway = ref.read(notificationGatewayProvider);
  final l10n = ref.read(l10nProvider);
  await gateway.init(
    onResponse: (response) => handleResponse(ref, response),
    channelNames: {
      NotificationChannel.reminders: l10n.notificationChannelReminders,
      NotificationChannel.summary: l10n.notificationChannelSummary,
    },
  );
  final launch = await gateway.launchResponse();
  if (launch != null) await handleResponse(ref, launch);
  ref.read(reminderSyncProvider);
});
