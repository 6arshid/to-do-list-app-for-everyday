import '../../../core/l10n/calendar/calendar_system.dart';
import '../../../core/time/day.dart';

enum Frequency { daily, weekly, monthly, yearly }

/// A recurrence pattern. It is stored as an RFC 5545 RRULE string; which
/// calendar its months and days of month belong to (Gregorian or Jalali) and
/// what it counts from (the due date or the completion) are stored beside it.
class RecurrenceRule {
  const RecurrenceRule({
    required this.frequency,
    this.interval = 1,
    this.weekdays = const {},
    this.monthDay,
    this.nth,
    this.nthWeekday,
    this.month,
    this.count,
    this.until,
    this.weekStart = DateTime.monday,
  });

  final Frequency frequency;

  /// Every [interval] days, weeks, months or years.
  final int interval;

  /// Weekly: the ISO weekdays it falls on. Empty means the anchor's weekday.
  final Set<int> weekdays;

  /// Monthly and yearly: the day of the month, or -1 for the last day.
  /// Null means the anchor's day (or the [nth] weekday when that is set).
  final int? monthDay;

  /// Monthly: with [nthWeekday], the first (1) to fourth (4) or last (-1)
  /// such weekday of the month.
  final int? nth;
  final int? nthWeekday;

  /// Yearly: the month, in the rule's calendar. Null means the anchor's.
  final int? month;

  /// Ends after this many occurrences, or never when null.
  final int? count;

  /// Ends after this date (inclusive), or never when null.
  final Day? until;

  /// The ISO weekday weeks start on, which matters for "every 2 weeks on
  /// Saturday and Monday": Saturday for Persian users.
  final int weekStart;

  bool get hasEnd => count != null || until != null;

  RecurrenceRule copyWith({int? count, bool clearCount = false, Day? until}) =>
      RecurrenceRule(
        frequency: frequency,
        interval: interval,
        weekdays: weekdays,
        monthDay: monthDay,
        nth: nth,
        nthWeekday: nthWeekday,
        month: month,
        count: clearCount ? null : (count ?? this.count),
        until: until ?? this.until,
        weekStart: weekStart,
      );

