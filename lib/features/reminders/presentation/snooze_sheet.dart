import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/metrics.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/adaptive_sheet.dart';
import '../../../core/design/widgets/app_icon.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../dates/presentation/date_picker.dart';
import '../../settings/application/settings_controller.dart';
import '../../tasks/application/task_actions.dart';
import '../../tasks/domain/schedule.dart';
import '../application/reminder_responses.dart';

/// "This evening" means this time, if it is still ahead.
const eveningMinutes = 18 * 60;

/// The larger snooze choices offered when a reminder is opened (§3.5):
/// the default length, 1 hour, this evening, tomorrow morning, or a time.
Future<void> showSnoozeChoices(
    BuildContext context, WidgetRef ref, String taskId) async {
  final l10n = AppLocalizations.of(context);
  final fmt = ref.read(fmtProvider);
  final clock = ref.read(clockProvider);
  final settings = ref.read(settingsProvider);
  final today = ref.read(todayProvider);
  final nowMinutes = clock.minutesNow();

  final choices = <(IconData, String, (Day, int)?)>[
    (
      Ph.bellSimpleZ,
      l10n.snoozeIn(fmt.duration(settings.snoozeMinutes)),
      snoozeTarget(clock, settings.snoozeMinutes),
    ),
    if (settings.snoozeMinutes != 60)
      (Ph.clockCountdown, l10n.snoozeIn(fmt.duration(60)), snoozeTarget(clock, 60)),
    if (nowMinutes < eveningMinutes - 30)
      (Ph.moon, l10n.snoozeThisEvening, (today, eveningMinutes)),
    (
      Ph.sunHorizon,
      l10n.snoozeTomorrowMorning,
      (today.addDays(1), settings.allDayReminderMinutes),
    ),
    (Ph.calendarDots, l10n.snoozePickTime, null),
  ];

  final picked = await showAdaptiveSheet<(Day, int)?>(
    context,
    maxWidth: 360,
    builder: (context) => SheetScaffold(
      title: l10n.snoozeTitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (icon, label, target) in choices)
            ListTile(
              leading: AppIcon(icon, size: 20),
              title: Text(label, style: context.type.body),
              trailing: target == null
                  ? null
                  : Text(fmt.time(target.$2), style: context.type.body.tabular),
              contentPadding:
                  const EdgeInsetsDirectional.symmetric(horizontal: Space.x6),
              onTap: () => Navigator.of(context).pop(target ?? (const Day(0, 1, 1), -1)),
            ),
        ],
      ),
    ),
  );
  if (picked == null || !context.mounted) return;

  var target = picked;
  if (target.$2 < 0) {
    final schedule = await pickSchedule(
      context,
      initial: Schedule(date: today, minutes: (nowMinutes ~/ 15 + 2) * 15 % 1440),
      showRepeat: false,
    );
    if (schedule?.date == null) return;
    target = (schedule!.date!, schedule.minutes ?? settings.allDayReminderMinutes);
  }

  final (day, minutes) = target;
  final when = day == today
      ? fmt.time(minutes)
      : l10n.reminderWhen(fmt.relativeDay(day, today: today), fmt.time(minutes));
  await ref.read(taskActionsProvider).snooze(
        taskId,
        day,
        minutes,
        message: l10n.snoozedUntil(when),
      );
}
