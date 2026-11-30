import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/adaptive_sheet.dart';
import '../../../core/design/widgets/app_icon.dart';
import '../../../core/design/widgets/dialogs.dart';
import '../../../core/l10n/calendar/calendar_system.dart';
import '../../../core/l10n/calendar/month_layout.dart';
import '../../../core/l10n/fmt.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/locale_profile.dart';
import '../../../core/providers.dart';
import '../../../core/time/date_shortcuts.dart';
import '../../../core/time/day.dart';
import '../../reminders/presentation/reminder_editor.dart';
import '../../settings/application/settings_controller.dart';
import '../../tasks/domain/recurrence.dart';
import '../../tasks/domain/schedule.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/presentation/recurrence_text.dart';
import 'month_grid.dart';

/// Opens the date picker on [initial]. Returns the chosen schedule, or null
/// when the picker was dismissed. A sheet on phones, a dialog elsewhere.
Future<Schedule?> pickSchedule(
  BuildContext context, {
  required Schedule initial,
  bool showRepeat = true,
}) async {
  final choice = await showAdaptiveSheet<ScheduleChoice>(
    context,
    maxWidth: 400,
    maxHeightFactor: 0.92,
    builder: (context) =>
        SchedulePicker(initial: initial, showRepeat: showRepeat),
  );
  return choice?.schedule;
}

/// What the picker returns when it also edits reminders.
class ScheduleChoice {
  const ScheduleChoice(this.schedule, this.reminders);

  final Schedule schedule;

  /// Null when the picker did not show reminders.
  final List<ReminderSpec>? reminders;
}

/// The picker with its Reminders row, for one task.
Future<ScheduleChoice?> pickScheduleAndReminders(
  BuildContext context, {
  required Schedule initial,
  required List<ReminderSpec> reminders,
}) {
  return showAdaptiveSheet<ScheduleChoice>(
    context,
    maxWidth: 400,
    maxHeightFactor: 0.92,
    builder: (context) =>
        SchedulePicker(initial: initial, reminders: reminders),
  );
}

/// Whether the picker offers to flip between Jalali and Gregorian: only
/// where both calendars are in daily use.
bool offersCalendarSwitch(LocaleProfile profile) =>
    profile.language == AppLanguage.fa ||
    profile.calendar == CalendarKind.jalali;

/// The repeat presets for a task planned on [date]: daily, every workday,
/// weekly on that weekday, monthly on that day and yearly on that date.
/// Monthly and yearly ones run in [calendar].
List<({RecurrenceRule rule, CalendarKind calendar})> repeatPresets(
  Day date, {
  required CalendarKind calendar,
  required LocaleProfile profile,
}) {
  final c = CalendarSystem.of(calendar).fromDay(date);
  final weekStart = profile.firstDayOfWeek;
  return [
    (
      rule: RecurrenceRule(frequency: Frequency.daily, weekStart: weekStart),
      calendar: CalendarKind.gregorian,
    ),
    (
      rule: RecurrenceRule(
        frequency: Frequency.weekly,
        weekdays: profile.workdays.toSet(),
        weekStart: weekStart,
      ),
      calendar: CalendarKind.gregorian,
    ),
    (
      rule: RecurrenceRule(
        frequency: Frequency.weekly,
        weekdays: {date.weekday},
        weekStart: weekStart,
      ),
      calendar: CalendarKind.gregorian,
    ),
    (
      rule: RecurrenceRule(
        frequency: Frequency.monthly,
        monthDay: c.day,
        weekStart: weekStart,
      ),
      calendar: calendar,
    ),
    (
      rule: RecurrenceRule(
        frequency: Frequency.yearly,
        month: c.month,
        monthDay: c.day,
        weekStart: weekStart,
      ),
      calendar: calendar,
    ),
  ];
}

/// Durations offered for a timed task, in minutes.
const durationPresets = [15, 30, 45, 60, 90, 120, 180];

/// The one custom date picker (§3.4): quick choices first, then the month
/// grid in either calendar, then rows for time, duration and repeat.
class SchedulePicker extends ConsumerStatefulWidget {
  const SchedulePicker({
    super.key,
    required this.initial,
    this.showRepeat = true,
    this.reminders,
  });

  final Schedule initial;
  final bool showRepeat;

  /// Shows the Reminders row when given.
  final List<ReminderSpec>? reminders;

