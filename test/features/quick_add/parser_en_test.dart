import 'package:everyday_todo/core/l10n/calendar/calendar_system.dart';
import 'package:everyday_todo/features/quick_add/domain/nl_parser.dart';
import 'package:everyday_todo/features/quick_add/domain/parsed_task.dart';
import 'package:everyday_todo/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';

import 'parser_support.dart';

void main() {
  final context = ParseContext(
    now: parserNow,
    listNames: const ['Home', 'Work', 'Copenhagen trip'],
  );

  group('reference cases from the brief', () {
    runCases('en', context, const [
      Case('Buy milk tomorrow 5pm #home !1',
          title: 'Buy milk',
          date: '2026-11-29',
          time: '17:00',
          tags: ['home'],
          priority: Priority.high),
      Case('Call mom fri', title: 'Call mom', date: '2026-12-04', noTime: true),
      Case('Pay rent every month on the 1st',
          title: 'Pay rent',
          date: '2026-12-01',
          rrule: 'FREQ=MONTHLY;BYMONTHDAY=1',
          calendar: CalendarKind.gregorian),
    ]);
  });

  group('relative days and weekdays', () {
    runCases('en', context, const [
      Case('Dentist today', title: 'Dentist', date: '2026-11-28', noTime: true),
      Case('Dentist tod', title: 'Dentist', date: '2026-11-28'),
      Case('Gym tomorrow', title: 'Gym', date: '2026-11-29'),
      Case('Gym tmr', title: 'Gym', date: '2026-11-29'),
      Case('Movie tonight', title: 'Movie', date: '2026-11-28', time: '19:00'),
      Case('Pack the day after tomorrow', title: 'Pack', date: '2026-11-30'),
      Case('Standup monday', title: 'Standup', date: '2026-11-30'),
      Case('Standup mon 9am',
          title: 'Standup', date: '2026-11-30', time: '09:00'),
      // A weekday name means its next occurrence, never today.
      Case('Lunch saturday', title: 'Lunch', date: '2026-12-05'),
      Case('Lunch sat', title: 'Lunch', date: '2026-12-05'),
      Case('Review next monday', title: 'Review', date: '2026-11-30'),
      Case('Review next friday', title: 'Review', date: '2026-12-04'),
      Case('Call mom on friday at 5',
          title: 'Call mom', date: '2026-12-04', time: '17:00'),
      Case('Thursday demo thu', date: '2026-12-03'),
    ]);
  });

  group('offsets and week words', () {
    runCases('en', context, const [
      Case('Report in 3 days', title: 'Report', date: '2026-12-01'),
      Case('Trip in 2 weeks', title: 'Trip', date: '2026-12-12'),
      Case('Trip in a week', title: 'Trip', date: '2026-12-05'),
      Case('Check oven in 1 hour',
          title: 'Check oven', date: '2026-11-28', time: '11:00'),
      Case('Call back in 30 minutes',
          title: 'Call back', date: '2026-11-28', time: '10:30'),
      Case('Renew in 2 months', title: 'Renew', date: '2027-01-28'),
      Case('Plan next week', title: 'Plan', date: '2026-11-30'),
      Case('Bills next month', title: 'Bills', date: '2026-12-01'),
      // Today is Saturday, so this weekend has begun.
      Case('Hike this weekend', title: 'Hike', date: '2026-11-28'),
      Case('Sprint review week 50', title: 'Sprint review', date: '2026-12-07'),
      // Week 2 of this year is over: the one next year.
      Case('Kickoff week 2', title: 'Kickoff', date: '2027-01-11'),
    ]);
  });

  group('dates', () {
    runCases('en', context, const [
      // A day and month already past this year mean next year.
      Case('Renew passport 5 jan', title: 'Renew passport', date: '2027-01-05'),
      Case('Renew passport jan 5', title: 'Renew passport', date: '2027-01-05'),
      Case('Renew passport january 5th', date: '2027-01-05'),
      Case('Party 12 dec', title: 'Party', date: '2026-12-12'),
      Case('Party on the 12th of december', title: 'Party', date: '2026-12-12'),
      Case('Deadline 2026-12-05', title: 'Deadline', date: '2026-12-05'),
      Case('Meeting dec 5 2027', title: 'Meeting', date: '2027-12-05'),
      Case('Meeting 5 december, 2027', title: 'Meeting', date: '2027-12-05'),
      // Day first unless the region puts the month first.
      Case('Flight 5/12', title: 'Flight', date: '2026-12-05'),
      Case('Leap day 29 feb', title: 'Leap day', date: '2028-02-29'),
      // A date that does not exist is not a date.
      Case('Invalid 31 feb', title: 'Invalid 31 feb', noDate: true),
    ]);
  });

  group('month before day where the region writes it so', () {
    final us = ParseContext(now: parserNow, monthFirst: true);
    runCases('en', us, const [
      Case('Flight 5/12', title: 'Flight', date: '2027-05-12'),
      Case('Lunch 12/25/2026', title: 'Lunch', date: '2026-12-25'),
    ]);
  });

  group('times', () {
    runCases('en', context, const [
      Case('Lunch 17:00', title: 'Lunch', date: '2026-11-28', time: '17:00'),
      // A bare time already past today means tomorrow.
      Case('Wake up 7am', title: 'Wake up', date: '2026-11-29', time: '07:00'),
      // A bare hour from 1 to 6 means the afternoon.
      Case('Call at 5', title: 'Call', date: '2026-11-28', time: '17:00'),
      Case('Call at 9', title: 'Call', date: '2026-11-29', time: '09:00'),
      Case('Call at 13', title: 'Call', date: '2026-11-28', time: '13:00'),
      Case('Call 6pm tomorrow', title: 'Call', date: '2026-11-29', time: '18:00'),
      Case('Dinner tomorrow at 7:30pm',
          title: 'Dinner', date: '2026-11-29', time: '19:30'),
      Case('Brunch 11.30 am', title: 'Brunch', time: '11:30'),
      Case('Lunch noon', title: 'Lunch', date: '2026-11-28', time: '12:00'),
      Case('Fireworks midnight',
          title: 'Fireworks', date: '2026-11-29', time: '00:00'),
      Case('Tea 12am tomorrow', date: '2026-11-29', time: '00:00'),
      Case('Tea 12pm tomorrow', date: '2026-11-29', time: '12:00'),
      Case('Yoga tomorrow morning',
          title: 'Yoga', date: '2026-11-29', time: '09:00'),
      Case('Walk this evening', title: 'Walk', date: '2026-11-28', time: '19:00'),
      Case('Read afternoon', title: 'Read', date: '2026-11-28', time: '15:00'),
      Case('Standup 8 in the morning',
          title: 'Standup', date: '2026-11-29', time: '08:00'),
      Case('Dinner tomorrow evening at 8',
          title: 'Dinner', date: '2026-11-29', time: '20:00'),
    ]);
  });

  group('recurrence', () {
    runCases('en', context, const [
      Case('Water plants every day',
          title: 'Water plants', date: '2026-11-28', rrule: 'FREQ=DAILY'),
      Case('Vitamins daily',
          title: 'Vitamins', date: '2026-11-28', rrule: 'FREQ=DAILY'),
      Case('Standup every weekday',
          title: 'Standup',
          date: '2026-11-30',
          rrule: 'FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR'),
      Case('Gym every mon and wed',
          title: 'Gym', date: '2026-11-30', rrule: 'FREQ=WEEKLY;BYDAY=MO,WE'),
      Case('Gym every monday, friday',
          title: 'Gym', date: '2026-11-30', rrule: 'FREQ=WEEKLY;BYDAY=MO,FR'),
      Case('Bins every 2 weeks',
          title: 'Bins', date: '2026-11-28', rrule: 'FREQ=WEEKLY;INTERVAL=2'),
      Case('Bins every other tuesday',
          title: 'Bins',
          date: '2026-12-01',
          rrule: 'FREQ=WEEKLY;INTERVAL=2;BYDAY=TU'),
      Case('Budget monthly',
          title: 'Budget', date: '2026-11-28', rrule: 'FREQ=MONTHLY'),
      Case('Rent every 15th',
          title: 'Rent', date: '2026-12-15', rrule: 'FREQ=MONTHLY;BYMONTHDAY=15'),
      Case('Review every last friday',
          title: 'Review', date: '2026-12-25', rrule: 'FREQ=MONTHLY;BYDAY=-1FR'),
      Case('Taxes yearly',
          title: 'Taxes', date: '2026-11-28', rrule: 'FREQ=YEARLY'),
      Case('Birthday every jan 5',
          title: 'Birthday',
          date: '2027-01-05',
          rrule: 'FREQ=YEARLY;BYMONTH=1;BYMONTHDAY=5'),
      Case('Filter every! 3 days',
          title: 'Filter',
          date: '2026-11-28',
          rrule: 'FREQ=DAILY;INTERVAL=3',
          fromCompletion: true),
      Case('Standup every monday 9am',
          title: 'Standup',
          date: '2026-11-30',
          time: '09:00',
          rrule: 'FREQ=WEEKLY;BYDAY=MO',
          fromCompletion: false),
      // Today's 8 o'clock has passed: the first occurrence is tomorrow.
      Case('Meds every day at 8am',
          title: 'Meds', date: '2026-11-29', time: '08:00', rrule: 'FREQ=DAILY'),
      // An explicit date anchors the pattern.
      Case('Dentist every 6 months 5 jan',
          title: 'Dentist',
          date: '2027-01-05',
          rrule: 'FREQ=MONTHLY;INTERVAL=6'),
    ]);
  });

  group('duration, priority, tags and lists', () {
    runCases('en', context, const [
      Case('Focus for 45m', title: 'Focus', duration: 45, noDate: true),
      Case('Workshop tomorrow for 2h',
          title: 'Workshop', date: '2026-11-29', duration: 120),
      Case('Deep work for 1h30m', title: 'Deep work', duration: 90),
      Case('Nap for half an hour', title: 'Nap', duration: 30),
      Case('Meeting tomorrow 14:30 for 45 minutes',
          title: 'Meeting', date: '2026-11-29', time: '14:30', duration: 45),
      Case('Email Sam p2', title: 'Email Sam', priority: Priority.medium),
      Case('Fix bug !3', title: 'Fix bug', priority: Priority.low),
      Case('Read book #reading #evening',
          title: 'Read book', tags: ['reading', 'evening'], noDate: true),
      Case('Buy gift @Home', title: 'Buy gift', list: 'Home'),
      Case('Plan route @Copenhagen trip tomorrow',
          title: 'Plan route', list: 'Copenhagen trip', date: '2026-11-29'),
      Case('Buy gift @home', title: 'Buy gift', list: 'Home'),
    ]);
  });

  group('what must not be recognised', () {
    runCases('en', context, const [
      Case('Email @someone', title: 'Email @someone', noDate: true),
      Case('Buy 2.50 stamps', title: 'Buy 2.50 stamps', noDate: true, noTime: true),
      Case('Watch the sunrise', title: 'Watch the sunrise', noDate: true),
      Case('Sell the monitor', title: 'Sell the monitor', noDate: true),
      Case('Review p10 slides', title: 'Review p10 slides'),
      Case('Tomorrowland tickets', title: 'Tomorrowland tickets', noDate: true),
      Case('Issue #42', title: 'Issue', tags: ['42']),
    ]);
  });

  test('a second date stays in the title', () {
    final parsed =
        NlParser.forLanguage('en').parse('Offsite fri or mon', context);
    expect(parsed.date!.toIso(), '2026-12-04');
    expect(parsed.title, 'Offsite or mon');
  });

  test('a cancelled recognition stays in the title', () {
    final ignoring = ParseContext(now: parserNow, ignored: const {'tomorrow'});
    final parsed = NlParser.forLanguage('en')
        .parse('Watch Tomorrow Never Dies', ignoring);
    expect(parsed.date, isNull);
    expect(parsed.title, 'Watch Tomorrow Never Dies');
  });

  test('spans point at the recognised text', () {
    const text = 'Buy milk tomorrow 5pm #home !1';
    final parsed = NlParser.forLanguage('en').parse(text, context);
    expect(parsed.spans.map((s) => s.text),
        ['tomorrow', '5pm', '#home', '!1']);
    expect(parsed.spans.map((s) => s.kind), [
      SpanKind.date,
      SpanKind.time,
      SpanKind.tag,
      SpanKind.priority,
    ]);
    for (final span in parsed.spans) {
      expect(text.substring(span.start, span.end), span.text);
    }
  });

  test('a sentence that is only a date has an empty title', () {
    final parsed = NlParser.forLanguage('en').parse('tomorrow', context);
    expect(parsed.title, '');
    expect(parsed.date!.toIso(), '2026-11-29');
  });
}
