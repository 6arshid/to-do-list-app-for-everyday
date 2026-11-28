import 'package:everyday_todo/core/time/day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('epoch day round trips across four centuries', () {
    final start = const Day(1900, 1, 1).epochDay;
    final end = const Day(2300, 12, 31).epochDay;
    var expected = const Day(1900, 1, 1);
    for (var e = start; e <= end; e++) {
      final day = Day.fromEpochDay(e);
      expect(day, expected);
      expect(day.epochDay, e);
      final length = Day.daysInGregorianMonth(expected.year, expected.month);
      expected = expected.day < length
          ? Day(expected.year, expected.month, expected.day + 1)
          : expected.month < 12
              ? Day(expected.year, expected.month + 1, 1)
              : Day(expected.year + 1, 1, 1);
    }
  });

  test('known anchors', () {
    expect(const Day(1970, 1, 1).epochDay, 0);
    expect(const Day(1970, 1, 1).weekday, DateTime.thursday);
    expect(const Day(2026, 11, 28).weekday, DateTime.saturday);
    expect(const Day(2024, 2, 29).addDays(1), const Day(2024, 3, 1));
    expect(const Day(2026, 12, 31).addDays(1), const Day(2027, 1, 1));
    expect(const Day(2026, 3, 1).addDays(-1), const Day(2026, 2, 28));
  });

  test('weekday matches DateTime for every day of 2024 to 2028', () {
    var day = const Day(2024, 1, 1);
    while (day.year < 2029) {
      expect(day.weekday, DateTime.utc(day.year, day.month, day.day).weekday);
      day = day.addDays(1);
    }
  });

  test('ISO text', () {
    expect(const Day(2026, 1, 5).toIso(), '2026-01-05');
    expect(Day.parse('2026-12-05'), const Day(2026, 12, 5));
    expect(Day.tryParse('2026-02-30'), isNull);
    expect(Day.tryParse('2026-13-01'), isNull);
    expect(Day.tryParse('nonsense'), isNull);
    expect(Day.tryParse(null), isNull);
  });

  test('ordering', () {
    expect(const Day(2026, 11, 28) < const Day(2026, 11, 29), isTrue);
    expect(const Day(2026, 11, 28) >= const Day(2026, 11, 28), isTrue);
    expect(const Day(2027, 1, 1).differenceInDays(const Day(2026, 12, 31)), 1);
  });

  test('next and previous weekday', () {
    const sat = Day(2026, 11, 28);
    expect(sat.nextOrSame(DateTime.saturday), sat);
    expect(sat.nextOrSame(DateTime.monday), const Day(2026, 11, 30));
    expect(sat.previousOrSame(DateTime.monday), const Day(2026, 11, 23));
  });

  test('ISO weeks', () {
    expect(isoWeekOf(const Day(2026, 11, 28)), (year: 2026, week: 48));
    expect(isoWeekOf(const Day(2026, 12, 7)), (year: 2026, week: 50));
    // 2026 has 53 ISO weeks; 1 January 2027 is still in week 53 of 2026.
    expect(isoWeekOf(const Day(2027, 1, 1)), (year: 2026, week: 53));
    expect(isoWeekOf(const Day(2024, 12, 30)), (year: 2025, week: 1));
    expect(isoWeeksInYear(2026), 53);
    expect(isoWeeksInYear(2025), 52);
    expect(mondayOfIsoWeek(2026, 50), const Day(2026, 12, 7));
    expect(mondayOfIsoWeek(2027, 1), const Day(2027, 1, 4));
  });
}