  @override
  ConsumerState<SchedulePicker> createState() => _SchedulePickerState();
}

class _SchedulePickerState extends ConsumerState<SchedulePicker> {
  late Schedule _schedule = widget.initial;
  late List<ReminderSpec>? _reminders = widget.reminders;
  bool _remindersTouched = false;
  late CalendarKind _calendar = ref.read(localeProfileProvider).calendar;
  late MonthLayout _layout = _layoutAround(_schedule.date ?? _today);

  Day get _today => ref.read(todayProvider);

  MonthLayout _layoutAround(Day day) => MonthLayout.around(
    day,
    calendar: CalendarSystem.of(_calendar),
    firstDayOfWeek: ref.read(localeProfileProvider).firstDayOfWeek,
  );

  void _selectDate(Day? day) {
    setState(() {
      _schedule = day == null
          ? Schedule.none
          : _schedule.copyWith(date: Opt(day));
      if (day != null && !_layout.contains(day)) _layout = _layoutAround(day);
    });
  }

  /// A time or repeat needs a date; today stands in when there is none.
  Schedule get _dated => _schedule.date == null
      ? _schedule.copyWith(date: Opt(_today))
      : _schedule;

  void _flipCalendar() {
    setState(() {
      _calendar = _calendar.other;
      _layout = _layoutAround(_schedule.date ?? _today);
    });
  }

