import 'package:shamsi_date/shamsi_date.dart' as shamsi;

import '../../time/day.dart';

enum CalendarKind {
  gregorian,
  jalali;

  CalendarKind get other => this == gregorian ? jalali : gregorian;

  static CalendarKind parse(String? name, {CalendarKind orElse = gregorian}) {
    for (final kind in values) {
      if (kind.name == name) return kind;
    }
    return orElse;
  }
}

/// A year, month and day in some [CalendarSystem]. A [Day] is always
/// Gregorian; a [CalDate] says nothing about its calendar on its own.
class CalDate {
  const CalDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  @override
  bool operator ==(Object other) =>
      other is CalDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => '$year/$month/$day';
}

/// Calendar maths behind the date picker, the month grid, recurrence and
/// formatting. Storage is always Gregorian ([Day]); this converts at the edges.
abstract class CalendarSystem {
  const CalendarSystem();

  static const CalendarSystem gregorian = GregorianCalendar();
  static const CalendarSystem jalali = JalaliCalendar();

  static CalendarSystem of(CalendarKind kind) =>
      kind == CalendarKind.jalali ? jalali : gregorian;

  CalendarKind get kind;

  CalDate fromDay(Day day);

  /// The [Day] for a date in this calendar. The date must exist.
  Day toDay(int year, int month, int day);

  int daysInMonth(int year, int month);

  bool isLeapYear(int year);

  bool isValid(int year, int month, int day) =>
      month >= 1 && month <= 12 && day >= 1 && day <= daysInMonth(year, month);

  /// [toDay] with the day of month clamped to the month's length, so the 31st
  /// of a 30-day month is the 30th and 30 Esfand outside a leap year is 29.
  Day toDayClamped(int year, int month, int day) {
    final length = daysInMonth(year, month);
    return toDay(year, month, day > length ? length : (day < 1 ? 1 : day));
  }

  /// Moves [months] months from ([year], [month]), which may be negative.
  ({int year, int month}) addMonths(int year, int month, int months) {
    final index = year * 12 + (month - 1) + months;
    final y = (index / 12).floor();
    return (year: y, month: index - y * 12 + 1);
  }

  Day firstDayOfMonth(int year, int month) => toDay(year, month, 1);

  Day lastDayOfMonth(int year, int month) =>
      toDay(year, month, daysInMonth(year, month));

  /// The date of the [nth] occurrence (1-based) of [isoWeekday] in a month,
  /// or the last one when [nth] is -1. Null when the month has no such day.
  Day? nthWeekdayOfMonth(int year, int month, int isoWeekday, int nth) {
    if (nth == -1) {
      return lastDayOfMonth(year, month).previousOrSame(isoWeekday);
    }
    final first = firstDayOfMonth(year, month).nextOrSame(isoWeekday);
    final candidate = first.addDays((nth - 1) * 7);
    final cal = fromDay(candidate);
    return cal.month == month && cal.year == year ? candidate : null;
  }
}

class GregorianCalendar extends CalendarSystem {
  const GregorianCalendar();

  @override
  CalendarKind get kind => CalendarKind.gregorian;

  @override
  CalDate fromDay(Day day) => CalDate(day.year, day.month, day.day);

  @override
  Day toDay(int year, int month, int day) => Day(year, month, day);

  @override
  int daysInMonth(int year, int month) => Day.daysInGregorianMonth(year, month);

  @override
  bool isLeapYear(int year) => Day.isGregorianLeapYear(year);
}

class JalaliCalendar extends CalendarSystem {
  const JalaliCalendar();

  /// Julian day number of 1970-01-01.
  static const _epochJdn = 2440588;

  @override
  CalendarKind get kind => CalendarKind.jalali;

  @override
  CalDate fromDay(Day day) {
    final j = shamsi.Jalali.fromJulianDayNumber(day.epochDay + _epochJdn);
    return CalDate(j.year, j.month, j.day);
  }

  @override
  Day toDay(int year, int month, int day) => Day.fromEpochDay(
      shamsi.Jalali(year, month, day).julianDayNumber - _epochJdn);

  @override
  int daysInMonth(int year, int month) {
    if (month <= 6) return 31;
    if (month <= 11) return 30;
    return isLeapYear(year) ? 30 : 29;
  }

  @override
  bool isLeapYear(int year) => shamsi.Jalali(year).isLeapYear();
}
