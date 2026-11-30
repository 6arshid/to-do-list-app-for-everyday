import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Notification channels (§3.16). On Windows they only select the sound.
enum NotificationChannel { reminders, summary }

/// One notification, already localised, ready for the operating system.
class OsNotification {
  const OsNotification({
    required this.id,
    required this.channel,
    required this.title,
    required this.body,
    required this.payload,
    this.fireAt,
    this.actions = const [],
  });

  final int id;
  final NotificationChannel channel;
  final String title;
  final String body;

  /// Read back when the notification or one of its buttons is pressed.
  final String payload;

  /// UTC. Null shows it at once.
  final DateTime? fireAt;
  final List<OsAction> actions;
}

class OsAction {
  const OsAction(this.id, this.label);

  final String id;
  final String label;
}

/// What came back from a pressed notification.
class OsResponse {
  const OsResponse({required this.payload, this.actionId});

  final String payload;

  /// Null when the body of the notification was pressed.
  final String? actionId;
}

enum PermissionState { granted, denied, notNeeded }

/// The operating system's notification service. Android and Windows use
/// `flutter_local_notifications`; tests use [NoopNotificationGateway].
abstract class NotificationGateway {
  /// [onResponse] runs on the main isolate when a notification is pressed
  /// while the app is running.
  Future<void> init({
    required void Function(OsResponse response) onResponse,
    required Map<NotificationChannel, String> channelNames,
  });

  /// The notification that launched the app, if one did.
  Future<OsResponse?> launchResponse();

  /// Ids of the notifications scheduled and not yet shown.
  Future<Set<int>> pendingIds();

  Future<void> schedule(OsNotification notification);

  Future<void> show(OsNotification notification);

  Future<void> cancel(int id);

  Future<PermissionState> notificationPermission();

  /// Asks once. Returns whether notifications may be shown.
  Future<bool> requestNotificationPermission();

  /// Android 12+: whether alarms may fire at the exact minute.
  Future<PermissionState> exactAlarmPermission();

  Future<void> requestExactAlarmPermission();

  /// Opens the system's notification settings for this app, where possible.
  Future<void> openSystemSettings();

  /// True where a notification's buttons act only while the app is running
  /// (Windows without an installed package): the help screen says so.
  bool get buttonsNeedRunningApp;
}

class NoopNotificationGateway implements NotificationGateway {
  NoopNotificationGateway();

  /// What would be registered, for tests.
  final Map<int, OsNotification> scheduled = {};
  final List<OsNotification> shown = [];

  @override
  Future<void> init({
    required void Function(OsResponse response) onResponse,
    required Map<NotificationChannel, String> channelNames,
  }) async {}

  @override
  Future<OsResponse?> launchResponse() async => null;

  @override
  Future<Set<int>> pendingIds() async => scheduled.keys.toSet();

  @override
  Future<void> schedule(OsNotification notification) async =>
      scheduled[notification.id] = notification;

  @override
  Future<void> show(OsNotification notification) async =>
      shown.add(notification);

  @override
  Future<void> cancel(int id) async => scheduled.remove(id);

  @override
  Future<PermissionState> notificationPermission() async =>
      PermissionState.granted;

  @override
  Future<bool> requestNotificationPermission() async => true;

  @override
  Future<PermissionState> exactAlarmPermission() async =>
      PermissionState.notNeeded;

  @override
  Future<void> requestExactAlarmPermission() async {}

  @override
  Future<void> openSystemSettings() async {}

  @override
  bool get buttonsNeedRunningApp => false;
}

final notificationGatewayProvider =
    Provider<NotificationGateway>((ref) => NoopNotificationGateway());