  Future<void> _pickTime() async {
    final profile = ref.read(localeProfileProvider);
    final pointer = ref.read(inputIdiomProvider) == InputIdiom.pointer;
    final current = _schedule.minutes ?? 9 * 60;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
      initialEntryMode: pointer
          ? TimePickerEntryMode.input
          : TimePickerEntryMode.dial,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(alwaysUse24HourFormat: profile.use24Hour),
        child: child!,
      ),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _schedule = _dated.copyWith(
        minutes: Opt(picked.hour * 60 + picked.minute),
      ),
    );
  }

  Future<void> _pickDuration(Offset anchor) async {
    final fmt = ref.read(fmtProvider);
    final l10n = AppLocalizations.of(context);
    final choice = await showActionMenu<int>(
      context,
      position: anchor,
      actions: [
        MenuAction(
          value: 0,
          label: l10n.noDuration,
          checked: _schedule.durationMinutes == null,
        ),
        for (final minutes in durationPresets)
          MenuAction(
            value: minutes,
            label: fmt.duration(minutes),
            checked: _schedule.durationMinutes == minutes,
          ),
      ],
    );
    if (choice == null || !mounted) return;
    setState(
      () => _schedule = _schedule.copyWith(
        durationMinutes: Opt(choice == 0 ? null : choice),
      ),
    );
  }

  Future<void> _pickRepeat(Offset anchor) async {
    final fmt = ref.read(fmtProvider);
    final l10n = AppLocalizations.of(context);
    final profile = ref.read(localeProfileProvider);
    final dated = _dated;
    final presets = repeatPresets(
      dated.date!,
      calendar: _calendar,
      profile: profile,
    );
    final currentRule = _schedule.rule?.toRRule();
    final choice = await showActionMenu<int>(
      context,
      position: anchor,
      actions: [
        MenuAction(
          value: -1,
          label: l10n.repeatNone,
          checked: currentRule == null,
        ),
        for (var i = 0; i < presets.length; i++)
          MenuAction(
            value: i,
            label: describeRecurrence(
              presets[i].rule,
              fmt: fmt,
              calendar: presets[i].calendar,
            ),
            checked:
                currentRule == presets[i].rule.toRRule() &&
                _schedule.calendar == presets[i].calendar,
          ),
      ],
    );
    if (choice == null || !mounted) return;
    setState(() {
      if (choice < 0) {
        _schedule = _schedule.copyWith(rule: const Opt(null));
      } else {
        final preset = presets[choice];
        _schedule = dated.copyWith(
          rule: Opt(preset.rule),
          calendar: preset.calendar,
          base: _schedule.rule == null ? RepeatBase.dueDate : _schedule.base,
        );
      }
    });
  }

  Future<void> _pickReminders() async {
    final picked = await pickReminders(
      context,
      current: _reminders ?? const [],
      schedule: _dated,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _reminders = picked;
      _remindersTouched = true;
    });
  }

  /// Relative reminders need a date; without one only absolute ones stay.
  List<ReminderSpec>? get _finalReminders {
    final reminders = _reminders;
    if (reminders == null) return null;
    if (_schedule.date != null) return reminders;
    return [
      for (final r in reminders)
        if (r.kind != ReminderKind.relative) r,
    ];
  }

  void _done() => Navigator.of(context).pop(ScheduleChoice(
        _schedule.normalised,
        // Untouched reminders are left for the default-reminder rule.
        _remindersTouched || _schedule.date == null ? _finalReminders : null,
      ));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(fmtProvider);
    final profile = ref.watch(localeProfileProvider);
    final today = ref.watch(todayProvider);
    final selected = _schedule.date;

    final quick = <_Quick>[
      _Quick(Ph.sunHorizon, l10n.dayToday, today),
      _Quick(Ph.sun, l10n.dayTomorrow, today.addDays(1)),
      _Quick(
        Ph.couch,
        l10n.quickThisWeekend,
        DateShortcuts.thisWeekend(today, profile.weekendStart),
      ),
      _Quick(
        Ph.calendarPlus,
        l10n.quickNextWeek,
        DateShortcuts.nextWeek(today, profile.firstDayOfWeek),
      ),
      _Quick(Ph.calendarX, l10n.noDate, null),
    ];

    final switcher = offersCalendarSwitch(profile)
        ? Tooltip(
            message: l10n.switchCalendarTo(fmt.calendarName(_calendar.other)),
            child: TextButton.icon(
              onPressed: _flipCalendar,
              icon: const AppIcon(Ph.arrowsLeftRight, size: 16),
              label: Text(fmt.calendarName(_calendar.other)),
            ),
          )
        : null;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter, control: true): _done,
      },
      child: SheetScaffold(
        title: l10n.fieldDate,
        trailing: switcher,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            key: const ValueKey('schedule-done'),
            onPressed: _done,
            child: Text(l10n.actionDone),
          ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: Space.x4,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final choice in quick)
                    Expanded(
                      child: _QuickTile(
                        icon: choice.icon,
                        label: choice.label,
                        hint: choice.day == null
                            ? null
                            : fmt.capitalise(
                                fmt.weekdayShort(choice.day!.weekday),
                              ),
                        // On a Saturday "Today" and "This weekend" are the
                        // same day; only the first of them is marked.
                        selected:
                            choice ==
                            quick.firstWhere(
                              (q) => q.day == selected,
                              orElse: () => const _Quick(Ph.x, '', _never),
                            ),
                        onTap: () => _selectDate(choice.day),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: Space.x3),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                Space.x6,
                0,
                Space.x3,
                0,
              ),
              child: MonthHeader(
                layout: _layout,
                onShift: (months) =>
                    setState(() => _layout = _layout.shifted(months)),
                onToday: _layout.contains(today)
                    ? null
                    : () => setState(() => _layout = _layoutAround(today)),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: Space.x4,
              ),
              child: MonthGrid(
                layout: _layout,
                selected: selected,
                onSelected: _selectDate,
              ),
            ),
            const SizedBox(height: Space.x2),
            const Divider(),
            _PickerRow(
              icon: Ph.clock,
              label: l10n.fieldTime,
              value: _schedule.minutes == null
                  ? l10n.noTime
                  : fmt.time(_schedule.minutes!),
              active: _schedule.minutes != null,
              onTap: (_) => _pickTime(),
              onClear: _schedule.minutes == null
                  ? null
                  : () => setState(
                      () => _schedule = _schedule.copyWith(
                        minutes: const Opt(null),
                        durationMinutes: const Opt(null),
                      ),
                    ),
            ),
            if (_schedule.minutes != null)
              _PickerRow(
                icon: Ph.hourglassSimple,
                label: l10n.fieldDuration,
                value: _schedule.durationMinutes == null
                    ? l10n.noDuration
                    : fmt.duration(_schedule.durationMinutes!),
                active: _schedule.durationMinutes != null,
                onTap: _pickDuration,
                onClear: _schedule.durationMinutes == null
                    ? null
                    : () => setState(
                        () => _schedule = _schedule.copyWith(
                          durationMinutes: const Opt(null),
                        ),
                      ),
              ),
            if (widget.showRepeat)
              _PickerRow(
                icon: Ph.repeat,
                label: l10n.fieldRepeat,
                value: _schedule.rule == null
                    ? l10n.repeatNone
                    : describeRecurrence(
                        _schedule.rule!,
                        fmt: fmt,
                        calendar: _schedule.calendar,
                        fromCompletion: _schedule.base == RepeatBase.completion,
                      ),
                active: _schedule.rule != null,
                onTap: _pickRepeat,
                onClear: _schedule.rule == null
                    ? null
                    : () => setState(
                        () => _schedule = _schedule.copyWith(
                          rule: const Opt(null),
                        ),
                      ),
              ),
            if (_reminders != null)
              _PickerRow(
                icon: Ph.bell,
                label: l10n.fieldReminders,
                value: remindersSummary(
                  _reminders!,
                  fmt: fmt,
                  l10n: l10n,
                  today: today,
                  allDay: _schedule.minutes == null,
                  allDayMinutes: ref.watch(settingsProvider
                      .select((s) => s.allDayReminderMinutes)),
                ),
                active: _reminders!.isNotEmpty,
                onTap: (_) => _pickReminders(),
                onClear: _reminders!.isEmpty
                    ? null
                    : () => setState(() {
                          _reminders = const [];
                          _remindersTouched = true;
                        }),
              ),
          ],
        ),
      ),
    );
  }
}

