import 'package:everyday_todo/core/l10n/calendar/calendar_system.dart';
import 'package:everyday_todo/core/time/day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const jalali = CalendarSystem.jalali;
  const gregorian = CalendarSystem.gregorian;

  test('Jalali round trips for every day from 1390 to 1420', () {
    var count = 0;
    var previous = jalali.toDay(1390, 1, 1).addDays(-1);
    for (var year = 1390; year <= 1420; year++) {
      for (var month = 1; month <= 12; month++) {
        final length = jalali.daysInMonth(year, month);
        for (var day = 1; day <= length; day++) {
          final gregorianDay = jalali.toDay(year, month, day);
          // Consecutive Jalali dates are consecutive days: no gaps, no repeats.
          expect(gregorianDay, previous.addDays(1),
              reason: '$year/$month/$day');
          expect(jalali.fromDay(gregorianDay), CalDate(year, month, day));
          previous = gregorianDay;
          count++;
        }
      }
    }
    expect(count, greaterThan(31 * 365));
  });

  test('known Jalali anchors', () {
    expect(jalali.fromDay(const Day(2026, 11, 28)), const CalDate(1405, 9, 7));
    expect(jalali.toDay(1405, 10, 1), const Day(2026, 12, 22));
    expect(jalali.toDay(1405, 1, 1), const Day(2026, 3, 21));
    expect(jalali.toDay(1403, 12, 30), const Day(2025, 3, 20));
    expect(jalali.fromDay(const Day(2025, 3, 21)), const CalDate(1404, 1, 1));
  });

  test('Jalali leap years and month lengths', () {
    expect(jalali.isLeapYear(1403), isTrue);
    expect(jalali.isLeapYear(1404), isFalse);
    expect(jalali.isLeapYear(1408), isTrue);
    expect(jalali.daysInMonth(1403, 12), 30);
    expect(jalali.daysInMonth(1404, 12), 29);
    expect(jalali.daysInMonth(1405, 6), 31);
    expect(jalali.daysInMonth(1405, 7), 30);
  });

  test('clamping to the end of the month', () {
    expect(gregorian.toDayClamped(2026, 2, 31), const Day(2026, 2, 28));
    expect(gregorian.toDayClamped(2024, 2, 31), const Day(2024, 2, 29));
    expect(gregorian.toDayClamped(2026, 4, 31), const Day(2026, 4, 30));
    // 30 Esfand only exists in leap years.
    expect(jalali.fromDay(jalali.toDayClamped(1404, 12, 30)),
        const CalDate(1404, 12, 29));
    expect(jalali.fromDay(jalali.toDayClamped(1403, 12, 30)),
        const CalDate(1403, 12, 30));
    expect(jalali.fromDay(jalali.toDayClamped(1405, 7, 31)),
        const CalDate(1405, 7, 30));
  });

  test('month arithmetic wraps years in both directions', () {
    expect(gregorian.addMonths(2026, 11, 2), (year: 2027, month: 1));
    expect(gregorian.addMonths(2026, 1, -1), (year: 2025, month: 12));
    expect(gregorian.addMonths(2026, 6, 24), (year: 2028, month: 6));
    expect(jalali.addMonths(1405, 12, 1), (year: 1406, month: 1));
    expect(jalali.addMonths(1405, 1, -13), (year: 1403, month: 12));
  });

  test('nth weekday of a month', () {
    // First Monday of December 2026 is the 7th; last Friday is the 25th.
    expect(gregorian.nthWeekdayOfMonth(2026, 12, DateTime.monday, 1),
        const Day(2026, 12, 7));
    expect(gregorian.nthWeekdayOfMonth(2026, 12, DateTime.friday, -1),
        const Day(2026, 12, 25));
    expect(gregorian.nthWeekdayOfMonth(2026, 2, DateTime.sunday, 5), isNull);
    // First Saturday of Dey 1405 is 5 Dey (26 December 2026).
    expect(jalali.nthWeekdayOfMonth(1405, 10, DateTime.saturday, 1),
        const Day(2026, 12, 26));
  });
}