  static const _dayCodes = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];

  static String _code(int isoWeekday) => _dayCodes[isoWeekday - 1];

  static int? _weekdayOf(String code) {
    final index = _dayCodes.indexOf(code);
    return index < 0 ? null : index + 1;
  }

  /// The RRULE value, without the `RRULE:` prefix.
  String toRRule() {
    final parts = <String>[
      'FREQ=${frequency.name.toUpperCase()}',
      if (interval != 1) 'INTERVAL=$interval',
    ];
    if (frequency == Frequency.weekly && weekdays.isNotEmpty) {
      final sorted = weekdays.toList()..sort();
      parts.add('BYDAY=${sorted.map(_code).join(',')}');
    }
    if (nth != null && nthWeekday != null) {
      parts.add('BYDAY=$nth${_code(nthWeekday!)}');
    }
    if (month != null) parts.add('BYMONTH=$month');
    if (monthDay != null) parts.add('BYMONTHDAY=$monthDay');
    if (count != null) parts.add('COUNT=$count');
    if (until != null) parts.add('UNTIL=${until!.toIso().replaceAll('-', '')}');
    if (weekStart != DateTime.monday) parts.add('WKST=${_code(weekStart)}');
    return parts.join(';');
  }

  /// Reads an RRULE value. Returns null for anything this app cannot repeat.
  static RecurrenceRule? parse(String? rrule) {
    if (rrule == null || rrule.trim().isEmpty) return null;
    var text = rrule.trim().toUpperCase();
    if (text.startsWith('RRULE:')) text = text.substring(6);
    final fields = <String, String>{};
    for (final part in text.split(';')) {
      final eq = part.indexOf('=');
      if (eq <= 0) continue;
      fields[part.substring(0, eq)] = part.substring(eq + 1);
    }
    final frequency = switch (fields['FREQ']) {
      'DAILY' => Frequency.daily,
      'WEEKLY' => Frequency.weekly,
      'MONTHLY' => Frequency.monthly,
      'YEARLY' => Frequency.yearly,
      _ => null,
    };
    if (frequency == null) return null;

    final weekdays = <int>{};
    int? nth;
    int? nthWeekday;
    final byDay = fields['BYDAY'];
    if (byDay != null) {
      for (final token in byDay.split(',')) {
        final match = RegExp(r'^([+-]?\d+)?([A-Z]{2})$').firstMatch(token.trim());
        if (match == null) continue;
        final weekday = _weekdayOf(match.group(2)!);
        if (weekday == null) continue;
        final ordinal = match.group(1);
        if (ordinal == null) {
          weekdays.add(weekday);
        } else {
          nth = int.parse(ordinal);
          nthWeekday = weekday;
        }
      }
    }
    Day? until;
    final untilText = fields['UNTIL'];
    if (untilText != null && untilText.length >= 8) {
      until = Day.tryParse('${untilText.substring(0, 4)}-'
          '${untilText.substring(4, 6)}-${untilText.substring(6, 8)}');
    }
    final interval = int.tryParse(fields['INTERVAL'] ?? '') ?? 1;
    return RecurrenceRule(
      frequency: frequency,
      interval: interval < 1 ? 1 : interval,
      weekdays: frequency == Frequency.weekly ? weekdays : const {},
      monthDay: int.tryParse(fields['BYMONTHDAY'] ?? ''),
      nth: nth,
      nthWeekday: nthWeekday,
      month: int.tryParse(fields['BYMONTH'] ?? ''),
      count: int.tryParse(fields['COUNT'] ?? ''),
      until: until,
      weekStart: _weekdayOf(fields['WKST'] ?? '') ?? DateTime.monday,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RecurrenceRule && other.toRRule() == toRRule();

  @override
  int get hashCode => toRRule().hashCode;

  @override
  String toString() => toRRule();
}

/// Expands recurrence rules in either calendar. A Jalali rule is real, not a
/// conversion: "monthly on day 1" lands on the first of every Jalali month,
/// and a yearly Jalali rule keeps its Jalali date.
class RecurrenceEngine {
  const RecurrenceEngine(this.calendar);

  factory RecurrenceEngine.of(CalendarKind kind) =>
      RecurrenceEngine(CalendarSystem.of(kind));

  final CalendarSystem calendar;

  /// A guard against runaway loops on rules that can never match again.
  static const _maxSteps = 200000;

  /// The occurrence dates in order, starting with the first one on or after
  /// [anchor]. The rule's count and end date are honoured.
  Iterable<Day> occurrences(RecurrenceRule rule, Day anchor) sync* {
    var produced = 0;
    for (final day in _unbounded(rule, anchor)) {
      if (rule.until != null && day > rule.until!) return;
      yield day;
      produced++;
      if (rule.count != null && produced >= rule.count!) return;
    }
  }

  /// The first occurrence strictly after [after], or null when the rule has
  /// ended by then.
  Day? next(RecurrenceRule rule, Day anchor, {required Day after}) {
    for (final day in occurrences(rule, anchor)) {
      if (day > after) return day;
    }
    return null;
  }

  /// The first occurrence on or after [from].
  Day? firstOnOrAfter(RecurrenceRule rule, Day anchor, Day from) {
    for (final day in occurrences(rule, anchor)) {
      if (day >= from) return day;
    }
    return null;
  }

  /// The occurrences that fall within [from]..[to], both inclusive.
  List<Day> between(RecurrenceRule rule, Day anchor, Day from, Day to) {
    final result = <Day>[];
    for (final day in occurrences(rule, anchor)) {
      if (day > to) break;
      if (day >= from) result.add(day);
    }
    return result;
  }

  /// One interval after [day]: the next date for a rule that counts from
  /// the completion instead of the due date.
  Day addInterval(RecurrenceRule rule, Day day) {
    switch (rule.frequency) {
      case Frequency.daily:
        return day.addDays(rule.interval);
      case Frequency.weekly:
        return day.addDays(7 * rule.interval);
      case Frequency.monthly:
        final c = calendar.fromDay(day);
        final target = calendar.addMonths(c.year, c.month, rule.interval);
        return calendar.toDayClamped(target.year, target.month, c.day);
      case Frequency.yearly:
        final c = calendar.fromDay(day);
        return calendar.toDayClamped(c.year + rule.interval, c.month, c.day);
    }
  }

  Iterable<Day> _unbounded(RecurrenceRule rule, Day anchor) sync* {
    final interval = rule.interval < 1 ? 1 : rule.interval;
    switch (rule.frequency) {
      case Frequency.daily:
        for (var k = 0; k < _maxSteps; k++) {
          yield anchor.addDays(k * interval);
        }

      case Frequency.weekly:
        final days = (rule.weekdays.isEmpty ? {anchor.weekday} : rule.weekdays)
            .map((weekday) => (weekday - rule.weekStart + 7) % 7)
            .toList()
          ..sort();
        final firstWeek = anchor.previousOrSame(rule.weekStart);
        for (var k = 0; k < _maxSteps; k++) {
          final week = firstWeek.addDays(7 * interval * k);
          for (final offset in days) {
            final day = week.addDays(offset);
            if (day >= anchor) yield day;
          }
        }

      case Frequency.monthly:
        final start = calendar.fromDay(anchor);
        final monthDay = rule.monthDay ?? start.day;
        for (var k = 0; k < _maxSteps; k++) {
          final m = calendar.addMonths(start.year, start.month, k * interval);
          final Day? day;
          if (rule.nth != null && rule.nthWeekday != null) {
            day = calendar.nthWeekdayOfMonth(
                m.year, m.month, rule.nthWeekday!, rule.nth!);
          } else if (monthDay == -1) {
            day = calendar.lastDayOfMonth(m.year, m.month);
          } else {
            // A day the month does not have clamps to its last day.
            day = calendar.toDayClamped(m.year, m.month, monthDay);
          }
          if (day != null && day >= anchor) yield day;
        }

      case Frequency.yearly:
        final start = calendar.fromDay(anchor);
        final month = rule.month ?? start.month;
        final monthDay = rule.monthDay ?? start.day;
        for (var k = 0; k < _maxSteps; k++) {
          final year = start.year + k * interval;
          final day = monthDay == -1
              ? calendar.lastDayOfMonth(year, month)
              : calendar.toDayClamped(year, month, monthDay);
          if (day >= anchor) yield day;
        }
    }
  }
}

/// What completing one occurrence of a recurring task leads to.
class RecurrenceStep {
  const RecurrenceStep({required this.nextDue, required this.rule});

  /// The date the task moves to.
  final Day nextDue;

  /// The rule to store afterwards: the same, or with one fewer occurrence
  /// left when it ends after a count.
  final RecurrenceRule rule;
}

/// Works out where a recurring task goes when its current occurrence is
/// completed or skipped on [today]. Returns null when the series has ended,
/// in which case the task simply stays completed.
///
/// Counting from the due date, the next occurrence is the first rule date
/// after the later of the current due date and today, so missed occurrences
/// never pile up. Counting from completion, it is today plus the interval.
RecurrenceStep? advanceRecurrence({
  required RecurrenceRule rule,
  required CalendarKind calendar,
  required bool fromCompletion,
  required Day anchor,
  required Day currentDue,
  required Day today,
}) {
  final engine = RecurrenceEngine.of(calendar);
  final remaining = rule.count == null ? null : rule.count! - 1;
  if (remaining != null && remaining <= 0) return null;

  final Day? next;
  if (fromCompletion) {
    next = engine.addInterval(rule, today);
  } else {
    final after = currentDue > today ? currentDue : today;
    // The count limits how many times the task is still to be done, not how
    // far the pattern reaches from its anchor.
    next = engine.next(rule.copyWith(clearCount: true), anchor, after: after);
  }
  if (next == null) return null;
  if (rule.until != null && next > rule.until!) return null;
  return RecurrenceStep(
    nextDue: next,
    rule: remaining == null ? rule : rule.copyWith(count: remaining),
  );
}
