import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/phosphor.dart';
import '../../../core/design/widgets/dialogs.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/time/date_shortcuts.dart';
import '../../../core/time/day.dart';
import '../../dates/presentation/date_picker.dart';
import '../../reminders/presentation/notification_permission.dart';
import '../application/task_actions.dart';
import '../application/task_providers.dart';
import '../domain/schedule.dart';
import '../domain/task.dart';
import 'task_commands.dart';

/// Opens the full date picker for [taskIds], starting from the schedule of
/// the first of them, and applies what is chosen to all of them.
Future<void> scheduleWithPicker(
    BuildContext context, WidgetRef ref, List<String> taskIds) async {
  if (taskIds.isEmpty) return;
  final first = await ref.taskById(taskIds.first);
  if (first == null || !context.mounted) return;
  final actions = ref.read(taskActionsProvider);
  if (taskIds.length > 1) {
    final chosen = await pickSchedule(context, initial: Schedule.of(first));
    if (chosen == null) return;
    await actions.setSchedule(taskIds, chosen);
    return;
  }
  final reminders = [
    for (final r in await ref.read(taskRepositoryProvider).remindersFor([first.id]))
      if (r.kind != ReminderKind.snooze) r.spec,
  ];
  if (!context.mounted) return;
  final chosen = await pickScheduleAndReminders(context,
      initial: Schedule.of(first), reminders: reminders);
  if (chosen == null) return;
  await actions.setSchedule(taskIds, chosen.schedule);
  if (chosen.reminders != null) {
    await actions.setReminders(first.id, chosen.reminders!);
  }
  if (context.mounted) await askForNotificationsIfNeeded(context, ref);
}

enum _Quick { today, tomorrow, weekend, nextWeek, none, pick }

/// The quick way to reschedule: Today, Tomorrow, This weekend, Next week,
/// No date, and the full date picker.
Future<void> showScheduleMenu(
  BuildContext context,
  WidgetRef ref,
  List<String> taskIds,
  Offset position,
) async {
  if (taskIds.isEmpty) return;
  final l10n = AppLocalizations.of(context);
  final fmt = ref.read(fmtProvider);
  final profile = ref.read(localeProfileProvider);
  final today = ref.read(todayProvider);
  final weekend = DateShortcuts.thisWeekend(today, profile.weekendStart);
  final nextWeek = DateShortcuts.nextWeek(today, profile.firstDayOfWeek);

  String hint(Day day) => fmt.capitalise(fmt.weekdayShort(day.weekday));

  final choice = await showActionMenu<_Quick>(
    context,
    position: position,
    actions: [
      MenuAction(
          value: _Quick.today,
          label: l10n.dayToday,
          icon: Ph.sunHorizon,
          shortcut: hint(today)),
      MenuAction(
          value: _Quick.tomorrow,
          label: l10n.dayTomorrow,
          icon: Ph.sun,
          shortcut: hint(today.addDays(1))),
      MenuAction(
          value: _Quick.weekend,
          label: l10n.quickThisWeekend,
          icon: Ph.couch,
          shortcut: hint(weekend)),
      MenuAction(
          value: _Quick.nextWeek,
          label: l10n.quickNextWeek,
          icon: Ph.calendarDots,
          shortcut: fmt.dayMonthShort(nextWeek)),
      MenuAction(value: _Quick.none, label: l10n.noDate, icon: Ph.prohibit),
      MenuAction(
          value: _Quick.pick,
          label: l10n.pickDate,
          icon: Ph.calendarBlank,
          dividerBefore: true),
    ],
  );
  if (choice == null) return;
  final actions = ref.read(taskActionsProvider);
  switch (choice) {
    case _Quick.today:
      await actions.setDue(taskIds, today);
    case _Quick.tomorrow:
      await actions.setDue(taskIds, today.addDays(1));
    case _Quick.weekend:
      await actions.setDue(taskIds, weekend);
    case _Quick.nextWeek:
      await actions.setDue(taskIds, nextWeek);
    case _Quick.none:
      await actions.setDue(taskIds, null);
    case _Quick.pick:
      if (context.mounted) await scheduleWithPicker(context, ref, taskIds);
  }
}
