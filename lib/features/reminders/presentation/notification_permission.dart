import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/platform/notification_gateway.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/domain/app_settings.dart';
import '../application/reminder_scheduler.dart';
import '../domain/reminder_planner.dart';

/// Asks for notification permission the first time a reminder exists, with
/// one sentence of explanation (§3.5). Never on first launch, and only once.
Future<void> askForNotificationsIfNeeded(
    BuildContext context, WidgetRef ref) async {
  final settings = ref.read(settingsProvider);
  if (settings.boolean(SettingKeys.notificationsAsked, orElse: false)) return;
  final gateway = ref.read(notificationGatewayProvider);
  if (await gateway.notificationPermission() != PermissionState.denied) return;
  final plan = await ref.read(reminderSchedulerProvider).plan();
  if (!plan.any((p) => p.kind == PlannedKind.task)) return;
  if (!context.mounted) return;

  final l10n = AppLocalizations.of(context);
  final allow = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.notificationPermissionTitle),
      content: Text(l10n.notificationPermissionBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.actionNotNow),
        ),
        FilledButton(
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.actionAllow),
        ),
      ],
    ),
  );
  await ref
      .read(settingsProvider.notifier)
      .setBool(SettingKeys.notificationsAsked, true);
  if (allow ?? false) await gateway.requestNotificationPermission();
}
