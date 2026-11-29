import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/phosphor.dart';
import '../../../core/design/widgets/dialogs.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/time/date_shortcuts.dart';
import '../../../core/time/day.dart';
import '../application/task_actions.dart';

/// A hook the date picker registers so the schedule menu can offer
/// "Pick a date". Null until the picker exists.
typedef DatePickerLauncher = Future<void> Function(
    BuildContext context, WidgetRef ref, List<String> taskIds);

DatePickerLauncher? scheduleWithPicker;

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
      if (scheduleWithPicker != null)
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
      if (context.mounted) await scheduleWithPicker!(context, ref, taskIds);
  }
}
