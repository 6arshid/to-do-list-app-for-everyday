import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/app_page.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/platform/notification_gateway.dart';
import '../../settings/presentation/settings_widgets.dart';
import '../application/reminder_scheduler.dart';

/// "Reminders not arriving?" (§3.5): a test notification, the permission
/// states, and what to do about them on this platform.
class RemindersHelpScreen extends ConsumerStatefulWidget {
  const RemindersHelpScreen({super.key});

  @override
  ConsumerState<RemindersHelpScreen> createState() =>
      _RemindersHelpScreenState();
}

class _RemindersHelpScreenState extends ConsumerState<RemindersHelpScreen>
    with WidgetsBindingObserver {
  PermissionState? _notifications;
  PermissionState? _exact;

  NotificationGateway get _gateway => ref.read(notificationGatewayProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The user may have changed a permission in the system settings.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load() async {
    final notifications = await _gateway.notificationPermission();
    final exact = await _gateway.exactAlarmPermission();
    if (!mounted) return;
    final exactChanged = _exact != null && _exact != exact;
    setState(() {
      _notifications = notifications;
      _exact = exact;
    });
    // Schedules made while exact alarms were refused are inexact.
    if (exactChanged) await ref.read(reminderSchedulerProvider).resync();
  }

  Future<void> _sendTest() async {
    final l10n = AppLocalizations.of(context);
    if (_notifications == PermissionState.denied) {
      await _gateway.requestNotificationPermission();
      await _load();
    }
    await _gateway.show(OsNotification(
      id: 1,
      channel: NotificationChannel.reminders,
      title: l10n.testNotificationTitle,
      body: l10n.testNotificationBody,
      payload: '',
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final type = context.type;
    final gutter = LayoutSize.of(context).gutter;

    String state(PermissionState? s) =>
        s == PermissionState.denied ? l10n.troubleBlocked : l10n.troubleAllowed;

    Widget note(String text) => Padding(
          padding: EdgeInsetsDirectional.symmetric(
              horizontal: gutter, vertical: Space.x2),
          child: Text(text, style: type.bodyS.copyWith(color: colors.inkMuted)),
        );

    return AppPage(
      title: l10n.settingsRemindersTrouble,
      showBack: true,
      body: ListView(
        padding: const EdgeInsetsDirectional.only(bottom: Space.x12),
        children: [
          SettingsSection(
            title: l10n.settingsNotifications,
            children: [
              SettingsLink(
                key: const ValueKey('send-test'),
                title: l10n.troubleSendTest,
                onTap: _sendTest,
              ),
              if (_notifications != null &&
                  _notifications != PermissionState.notNeeded)
                SettingsRow(
                  title: l10n.settingsNotifications,
                  trailing: Text(
                    state(_notifications),
                    style: type.body.copyWith(
                      color: _notifications == PermissionState.denied
                          ? colors.pomegranate
                          : colors.inkMuted,
                    ),
                  ),
                ),
              if (_exact != null && _exact != PermissionState.notNeeded) ...[
                SettingsRow(
                  title: l10n.troubleExactAlarms,
                  subtitle: _exact == PermissionState.denied
                      ? l10n.troubleExactDenied
                      : null,
                  trailing: Text(
                    state(_exact),
                    style: type.body.copyWith(color: colors.inkMuted),
                  ),
                ),
                if (_exact == PermissionState.denied)
                  SettingsLink(
                    title: l10n.troubleAllowExact,
                    onTap: () async {
                      await _gateway.requestExactAlarmPermission();
                      await _load();
                    },
                  ),
                note(l10n.troubleBattery),
              ],
              SettingsLink(
                title: l10n.troubleOpenSystem,
                onTap: _gateway.openSystemSettings,
              ),
              if (_gateway.buttonsNeedRunningApp)
                note(l10n.troubleWindowsButtons),
            ],
          ),
        ],
      ),
    );
  }
}
