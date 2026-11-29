import '../../../core/l10n/calendar/calendar_system.dart';
import '../../tasks/domain/recurrence.dart';
import 'parsed_task.dart';

// -------------------------------------------------------------------- facts
// What a grammar rule recognises, before it is resolved against the clock.

sealed class Fact {
  const Fact();
}

enum OffsetUnit { minutes, hours, days, weeks, months, years }

/// A date as written, not yet a calendar day.
sealed class DateFact extends Fact {
  const DateFact();
}

/// Today plus [offset] days. [evening] is set by "tonight".
class RelativeDayFact extends DateFact {
  const RelativeDayFact(this.offset, {this.evening = false});

  final int offset;
  final bool evening;
}

/// A weekday name: its next occurrence, never today. With [next], the one
/// in the week after this one.
class WeekdayFact extends DateFact {
  const WeekdayFact(this.weekday, {this.next = false});

  final int weekday;
  final bool next;
}

/// "in 3 days", "in 1 hour".
class OffsetFact extends DateFact {
  const OffsetFact(this.amount, this.unit);

  final int amount;
  final OffsetUnit unit;
}

class NextWeekFact extends DateFact {
  const NextWeekFact();
}

class NextMonthFact extends DateFact {
  const NextMonthFact();
}

class WeekendFact extends DateFact {
  const WeekendFact();
}

/// "week 50": the Monday of that ISO week.
class IsoWeekFact extends DateFact {
  const IsoWeekFact(this.week);

  final int week;
}

/// A day and month by name, in the calendar the month name belongs to.
class DayMonthFact extends DateFact {
  const DayMonthFact(this.day, this.month, this.calendar, {this.year});

  final int day;
  final int month;
  final CalendarKind calendar;
  final int? year;
}

/// A date in digits. Two parts are read in the user's calendar and order;
/// three parts with a four-digit year lead with the year.
class NumericDateFact extends DateFact {
  const NumericDateFact(this.first, this.second, {this.year, this.dayFirst});

  final int first;
  final int second;
  final int? year;

  /// Forces day/month order (Danish `d. 5/1`); null uses the context.
  final bool? dayFirst;
}

/// `2026-12-05`: always Gregorian.
class IsoDateFact extends DateFact {
  const IsoDateFact(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;
}

enum Meridiem { am, pm }

/// A time of day as written.
class TimeFact extends Fact {
  const TimeFact(this.hour, this.minute,
      {this.meridiem, this.twentyFour = false});

  final int hour;
  final int minute;
  final Meridiem? meridiem;

  /// Read on the 24-hour clock as it stands (Danish `kl.`).
  final bool twentyFour;
}

/// Parts of the day map to 09:00, 12:00, 15:00, 19:00 and 21:00.
enum PartOfDay {
  morning(9 * 60),
  noon(12 * 60),
  afternoon(15 * 60),
  evening(19 * 60),
  night(21 * 60);

  const PartOfDay(this.minutes);

  final int minutes;
}

class PartOfDayFact extends Fact {
  const PartOfDayFact(this.part);

  final PartOfDay part;
}

/// A time given together with its part of day: "8 in the morning", «۵ عصر».
class TimeWithPartFact extends Fact {
  const TimeWithPartFact(this.hour, this.minute, this.part);

  final int hour;
  final int minute;
  final PartOfDay part;
}

class MidnightFact extends Fact {
  const MidnightFact();
}

class RecurrenceFact extends Fact {
  const RecurrenceFact({
    required this.frequency,
    this.interval = 1,
    this.weekdays = const {},
    this.workdays = false,
    this.monthDay,
    this.nth,
    this.nthWeekday,
    this.month,
    this.monthCalendar,
    this.fromCompletion = false,
  });

  final Frequency frequency;
  final int interval;
  final Set<int> weekdays;

  /// "every weekday": the user's working days.
  final bool workdays;
  final int? monthDay;
  final int? nth;
  final int? nthWeekday;

