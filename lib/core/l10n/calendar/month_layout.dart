import '../../time/day.dart';
import 'calendar_system.dart';

/// The days a month grid shows: whole weeks from the week that holds the
/// first of the month to the week that holds its last day, in either
/// calendar and with any first day of the week.
class MonthLayout {
  MonthLayout({
    required this.calendar,
    required this.year,
    required this.month,
    required this.firstDayOfWeek,
  })  : first = calendar.firstDayOfMonth(year, month),
        length = calendar.daysInMonth(year, month) {
    final start = first.previousOrSame(firstDayOfWeek);
    final lead = first.differenceInDays(start);
    final weekCount = ((lead + length) / 7).ceil();
    days = [for (var i = 0; i < weekCount * 7; i++) start.addDays(i)];
  }

  final CalendarSystem calendar;
  final int year;
  final int month;

  /// ISO weekday the grid's first column shows.
  final int firstDayOfWeek;

  /// The first day of the month.
  final Day first;

  /// How many days the month has.
  final int length;

  /// Every day in the grid, row by row.
  late final List<Day> days;

  Day get last => first.addDays(length - 1);

  int get weekCount => days.length ~/ 7;

  /// The seven days of row [week].
  List<Day> week(int week) => days.sublist(week * 7, week * 7 + 7);

  bool contains(Day day) => day >= first && day <= last;

  /// The month before or after, wrapping the year.
  MonthLayout shifted(int months) {
    final target = calendar.addMonths(year, month, months);
    return MonthLayout(
      calendar: calendar,
      year: target.year,
      month: target.month,
      firstDayOfWeek: firstDayOfWeek,
    );
  }

  /// The layout of the month [day] falls in.
  static MonthLayout around(
    Day day, {
    required CalendarSystem calendar,
    required int firstDayOfWeek,
  }) {
    final c = calendar.fromDay(day);
    return MonthLayout(
      calendar: calendar,
      year: c.year,
      month: c.month,
      firstDayOfWeek: firstDayOfWeek,
    );
  }
}
