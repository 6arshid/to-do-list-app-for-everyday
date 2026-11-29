import 'package:everyday_todo/core/l10n/calendar/calendar_system.dart';
import 'package:everyday_todo/core/time/day.dart';
import 'package:everyday_todo/features/tasks/domain/recurrence.dart';
import 'package:flutter_test/flutter_test.dart';

const _gregorian = RecurrenceEngine(CalendarSystem.gregorian);
const _jalali = RecurrenceEngine(CalendarSystem.jalali);

List<String> _take(RecurrenceEngine engine, RecurrenceRule rule, Day anchor,
        [int count = 4]) =>
    engine.occurrences(rule, anchor).take(count).map((d) => d.toIso()).toList();

/// Occurrences as Jalali year/month/day, to assert in the calendar the rule
/// runs in.
List<String> _takeJalali(RecurrenceRule rule, Day anchor, [int count = 4]) =>
    _jalali.occurrences(rule, anchor).take(count).map((d) {
      final j = CalendarSystem.jalali.fromDay(d);
      return '${j.year}/${j.month}/${j.day}';
    }).toList();

void main() {
  const saturday = Day(2026, 11, 28); // 7 Azar 1405

  group('daily', () {
    test('every day', () {
      expect(
          _take(_gregorian,
              const RecurrenceRule(frequency: Frequency.daily), saturday, 3),
          ['2026-11-28', '2026-11-29', '2026-11-30']);
    });

    test('every third day', () {
      expect(
          _take(
              _gregorian,
              const RecurrenceRule(frequency: Frequency.daily, interval: 3),
              saturday),
          ['2026-11-28', '2026-12-01', '2026-12-04', '2026-12-07']);
    });
  });

  group('weekly', () {
    test('without weekdays keeps the anchor weekday', () {
      expect(
          _take(_gregorian,
              const RecurrenceRule(frequency: Frequency.weekly), saturday, 3),
          ['2026-11-28', '2026-12-05', '2026-12-12']);
    });

    test('on several weekdays', () {
      expect(
          _take(
              _gregorian,
              const RecurrenceRule(
                  frequency: Frequency.weekly,
                  weekdays: {DateTime.monday, DateTime.wednesday}),
              saturday),
          ['2026-11-30', '2026-12-02', '2026-12-07', '2026-12-09']);
    });

    test('every two weeks counts weeks from the week start', () {
      const days = {DateTime.saturday, DateTime.monday};
      // A week starting on Saturday holds Saturday and the Monday after it.
      expect(
          _take(
              _gregorian,
              const RecurrenceRule(
                  frequency: Frequency.weekly,
                  interval: 2,
                  weekdays: days,
                  weekStart: DateTime.saturday),
              saturday),
          ['2026-11-28', '2026-11-30', '2026-12-12', '2026-12-14']);
      // A week starting on Monday holds Monday and the Saturday after it;
      // this week's Monday is before the anchor.
      expect(
          _take(
              _gregorian,
              const RecurrenceRule(
                  frequency: Frequency.weekly, interval: 2, weekdays: days),
              saturday),
          ['2026-11-28', '2026-12-07', '2026-12-12', '2026-12-21']);
    });
  });

  group('monthly', () {
    test('a day the month does not have clamps to its last day', () {
      expect(
          _take(
              _gregorian,
              const RecurrenceRule(frequency: Frequency.monthly, monthDay: 31),
              const Day(2026, 1, 31),
              5),
          ['2026-01-31', '2026-02-28', '2026-03-31', '2026-04-30', '2026-05-31']);
    });

    test('keeps the anchor day when none is named', () {
      expect(
          _take(_gregorian, const RecurrenceRule(frequency: Frequency.monthly),
              const Day(2026, 11, 28), 3),
          ['2026-11-28', '2026-12-28', '2027-01-28']);
    });

    test('by nth weekday', () {
      const secondTuesday = RecurrenceRule(
          frequency: Frequency.monthly, nth: 2, nthWeekday: DateTime.tuesday);
      expect(_take(_gregorian, secondTuesday, const Day(2026, 12, 1), 3),
          ['2026-12-08', '2027-01-12', '2027-02-09']);
    });

    test('last weekday and last day', () {
      const lastFriday = RecurrenceRule(
          frequency: Frequency.monthly, nth: -1, nthWeekday: DateTime.friday);
      expect(_take(_gregorian, lastFriday, saturday, 3),
          ['2026-12-25', '2027-01-29', '2027-02-26']);
      const lastDay = RecurrenceRule(frequency: Frequency.monthly, monthDay: -1);
      expect(_take(_gregorian, lastDay, const Day(2027, 1, 15), 3),
          ['2027-01-31', '2027-02-28', '2027-03-31']);
    });

    test('every other month', () {
      expect(
          _take(
              _gregorian,
              const RecurrenceRule(
                  frequency: Frequency.monthly, interval: 2, monthDay: 15),
              saturday,
              3),
          ['2027-01-15', '2027-03-15', '2027-05-15']);
    });
  });

  group('yearly', () {
    test('29 February falls on the 28th outside leap years', () {
      expect(
          _take(_gregorian, const RecurrenceRule(frequency: Frequency.yearly),
              const Day(2024, 2, 29), 5),
          ['2024-02-29', '2025-02-28', '2026-02-28', '2027-02-28', '2028-02-29']);
    });

    test('on a named month and day', () {
      const rule =
          RecurrenceRule(frequency: Frequency.yearly, month: 1, monthDay: 5);
      expect(_take(_gregorian, rule, saturday, 2), ['2027-01-05', '2028-01-05']);
    });
  });

  group('ends', () {
    test('after a number of occurrences', () {
      const rule = RecurrenceRule(frequency: Frequency.daily, count: 3);
      expect(_gregorian.occurrences(rule, saturday).length, 3);
      expect(_gregorian.next(rule, saturday, after: const Day(2026, 11, 30)),
          isNull);
    });

    test('on a date, inclusive', () {
      const rule = RecurrenceRule(
          frequency: Frequency.daily, until: Day(2026, 11, 30));
      expect(_take(_gregorian, rule, saturday, 10),
          ['2026-11-28', '2026-11-29', '2026-11-30']);
    });
  });

  group('Jalali rules are real, not converted', () {
    test('monthly on day 1 lands on the first of every Jalali month', () {
      const rule = RecurrenceRule(frequency: Frequency.monthly, monthDay: 1);
      expect(_take(_jalali, rule, saturday),
          ['2026-12-22', '2027-01-21', '2027-02-20', '2027-03-21']);
      expect(_takeJalali(rule, saturday),
          ['1405/10/1', '1405/11/1', '1405/12/1', '1406/1/1']);
    });

    test('day 31 clamps through the 30-day months and Esfand', () {
      const rule = RecurrenceRule(frequency: Frequency.monthly, monthDay: 31);
      final from = CalendarSystem.jalali.toDay(1405, 6, 31);
      expect(_takeJalali(rule, from, 8), [
        '1405/6/31',
        '1405/7/30',
        '1405/8/30',
        '1405/9/30',
        '1405/10/30',
        '1405/11/30',
        '1405/12/29', // 1405 is not a leap year
        '1406/1/31',
      ]);
    });

    test('a yearly rule keeps its Jalali date', () {
      const rule =
          RecurrenceRule(frequency: Frequency.yearly, month: 10, monthDay: 15);
      expect(_takeJalali(rule, saturday, 3),
          ['1405/10/15', '1406/10/15', '1407/10/15']);
      // The Gregorian dates drift, which is the point.
      expect(_take(_jalali, rule, saturday, 3),
          ['2027-01-05', '2028-01-05', '2029-01-04']);
    });

    test('30 Esfand exists only in leap years', () {
      final from = CalendarSystem.jalali.toDay(1403, 12, 30); // leap
      expect(
          _takeJalali(
              const RecurrenceRule(frequency: Frequency.yearly), from, 6),
          [
            '1403/12/30',
            '1404/12/29',
            '1405/12/29',
            '1406/12/29',
            '1407/12/29',
            '1408/12/30', // the next leap year
          ]);
    });
  });

  group('daylight-saving changes cannot shift a date', () {
    // Europe/Copenhagen changes on the last Sundays of March and October.
    test('daily across both changes', () {
      const daily = RecurrenceRule(frequency: Frequency.daily);
      expect(_take(_gregorian, daily, const Day(2027, 3, 27), 3),
          ['2027-03-27', '2027-03-28', '2027-03-29']);
      expect(_take(_gregorian, daily, const Day(2027, 10, 30), 3),
          ['2027-10-30', '2027-10-31', '2027-11-01']);
    });

    test('weekly on Sunday lands on the change days themselves', () {
      const sundays = RecurrenceRule(
          frequency: Frequency.weekly, weekdays: {DateTime.sunday});
      expect(
          _gregorian
              .between(sundays, const Day(2027, 3, 1), const Day(2027, 3, 21),
                  const Day(2027, 4, 4))
              .map((d) => d.toIso()),
          ['2027-03-21', '2027-03-28', '2027-04-04']);
      expect(
          _gregorian
              .between(sundays, const Day(2027, 3, 1), const Day(2027, 10, 24),
                  const Day(2027, 11, 7))
              .map((d) => d.toIso()),
          ['2027-10-24', '2027-10-31', '2027-11-07']);
    });
  });

  group('completing an occurrence', () {
    const mondays = RecurrenceRule(
        frequency: Frequency.weekly, weekdays: {DateTime.monday});

    RecurrenceStep? step(
      RecurrenceRule rule, {
      required Day due,
      Day today = saturday,
      Day? anchor,
      bool fromCompletion = false,
      CalendarKind calendar = CalendarKind.gregorian,
    }) =>
        advanceRecurrence(
          rule: rule,
          calendar: calendar,
          fromCompletion: fromCompletion,
          anchor: anchor ?? due,
          currentDue: due,
          today: today,
        );

    test('overdue: missed occurrences do not pile up', () {
      // Due two Mondays ago, completed today: the coming Monday, not the
      // one already missed.
      final next = step(mondays, due: const Day(2026, 11, 16));
      expect(next!.nextDue, const Day(2026, 11, 30));
    });

    test('on time and early', () {
      expect(step(mondays, due: const Day(2026, 11, 30),
              today: const Day(2026, 11, 30))!
          .nextDue, const Day(2026, 12, 7));
      // Done ahead of its day: the occurrence after the scheduled one.
      expect(step(mondays, due: const Day(2026, 12, 7))!.nextDue,
          const Day(2026, 12, 14));
    });

    test('a postponed occurrence does not move the pattern', () {
      // Pattern: Mondays. This occurrence was postponed to Wednesday.
      final next = step(mondays,
          anchor: const Day(2026, 11, 23),
          due: const Day(2026, 11, 25),
          today: const Day(2026, 11, 25));
      expect(next!.nextDue, const Day(2026, 11, 30));
    });

    test('counting from completion adds the interval to today', () {
      const everyThree =
          RecurrenceRule(frequency: Frequency.daily, interval: 3);
      expect(
          step(everyThree, due: const Day(2026, 11, 20), fromCompletion: true)!
              .nextDue,
          const Day(2026, 12, 1));
      const monthly = RecurrenceRule(frequency: Frequency.monthly);
      expect(
          step(monthly,
                  due: const Day(2026, 1, 10),
                  today: const Day(2026, 1, 31),
                  fromCompletion: true)!
              .nextDue,
          const Day(2026, 2, 28));
    });

    test('a count runs down and then the series ends', () {
      const thrice = RecurrenceRule(frequency: Frequency.daily, count: 3);
      final first = step(thrice, due: saturday)!;
      expect(first.rule.count, 2);
      final second = step(first.rule, due: first.nextDue, anchor: saturday,
          today: first.nextDue)!;
      expect(second.rule.count, 1);
      expect(
          step(second.rule, due: second.nextDue, anchor: saturday,
              today: second.nextDue),
          isNull);
    });

    test('an end date ends the series', () {
      const rule = RecurrenceRule(
          frequency: Frequency.weekly, until: Day(2026, 12, 1));
      expect(step(rule, due: saturday), isNull);
    });

    test('Jalali monthly rent moves to the first of the next Jalali month', () {
      const rent = RecurrenceRule(frequency: Frequency.monthly, monthDay: 1);
      final next = step(rent,
          due: const Day(2026, 12, 22),
          today: const Day(2026, 12, 22),
          calendar: CalendarKind.jalali);
      expect(next!.nextDue, const Day(2027, 1, 21)); // 1 Bahman 1405
    });
  });

  group('RRULE text', () {
    test('round trips', () {
      const rules = [
        RecurrenceRule(frequency: Frequency.daily),
        RecurrenceRule(frequency: Frequency.daily, interval: 3, count: 5),
        RecurrenceRule(
            frequency: Frequency.weekly,
            interval: 2,
            weekdays: {1, 3, 6},
            weekStart: DateTime.saturday),
        RecurrenceRule(frequency: Frequency.monthly, monthDay: 15),
        RecurrenceRule(frequency: Frequency.monthly, monthDay: -1),
        RecurrenceRule(frequency: Frequency.monthly, nth: -1, nthWeekday: 5),
        RecurrenceRule(frequency: Frequency.yearly, month: 10, monthDay: 15),
        RecurrenceRule(frequency: Frequency.weekly, until: Day(2027, 3, 1)),
      ];
      for (final rule in rules) {
        expect(RecurrenceRule.parse(rule.toRRule()), rule, reason: '$rule');
      }
    });

    test('writes standard RRULE values', () {
      expect(
          const RecurrenceRule(
              frequency: Frequency.weekly,
              interval: 2,
              weekdays: {DateTime.monday, DateTime.wednesday}).toRRule(),
          'FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,WE');
      expect(
          const RecurrenceRule(
                  frequency: Frequency.monthly,
                  nth: 2,
                  nthWeekday: DateTime.tuesday,
                  until: Day(2027, 3, 1))
              .toRRule(),
          'FREQ=MONTHLY;BYDAY=2TU;UNTIL=20270301');
    });

    test('reads what other apps write and rejects what it cannot repeat', () {
      expect(RecurrenceRule.parse('RRULE:FREQ=WEEKLY;BYDAY=MO,FR;WKST=SU')!
          .weekdays, {1, 5});
      expect(RecurrenceRule.parse('FREQ=HOURLY;INTERVAL=2'), isNull);
      expect(RecurrenceRule.parse(''), isNull);
      expect(RecurrenceRule.parse(null), isNull);
    });
  });
}