  /// Yearly on a named month: the month and the calendar its name is in.
  final int? month;
  final CalendarKind? monthCalendar;
  final bool fromCompletion;
}

class DurationFact extends Fact {
  const DurationFact(this.minutes);

  final int minutes;
}

// -------------------------------------------------------------------- rules

/// One line of a grammar table: a pattern and what a match of it means.
class GrammarRule {
  GrammarRule(this.kind, String pattern, this.build)
      : pattern = RegExp(_bounded(pattern), unicode: true);

  final SpanKind kind;
  final RegExp pattern;

  /// Returns the fact for a match, or null to reject it (a day that does
  /// not exist, an hour above 23).
  final Fact? Function(RegExpMatch match) build;

  /// Wraps a pattern so it only matches whole words in any script.
  static String _bounded(String body) =>
      '(?<![\\p{L}\\p{N}_])(?:$body)(?![\\p{L}\\p{N}_])';
}

/// The recognition rules of one language, in priority order: a rule earlier
/// in the list claims its text before later ones see it.
abstract class Grammar {
  const Grammar();

  String get code;

  List<GrammarRule> get rules;

  /// Whether a bare hour from 1 to 6 means the afternoon. True in English
  /// and Persian; Danish `kl.` is always the 24-hour clock.
  bool get bareHourIsAfternoon => true;
}

// ------------------------------------------------------------------ helpers

/// Folds one UTF-16 code unit for matching without changing the length of
/// the text: lower case, Latin digits, Persian forms of Arabic letters.
int foldUnit(int c) {
  if (c >= 0x41 && c <= 0x5A) return c + 0x20; // A-Z
  if (c >= 0x06F0 && c <= 0x06F9) return c - 0x06F0 + 0x30; // ۰-۹
  if (c >= 0x0660 && c <= 0x0669) return c - 0x0660 + 0x30; // ٠-٩
  switch (c) {
    case 0x064A: // ي
    case 0x0649: // ى
      return 0x06CC; // ی
    case 0x0643: // ك
      return 0x06A9; // ک
    case 0x0622: // آ
    case 0x0623: // أ
    case 0x0625: // إ
      return 0x0627; // ا
    case 0x0629: // ة
    case 0x06C0: // ۀ
      return 0x0647; // ه
    case 0x00C6: // Æ
      return 0x00E6;
    case 0x00D8: // Ø
      return 0x00F8;
    case 0x00C5: // Å
      return 0x00E5;
    case 0x200F: // right-to-left mark
    case 0x200E: // left-to-right mark
    case 0x00A0: // no-break space
      return 0x20;
  }
  return c;
}

/// Folds [text] unit by unit, so every index still points at the same
/// character of the original.
String foldText(String text) {
  final units = List<int>.generate(
      text.length, (i) => foldUnit(text.codeUnitAt(i)),
      growable: false);
  return String.fromCharCodes(units);
}

/// Folds the letters of a pattern the same way the text is folded, leaving
/// ASCII (and so every regular-expression operator) untouched.
String foldPattern(String pattern) {
  final units = List<int>.generate(pattern.length, (i) {
    final c = pattern.codeUnitAt(i);
    return c < 0x80 ? c : foldUnit(c);
  }, growable: false);
  return String.fromCharCodes(units);
}

/// An alternation of the keys of [words], longest first so that "tomorrow"
/// wins over "tom".
String alternation(Iterable<String> words) {
  final sorted = words.map(foldPattern).toSet().toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  return sorted.map(RegExp.escape).join('|');
}

/// Looks a matched word up in a table whose keys may be written with
/// capitals or Arabic letter forms.
T? lookup<T>(Map<String, T> table, String? word) {
  if (word == null) return null;
  final folded = foldText(word);
  for (final entry in table.entries) {
    if (foldText(entry.key) == folded) return entry.value;
  }
  return null;
}

/// Builds a table with folded keys once, for fast lookups.
Map<String, T> folded<T>(Map<String, T> table) =>
    {for (final entry in table.entries) foldText(entry.key): entry.value};
