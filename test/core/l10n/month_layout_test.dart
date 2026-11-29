import 'package:everyday_todo/core/l10n/calendar/calendar_system.dart';
import 'package:everyday_todo/core/l10n/calendar/month_layout.dart';
import 'package:everyday_todo/core/time/day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('November 2026, weeks from Monday', () {
    final layout = MonthLayout(
      calendar: CalendarSystem.gregorian,
      year: 2026,
      month: 11,
      firstDayOfWeek: DateTime.monday,
    );
    expect(layout.first, const Day(2026, 11, 1));
    expect(layout.length, 30);
    expect(layout.last, const Day(2026, 11, 30));
    // 1 November is a Sunday, so the grid opens on Monday 26 October and
    // needs six rows to reach Monday 30 November.
    expect(layout.days.first, const Day(2026, 10, 26));
    expect(layout.weekCount, 6);
    expect(layout.days.last, const Day(2026, 12, 6));
    for (var week = 0; week < layout.weekCount; week++) {
      expect(layout.week(week).first.weekday, DateTime.monday);
    }
    expect(layout.contains(const Day(2026, 10, 31)), isFalse);
    expect(layout.contains(const Day(2026, 11, 28)), isTrue);
  });

  test('a month that fits four rows exactly', () {
    // February 2026 starts on a Sunday and has 28 days.
    final layout = MonthLayout(
      calendar: CalendarSystem.gregorian,
      year: 2026,
      month: 2,
      firstDayOfWeek: DateTime.sunday,
    );
    expect(layout.weekCount, 4);
    expect(layout.days.first, const Day(2026, 2, 1));
    expect(layout.days.last, const Day(2026, 2, 28));
  });

  test('Azar 1405, weeks from Saturday', () {
    final layout = MonthLayout(
      calendar: CalendarSystem.jalali,
      year: 1405,
      month: 9,
      firstDayOfWeek: DateTime.saturday,
    );
    // 1 Azar 1405 is Sunday 22 November 2026; 30 Azar is 21 December.
    expect(layout.first, const Day(2026, 11, 22));
    expect(layout.length, 30);
    expect(layout.last, const Day(2026, 12, 21));
    expect(layout.days.first, const Day(2026, 11, 21));
    expect(layout.days.first.weekday, DateTime.saturday);
    expect(layout.weekCount, 5);
  });

  test('Esfand has 30 days in a leap year and 29 otherwise', () {
    MonthLayout esfand(int year) => MonthLayout(
          calendar: CalendarSystem.jalali,
          year: year,
          month: 12,
          firstDayOfWeek: DateTime.saturday,
        );
    expect(esfand(1403).length, 30);
    expect(esfand(1404).length, 29);
  });

  test('shifting wraps the year in both calendars', () {
    final december = MonthLayout(
      calendar: CalendarSystem.gregorian,
      year: 2026,
      month: 12,
      firstDayOfWeek: DateTime.monday,
    );
    final january = december.shifted(1);
    expect((january.year, january.month), (2027, 1));
    expect(january.shifted(-1).first, december.first);

    final esfand = MonthLayout(
      calendar: CalendarSystem.jalali,
      year: 1405,
      month: 12,
      firstDayOfWeek: DateTime.saturday,
    );
    final farvardin = esfand.shifted(1);
    expect((farvardin.year, farvardin.month), (1406, 1));
    // Nowruz: 1 Farvardin 1406 is 21 March 2027.
    expect(farvardin.first, const Day(2027, 3, 21));
  });

  test('around a day finds its month', () {
    final layout = MonthLayout.around(
      const Day(2026, 11, 28),
      calendar: CalendarSystem.jalali,
      firstDayOfWeek: DateTime.saturday,
    );
    expect((layout.year, layout.month), (1405, 9));
  });
}
