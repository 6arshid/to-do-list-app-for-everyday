import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/adaptive_sheet.dart';
import '../../../core/design/widgets/app_icon.dart';
import '../../../core/l10n/fmt.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../dates/presentation/date_picker.dart';
import '../../settings/application/settings_controller.dart';
import '../../tasks/domain/schedule.dart';
import '../../tasks/domain/task.dart';

/// A task may carry this many reminders (§3.5).
const maxReminders = 5;

/// Offsets offered for a timed task, in minutes before.
const timedReminderPresets = [0, 5, 10, 15, 30, 60, 1440];

/// Offsets offered for an all-day task: on the day, or days before.
const allDayReminderPresets = [0, 1440, 2880];

/// One reminder in words: "At the time", "30 min before", "1 day before",
/// "Tomorrow, 18:00".
String reminderLabel(
  ReminderSpec spec, {
  required Fmt fmt,
  required AppLocalizations l10n,
  required Day today,
  required bool allDay,
  required int allDayMinutes,
}) {
  switch (spec.kind) {
    case ReminderKind.relative:
      final offset = spec.offsetMinutes ?? 0;
      if (offset == 0) {
        return allDay ? fmt.time(allDayMinutes) : l10n.reminderAtTime;
      }
      if (offset % 1440 == 0) {
        return fmt.digits(l10n.reminderDaysBefore(offset ~/ 1440));
      }
      return l10n.reminderBefore(fmt.duration(offset));
    case ReminderKind.absolute:
    case ReminderKind.snooze:
      return fmt.capitalise(l10n.reminderWhen(
        fmt.relativeDay(spec.atDate!, today: today),
        fmt.time(spec.atMinutes ?? 0),
      ));
  }
}

/// The reminders of a task in a few words, for a chip or a picker row.
String remindersSummary(
  List<ReminderSpec> reminders, {
  required Fmt fmt,
  required AppLocalizations l10n,
  required Day today,
  required bool allDay,
  required int allDayMinutes,
}) {
  if (reminders.isEmpty) return l10n.reminderNone;
  return fmt.list([
    for (final r in reminders)
      reminderLabel(r,
          fmt: fmt,
          l10n: l10n,
          today: today,
          allDay: allDay,
          allDayMinutes: allDayMinutes),
  ]);
}

/// Edits the reminders of a task planned on [schedule]. Returns the new
/// list, or null when dismissed.
Future<List<ReminderSpec>?> pickReminders(
  BuildContext context, {
  required List<ReminderSpec> current,
  required Schedule schedule,
}) {
  return showAdaptiveSheet<List<ReminderSpec>>(
    context,
    maxWidth: 400,
    builder: (context) =>
        ReminderEditor(initial: current, schedule: schedule),
  );
}

class ReminderEditor extends ConsumerStatefulWidget {
  const ReminderEditor({
    super.key,
    required this.initial,
    required this.schedule,
  });

  final List<ReminderSpec> initial;
  final Schedule schedule;

  @override
  ConsumerState<ReminderEditor> createState() => _ReminderEditorState();
}

class _ReminderEditorState extends ConsumerState<ReminderEditor> {
  late final List<ReminderSpec> _chosen = [
    for (final r in widget.initial)
      if (r.kind != ReminderKind.snooze) r,
  ];

  bool get _full => _chosen.length >= maxReminders;
  bool get _allDay => widget.schedule.minutes == null;

  void _toggle(ReminderSpec spec) {
    setState(() {
      if (!_chosen.remove(spec) && !_full) _chosen.add(spec);
    });
  }

  Future<void> _addAbsolute() async {
    final today = ref.read(todayProvider);
    final settings = ref.read(settingsProvider);
    final picked = await pickSchedule(
      context,
      initial: Schedule(
        date: widget.schedule.date ?? today,
        minutes: widget.schedule.minutes ?? settings.allDayReminderMinutes,
      ),
      showRepeat: false,
    );
    if (picked == null || picked.date == null || !mounted) return;
    final spec = ReminderSpec.absolute(
        picked.date!, picked.minutes ?? settings.allDayReminderMinutes);
    setState(() {
      if (!_chosen.contains(spec) && !_full) _chosen.add(spec);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(fmtProvider);
    final today = ref.watch(todayProvider);
    final allDayMinutes = ref.watch(
        settingsProvider.select((s) => s.allDayReminderMinutes));
    final colors = context.colors;
    final type = context.type;
    final dated = widget.schedule.date != null;

    String label(ReminderSpec spec) => reminderLabel(spec,
        fmt: fmt,
        l10n: l10n,
        today: today,
        allDay: _allDay,
        allDayMinutes: allDayMinutes);

    final presets = [
      if (dated)
        for (final offset in _allDay ? allDayReminderPresets : timedReminderPresets)
          ReminderSpec.relative(offset),
    ];
    final absolutes = [
      for (final r in _chosen)
        if (r.kind == ReminderKind.absolute) r,
    ];

    return SheetScaffold(
      title: l10n.fieldReminders,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const ValueKey('reminders-done'),
          onPressed: () => Navigator.of(context).pop(List.of(_chosen)),
          child: Text(l10n.actionDone),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final spec in presets)
            CheckboxListTile(
              value: _chosen.contains(spec),
              onChanged: !_chosen.contains(spec) && _full
                  ? null
                  : (_) => _toggle(spec),
              title: Text(label(spec), style: type.body),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding:
                  const EdgeInsetsDirectional.symmetric(horizontal: Space.x4),
            ),
          for (final spec in absolutes)
            CheckboxListTile(
              value: true,
              onChanged: (_) => _toggle(spec),
              title: Text(label(spec), style: type.body.tabular),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding:
                  const EdgeInsetsDirectional.symmetric(horizontal: Space.x4),
            ),
          ListTile(
            enabled: !_full,
            leading: const AppIcon(Ph.calendarPlus, size: 20),
            title: Text(l10n.reminderSpecificTime, style: type.body),
            contentPadding:
                const EdgeInsetsDirectional.symmetric(horizontal: Space.x6),
            onTap: _addAbsolute,
          ),
          if (_full)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: Space.x6, vertical: Space.x2),
              child: Text(l10n.reminderLimit,
                  style: type.bodyS.copyWith(color: colors.inkMuted)),
            ),
        ],
      ),
    );
  }
}