/// A date no quick choice lands on.
const _never = Day(0, 1, 1);

class _Quick {
  const _Quick(this.icon, this.label, this.day);

  final IconData icon;
  final String label;

  /// Null for "No date".
  final Day? day;
}

/// One quick choice: an icon over its name and, below, the weekday it
/// lands on. A rounded tile, filled softly when it is the chosen date.
class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.hint,
  });

  final IconData icon;
  final String label;
  final String? hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final foreground = selected ? colors.onPrimaryContainer : colors.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1),
        child: Material(
          color: selected ? colors.primaryContainer : Colors.transparent,
          borderRadius: Radii.chipAll,
          child: InkWell(
            onTap: onTap,
            borderRadius: Radii.chipAll,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.x2),
                // Five tiles share a phone's width; past 1.3 the names would
                // not fit, so they stop growing there, as calendar cells do.
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.3,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIcon(
                        icon,
                        size: 22,
                        color: selected ? colors.primary : colors.inkMuted,
                      ),
                      const SizedBox(height: Space.x1),
                      Text(
                        label,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: type.caption.copyWith(color: foreground),
                      ),
                      if (hint != null)
                        Text(
                          hint!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.caption.copyWith(
                            color: selected
                                ? colors.onPrimaryContainer
                                : colors.inkFaint,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A row below the grid: icon, name, the current value at the end edge
/// and a button that clears it.
class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.active,
    required this.onTap,
    this.onClear,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool active;

  /// Called with a global position to anchor a menu to.
  final ValueChanged<Offset> onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = AppLocalizations.of(context);
    return Builder(
      builder: (context) => InkWell(
        onTap: () => onTap(menuAnchorOf(context)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: Space.x6,
              end: onClear == null ? Space.x6 : Space.x2,
            ),
            child: Row(
              children: [
                AppIcon(icon, size: 20, color: colors.inkMuted),
                const SizedBox(width: Space.x3),
                Text(label, style: type.body),
                const SizedBox(width: Space.x3),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.body.tabular.copyWith(
                      color: active ? colors.primary : colors.inkMuted,
                    ),
                  ),
                ),
                if (onClear != null)
                  IconButton(
                    tooltip: l10n.actionClear,
                    onPressed: onClear,
                    icon: const AppIcon(Ph.x, size: 16),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A schedule as a short phrase for chips: "Tomorrow 17:00", with the
/// repeat in words when [withRepeat] is set.
String scheduleLabel(
  Schedule schedule,
  Fmt fmt,
  Day today, {
  bool withRepeat = false,
}) {
  final date = schedule.date;
  if (date == null) return '';
  final parts = <String>[fmt.relativeDay(date, today: today)];
  if (schedule.minutes != null) {
    var time = fmt.time(schedule.minutes!);
    final length = schedule.durationMinutes;
    if (length != null) time = '$time–${fmt.time(schedule.minutes! + length)}';
    parts.add(time);
  }
  final text = parts.join(' ');
  if (!withRepeat || schedule.rule == null) return text;
  final repeat = describeRecurrence(
    schedule.rule!,
    fmt: fmt,
    calendar: schedule.calendar,
    fromCompletion: schedule.base == RepeatBase.completion,
  );
  return fmt.list([text, repeat]);
}
