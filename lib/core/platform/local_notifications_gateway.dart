import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'link_opener.dart';
import 'notification_gateway.dart';

/// The name of the top-level function that handles a button pressed while
/// the app is not running (Android). It is passed in by start-up so that
/// this file does not depend on features.
typedef BackgroundResponseHandler = void Function(NotificationResponse);

/// [NotificationGateway] on Android and Windows, through
/// `flutter_local_notifications`.
class LocalNotificationsGateway implements NotificationGateway {
  LocalNotificationsGateway({
    required this.appName,
    required this.windowsAppUserModelId,
    required this.windowsGuid,
    this.windowsIconPath,
    this.onBackgroundResponse,
  });

  final String appName;
  final String windowsAppUserModelId;
  final String windowsGuid;
  final String? windowsIconPath;
  final BackgroundResponseHandler? onBackgroundResponse;

  final _plugin = FlutterLocalNotificationsPlugin();
  Map<NotificationChannel, String> _channelNames = const {};

  static const _androidIcon = 'ic_stat_everyday';

  bool get _android => defaultTargetPlatform == TargetPlatform.android;

  AndroidFlutterLocalNotificationsPlugin? get _androidPlugin =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<void> init({
    required void Function(OsResponse response) onResponse,
    required Map<NotificationChannel, String> channelNames,
  }) async {
    _channelNames = channelNames;
    await _plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings(_androidIcon),
        windows: WindowsInitializationSettings(
          appName: appName,
          appUserModelId: windowsAppUserModelId,
          guid: windowsGuid,
          iconPath: windowsIconPath,
        ),
      ),
      onDidReceiveNotificationResponse: (r) => onResponse(decode(r)),
      onDidReceiveBackgroundNotificationResponse: onBackgroundResponse,
    );
    if (_android) {
      for (final channel in NotificationChannel.values) {
        await _androidPlugin?.createNotificationChannel(
          AndroidNotificationChannel(
            channel.name,
            channelNames[channel] ?? channel.name,
            importance: channel == NotificationChannel.reminders
                ? Importance.high
                : Importance.defaultImportance,
          ),
        );
      }
    }
  }

  /// Windows reports a pressed button's arguments as the payload; buttons
  /// are therefore given `action|payload` as their arguments.
  static OsResponse decode(NotificationResponse r) {
    final raw = r.payload ?? '';
    final action = r.actionId;
    if (action != null && action.isNotEmpty && action != raw) {
      return OsResponse(payload: raw, actionId: action);
    }
    final bar = raw.indexOf('|');
    if (r.notificationResponseType ==
            NotificationResponseType.selectedNotificationAction &&
        bar > 0) {
      return OsResponse(
          payload: raw.substring(bar + 1), actionId: raw.substring(0, bar));
    }
    return OsResponse(payload: raw);
  }

  @override
  Future<OsResponse?> launchResponse() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    final response = details?.notificationResponse;
    if (details == null || !details.didNotificationLaunchApp || response == null) {
      return null;
    }
    return decode(response);
  }

  @override
  Future<Set<int>> pendingIds() async =>
      {for (final p in await _plugin.pendingNotificationRequests()) p.id};

  NotificationDetails _details(OsNotification n) => NotificationDetails(
        android: AndroidNotificationDetails(
          n.channel.name,
          _channelNames[n.channel] ?? n.channel.name,
          importance: n.channel == NotificationChannel.reminders
              ? Importance.high
              : Importance.defaultImportance,
          priority: n.channel == NotificationChannel.reminders
              ? Priority.high
              : Priority.defaultPriority,
          category: n.channel == NotificationChannel.reminders
              ? AndroidNotificationCategory.reminder
              : null,
          styleInformation: BigTextStyleInformation(n.body),
          actions: [
            for (final a in n.actions) AndroidNotificationAction(a.id, a.label),
          ],
        ),
        windows: WindowsNotificationDetails(
          actions: [
            for (final a in n.actions)
              WindowsAction(
                content: a.label,
                arguments: '${a.id}|${n.payload}',
              ),
          ],
        ),
      );

  @override
  Future<void> schedule(OsNotification n) async {
    final when = tz.TZDateTime.from(n.fireAt!, tz.UTC);
    await _plugin.zonedSchedule(
      id: n.id,
      title: n.title,
      body: n.body,
      payload: n.payload,
      scheduledDate: when,
      notificationDetails: _details(n),
      androidScheduleMode: await _scheduleMode(),
    );
  }

  AndroidScheduleMode? _mode;

  Future<AndroidScheduleMode> _scheduleMode() async {
    if (!_android) return AndroidScheduleMode.exactAllowWhileIdle;
    if (_mode != null) return _mode!;
    final exact = await _androidPlugin?.canScheduleExactNotifications() ?? true;
    return _mode = exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  /// Forgets the cached exact-alarm state, after the user changed it.
  void refreshScheduleMode() => _mode = null;

  @override
  Future<void> show(OsNotification n) => _plugin.show(
        id: n.id,
        title: n.title,
        body: n.body,
        payload: n.payload,
        notificationDetails: _details(n),
      );

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<PermissionState> notificationPermission() async {
    if (!_android) return PermissionState.notNeeded;
    final enabled = await _androidPlugin?.areNotificationsEnabled() ?? true;
    return enabled ? PermissionState.granted : PermissionState.denied;
  }

  @override
  Future<bool> requestNotificationPermission() async {
    if (!_android) return true;
    return await _androidPlugin?.requestNotificationsPermission() ?? true;
  }

  @override
  Future<PermissionState> exactAlarmPermission() async {
    if (!_android) return PermissionState.notNeeded;
    final exact = await _androidPlugin?.canScheduleExactNotifications() ?? true;
    _mode = exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    return exact ? PermissionState.granted : PermissionState.denied;
  }

  @override
  Future<void> requestExactAlarmPermission() async {
    if (!_android) return;
    await _androidPlugin?.requestExactAlarmsPermission();
    refreshScheduleMode();
  }

  /// An installed MSIX registers the toast activator (pubspec `msix_config`);
  /// an unpackaged build has no way to be started by a toast.
  @override
  bool get buttonsNeedRunningApp => !_android && !_packaged;

  static bool get _packaged =>
      Platform.environment.containsKey('PACKAGE_FAMILY_NAME') ||
      Platform.resolvedExecutable.toLowerCase().contains(r'\windowsapps');

  @override
  Future<void> openSystemSettings() async {
    if (!_android) {
      await const SystemLinkOpener().open(Uri.parse('ms-settings:notifications'));
      return;
    }
    await _plugin.openAppNotificationSettings();
  }
}
