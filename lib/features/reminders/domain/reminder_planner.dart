import '../../../core/l10n/calendar/calendar_system.dart';
import '../../../core/time/day.dart';
import '../../tasks/domain/recurrence.dart';
import '../../tasks/domain/task.dart';

/// Turns a wall-clock date and time into an instant in the device's current
/// time zone. A minute skipped by a daylight-saving change moves forward to
/// the next minute that exists.
abstract class WallClockZone {
  const WallClockZone();

  /// The UTC instant at which the local clock shows [day] at [minutes].
  DateTime instantOf(Day day, int minutes);
}

enum PlannedKind { task, summary }

/// One notification that should be registered with the operating system.
class PlannedNotification {
  const PlannedNotification({
    required this.id,
    required this.kind,
    required this.fireAt,
    required this.day,
    required this.minutes,
    this.taskId,
    this.title = '',
    this.dueDay,
    this.dueMinutes,
    this.todayCount = 0,
    this.overdueCount = 0,
  });

  /// Stable for the same content: a changed time or title gives a new id,
  /// so the scheduler only compares id sets.
  final int id;
  final PlannedKind kind;

  /// UTC.
  final DateTime fireAt;

  /// The wall-clock day and minute it fires at, for the notification text.
  final Day day;
  final int minutes;

  final String? taskId;
  final String title;

  /// The day of the occurrence it reminds of (a repeating task's own date
  /// for each occurrence), or null for a task without a date.
  final Day? dueDay;

  /// The task's planned time, or null for an all-day task.
  final int? dueMinutes;

  /// For the daily summary.
  final int todayCount;
  final int overdueCount;

  @override
  String toString() => 'Planned($kind $id $fireAt $taskId $title)';
}

/// What the planner needs to know about a task.
class PlannerTask {
  const PlannerTask({required this.task, this.reminders = const []});

  final Task task;
  final List<Reminder> reminders;
}

class PlannerSettings {
  const PlannerSettings({
    this.allDayReminderMinutes = 9 * 60,
    this.dailySummaryEnabled = true,
    this.dailySummaryMinutes = 8 * 60,
    this.windowDays = 14,
    this.cap = 200,
  });

  final int allDayReminderMinutes;
  final bool dailySummaryEnabled;
  final int dailySummaryMinutes;
  final int windowDays;
  final int cap;
}

/// The notifications that should exist at [nowUtc]: everything that fires
/// after now and within the window, soonest first, at most `cap`.
///
/// A recurring task counted from its due date is reminded at each of its
/// future occurrences in the window, so an ignored daily task still rings
/// tomorrow. Absolute reminders and snoozes fire once.
List<PlannedNotification> planReminders({
  required List<PlannerTask> tasks,
  required DateTime nowUtc,
  required Day today,
  required WallClockZone zone,
  PlannerSettings settings = const PlannerSettings(),
}) {
  final end = nowUtc.add(Duration(days: settings.windowDays));
  final lastDay = today.addDays(settings.windowDays);
  final out = <PlannedNotification>[];
  final usedIds = <int>{};

  void add(PlannedNotification Function(int id) make, String key) {
    var id = stableId(key);
    while (!usedIds.add(id)) {
      id = (id + 1) & 0x7fffffff;
    }
    out.add(make(id));
  }

  void addTask(Task task, Day? due, Day day, int minutes, String key) {
    final at = zone.instantOf(day, minutes);
    if (!at.isAfter(nowUtc) || at.isAfter(end)) return;
    add(
      (id) => PlannedNotification(
        id: id,
        kind: PlannedKind.task,
        fireAt: at,
        day: day,
        minutes: minutes,
        taskId: task.id,
        title: task.title,
        dueDay: due,
        dueMinutes: task.dueMinutes,
      ),
      '$key|${day.toIso()}|$minutes|${task.title}|$due|${task.dueMinutes}',
    );
  }

  for (final entry in tasks) {
    final task = entry.task;
    if (!task.isOpen || task.isDeleted || task.isNote) continue;

    final dueDays = <Day>[];
    if (task.dueDate != null) {
      dueDays.add(task.dueDate!);
      dueDays.addAll(_laterOccurrences(task, lastDay));
    }
    final base = task.dueMinutes ?? settings.allDayReminderMinutes;

    for (final r in entry.reminders) {
      if (r.deletedAt != null) continue;
      switch (r.kind) {
        case ReminderKind.relative:
          for (final day in dueDays) {
            final (d, m) = _shift(day, base - (r.offsetMinutes ?? 0));
            addTask(task, day, d, m, 'r:${r.id}');
          }
        case ReminderKind.absolute:
        case ReminderKind.snooze:
          if (r.atDate == null) continue;
          addTask(task, task.dueDate, r.atDate!, r.atMinutes ?? 0, 'r:${r.id}');
      }
    }
  }

  if (settings.dailySummaryEnabled) {
    final open = [
      for (final e in tasks)
        if (e.task.isOpen &&
            !e.task.isDeleted &&
            !e.task.isNote &&
            e.task.dueDate != null)
          e.task.dueDate!,
    ];
    for (var day = today; day <= lastDay; day = day.addDays(1)) {
      final at = zone.instantOf(day, settings.dailySummaryMinutes);
      if (!at.isAfter(nowUtc) || at.isAfter(end)) continue;
      final due = open.where((d) => d == day).length;
      final overdue = open.where((d) => d < day).length;
      // Calm: nothing planned and nothing late means no summary.
      if (due == 0 && overdue == 0) continue;
      add(
        (id) => PlannedNotification(
          id: id,
          kind: PlannedKind.summary,
          fireAt: at,
          day: day,
          minutes: settings.dailySummaryMinutes,
          todayCount: due,
          overdueCount: overdue,
        ),
        'summary|${day.toIso()}|${settings.dailySummaryMinutes}|$due|$overdue',
      );
    }
  }

  out.sort((a, b) {
    final c = a.fireAt.compareTo(b.fireAt);
    return c != 0 ? c : a.id.compareTo(b.id);
  });
  return out.length > settings.cap ? out.sublist(0, settings.cap) : out;
}

/// Occurrences after the current due date, up to [lastDay]. Only for rules
/// counted from the due date: a rule counted from completion has no known
/// next date until the task is done.
List<Day> _laterOccurrences(Task task, Day lastDay) {
  if (!task.isRecurring || task.repeatBase == RepeatBase.completion) {
    return const [];
  }
  final rule = RecurrenceRule.parse(task.rrule);
  if (rule == null) return const [];
  final engine = RecurrenceEngine.of(task.repeatCalendar ?? CalendarKind.gregorian);
  final anchor = task.seriesAnchor ?? task.dueDate!;
  // The stored count is what is left, including the current occurrence.
  final left = rule.count == null ? null : rule.count! - 1;
  if (left != null && left <= 0) return const [];
  final result = <Day>[];
  for (final day in engine.occurrences(rule.copyWith(clearCount: true), anchor)) {
    if (day > lastDay) break;
    if (day <= task.dueDate!) continue;
    if (left != null && result.length >= left) break;
    result.add(day);
  }
  return result;
}

/// [minutes] may be negative or past midnight (an offset of a day or more).
(Day, int) _shift(Day day, int minutes) {
  final days = minutes ~/ 1440 - (minutes % 1440 != 0 && minutes < 0 ? 1 : 0);
  final rest = minutes - days * 1440;
  return (day.addDays(days), rest);
}

/// FNV-1a, 31 bits, so it fits a notification id on every platform.
int stableId(String key) {
  var hash = 0x811c9dc5;
  for (final unit in key.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash & 0x7fffffff;
}
