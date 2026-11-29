import '../../../core/l10n/calendar/calendar_system.dart';
import '../../../core/time/day.dart';
import 'recurrence.dart';
import 'task.dart';

/// When a task is planned: its date, time of day, duration and repeat. This
/// is what the date picker edits and what [TaskActions.setSchedule] writes.
class Schedule {
  const Schedule({
    this.date,
    this.minutes,
    this.durationMinutes,
    this.rule,
    this.base = RepeatBase.dueDate,
    this.calendar = CalendarKind.gregorian,
  });

  /// The schedule a task has now.
  factory Schedule.of(Task task) => Schedule(
        date: task.dueDate,
        minutes: task.dueDate == null ? null : task.dueMinutes,
        durationMinutes: task.durationMinutes,
        rule: RecurrenceRule.parse(task.rrule),
        base: task.repeatBase ?? RepeatBase.dueDate,
        calendar: task.repeatCalendar ?? CalendarKind.gregorian,
      );

  static const none = Schedule();

  /// The planned date, or null for an undated task.
  final Day? date;

  /// Minutes after midnight, or null for an all-day task.
  final int? minutes;
  final int? durationMinutes;

  /// The repeat, or null when the task does not repeat.
  final RecurrenceRule? rule;

  /// What the next occurrence is counted from.
  final RepeatBase base;

  /// The calendar the rule's months and days of month belong to.
  final CalendarKind calendar;

  bool get repeats => rule != null;

  Schedule copyWith({
    Opt<Day?>? date,
    Opt<int?>? minutes,
    Opt<int?>? durationMinutes,
    Opt<RecurrenceRule?>? rule,
    RepeatBase? base,
    CalendarKind? calendar,
  }) =>
      Schedule(
        date: date == null ? this.date : date.value,
        minutes: minutes == null ? this.minutes : minutes.value,
        durationMinutes: durationMinutes == null
            ? this.durationMinutes
            : durationMinutes.value,
        rule: rule == null ? this.rule : rule.value,
        base: base ?? this.base,
        calendar: calendar ?? this.calendar,
      );

  /// The same schedule with nothing that cannot stand on its own: no time
  /// or repeat without a date, no duration without a time.
  Schedule get normalised {
    if (date == null) return const Schedule();
    if (minutes == null && durationMinutes != null) {
      return copyWith(durationMinutes: const Opt(null));
    }
    return this;
  }

  /// Whether [other] repeats the same way, so that changing only the date
  /// postpones one occurrence instead of starting a new pattern.
  bool sameRepeat(Schedule other) =>
      rule?.toRRule() == other.rule?.toRRule() &&
      (rule == null || (base == other.base && calendar == other.calendar));

  @override
  bool operator ==(Object other) =>
      other is Schedule &&
      other.date == date &&
      other.minutes == minutes &&
      other.durationMinutes == durationMinutes &&
      sameRepeat(other);

  @override
  int get hashCode =>
      Object.hash(date, minutes, durationMinutes, rule?.toRRule());

  @override
  String toString() =>
      'Schedule($date ${minutes ?? '-'} ${durationMinutes ?? '-'} $rule)';
}
