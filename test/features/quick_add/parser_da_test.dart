import 'package:everyday_todo/core/l10n/calendar/calendar_system.dart';
import 'package:everyday_todo/features/quick_add/domain/nl_parser.dart';
import 'package:everyday_todo/features/quick_add/domain/parsed_task.dart';
import 'package:everyday_todo/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';

import 'parser_support.dart';

void main() {
  final context = ParseContext(
    now: parserNow,
    listNames: const ['Hjem', 'Arbejde'],
  );

  group('reference cases from the brief', () {
    runCases('da', context, const [
      Case('Ring til tandlægen i morgen kl. 9',
          title: 'Ring til tandlægen', date: '2026-11-29', time: '09:00'),
      Case('Vask tøj hver søndag',
          title: 'Vask tøj', date: '2026-11-29', rrule: 'FREQ=WEEKLY;BYDAY=SU'),
      Case('Aflever rapport uge 50',
          title: 'Aflever rapport', date: '2026-12-07', noTime: true),
    ]);
  });

  group('relative days and weekdays', () {
    runCases('da', context, const [
      Case('Køb mælk i dag', title: 'Køb mælk', date: '2026-11-28'),
      Case('Køb mælk idag', title: 'Køb mælk', date: '2026-11-28'),
      Case('Møde i morgen', title: 'Møde', date: '2026-11-29', noTime: true),
      Case('Møde i overmorgen', title: 'Møde', date: '2026-11-30'),
      Case('Biograf i aften', title: 'Biograf', date: '2026-11-28', time: '19:00'),
      Case('Møde mandag', title: 'Møde', date: '2026-11-30'),
      Case('Møde man', title: 'Møde', date: '2026-11-30'),
      Case('Møde på mandag', title: 'Møde', date: '2026-11-30'),
      Case('Møde næste mandag', title: 'Møde', date: '2026-11-30'),
      Case('Møde næste fredag', title: 'Møde', date: '2026-12-04'),
      // Today is Saturday: the name means the next one.
      Case('Frokost lørdag', title: 'Frokost', date: '2026-12-05'),
      Case('Møde tors.', title: 'Møde', date: '2026-12-03'),
      Case('Møde tirsdag kl. 10', title: 'Møde', date: '2026-12-01', time: '10:00'),
    ]);
  });

  group('offsets and week words', () {
    runCases('da', context, const [
      Case('Rapport om 3 dage', title: 'Rapport', date: '2026-12-01'),
      Case('Rejse om 2 uger', title: 'Rejse', date: '2026-12-12'),
      Case('Møde om en uge', title: 'Møde', date: '2026-12-05'),
      Case('Tjek ovn om 1 time',
          title: 'Tjek ovn', date: '2026-11-28', time: '11:00'),
      Case('Ring om 30 minutter',
          title: 'Ring', date: '2026-11-28', time: '10:30'),
      Case('Planlæg næste uge', title: 'Planlæg', date: '2026-11-30'),
      Case('Betal regning næste måned', title: 'Betal regning', date: '2026-12-01'),
      Case('Vandretur i weekenden', title: 'Vandretur', date: '2026-11-28'),
      Case('Sprint uge 2', title: 'Sprint', date: '2027-01-11'),
      Case('Status i uge 53', title: 'Status', date: '2026-12-28'),
    ]);
  });

  group('dates', () {
    runCases('da', context, const [
      Case('Forny pas 5. jan', title: 'Forny pas', date: '2027-01-05'),
      Case('Forny pas 5. januar', title: 'Forny pas', date: '2027-01-05'),
      Case('Forny pas d. 5/1', title: 'Forny pas', date: '2027-01-05'),
      Case('Forny pas den 5. januar 2028', title: 'Forny pas', date: '2028-01-05'),
      Case('Fest den 12. december', title: 'Fest', date: '2026-12-12'),
      Case('Fest 12. dec.', title: 'Fest', date: '2026-12-12'),
      Case('Frist 2026-12-05', title: 'Frist', date: '2026-12-05'),
      // Always day before month.
      Case('Tandlæge 5/12', title: 'Tandlæge', date: '2026-12-05'),
      Case('Tandlæge 5/12-2027', title: 'Tandlæge', date: '2027-12-05'),
      Case('Tandlæge 05.12.2027', title: 'Tandlæge', date: '2027-12-05'),
      Case('Umulig 31. februar', title: 'Umulig 31. februar', noDate: true),
    ]);
  });

  group('times are on the 24-hour clock', () {
    runCases('da', context, const [
      Case('Frokost kl. 17', title: 'Frokost', date: '2026-11-28', time: '17:00'),
      Case('Frokost kl 17.30', title: 'Frokost', date: '2026-11-28', time: '17:30'),
      Case('Møde 17:30', title: 'Møde', date: '2026-11-28', time: '17:30'),
      Case('Møde klokken 14', title: 'Møde', date: '2026-11-28', time: '14:00'),
      // Already past today: tomorrow.
      Case('Stå op kl. 7', title: 'Stå op', date: '2026-11-29', time: '07:00'),
      // `kl. 5` is five in the morning, never the afternoon.
      Case('Ring kl. 5', title: 'Ring', date: '2026-11-29', time: '05:00'),
      Case('Frokost middag', title: 'Frokost', date: '2026-11-28', time: '12:00'),
      Case('Fyrværkeri midnat',
          title: 'Fyrværkeri', date: '2026-11-29', time: '00:00'),
      Case('Yoga i morgen formiddag',
          title: 'Yoga', date: '2026-11-29', time: '09:00'),
      Case('Gåtur eftermiddag', title: 'Gåtur', date: '2026-11-28', time: '15:00'),
      Case('Kaffe i eftermiddag', title: 'Kaffe', date: '2026-11-28', time: '15:00'),
      Case('Læs aften', title: 'Læs', date: '2026-11-28', time: '19:00'),
      Case('Løb om morgenen', title: 'Løb', date: '2026-11-29', time: '09:00'),
    ]);
  });

  group('recurrence', () {
    runCases('da', context, const [
      Case('Vand planter hver dag',
          title: 'Vand planter', date: '2026-11-28', rrule: 'FREQ=DAILY'),
      Case('Vitaminer dagligt',
          title: 'Vitaminer', date: '2026-11-28', rrule: 'FREQ=DAILY'),
      Case('Standup hverdage',
          title: 'Standup',
          date: '2026-11-30',
          rrule: 'FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR'),
      Case('Træning hver mandag og onsdag',
          title: 'Træning', date: '2026-11-30', rrule: 'FREQ=WEEKLY;BYDAY=MO,WE'),
      Case('Skrald hver anden uge',
          title: 'Skrald', date: '2026-11-28', rrule: 'FREQ=WEEKLY;INTERVAL=2'),
      Case('Skrald hver anden tirsdag',
          title: 'Skrald',
          date: '2026-12-01',
          rrule: 'FREQ=WEEKLY;INTERVAL=2;BYDAY=TU'),
      Case('Rengøring hver uge',
          title: 'Rengøring', date: '2026-11-28', rrule: 'FREQ=WEEKLY'),
      Case('Budget månedligt',
          title: 'Budget', date: '2026-11-28', rrule: 'FREQ=MONTHLY'),
      Case('Husleje den 15. hver måned',
          title: 'Husleje',
          date: '2026-12-15',
          rrule: 'FREQ=MONTHLY;BYMONTHDAY=15',
          calendar: CalendarKind.gregorian),
      Case('Skat årligt', title: 'Skat', date: '2026-11-28', rrule: 'FREQ=YEARLY'),
      Case('Forsikring hvert år',
          title: 'Forsikring', date: '2026-11-28', rrule: 'FREQ=YEARLY'),
      Case('Fødselsdag hvert år den 5. januar',
          title: 'Fødselsdag',
          date: '2027-01-05',
          rrule: 'FREQ=YEARLY;BYMONTH=1;BYMONTHDAY=5'),
      Case('Filter hver! 3. dag',
          title: 'Filter',
          date: '2026-11-28',
          rrule: 'FREQ=DAILY;INTERVAL=3',
          fromCompletion: true),
      Case('Filter hver 2. uge',
          title: 'Filter', rrule: 'FREQ=WEEKLY;INTERVAL=2', fromCompletion: false),
      Case('Standup hver mandag kl. 9',
          title: 'Standup',
          date: '2026-11-30',
          time: '09:00',
          rrule: 'FREQ=WEEKLY;BYDAY=MO'),
      // Today's 8 o'clock has passed: the first occurrence is tomorrow.
      Case('Medicin hver dag kl. 8',
          title: 'Medicin', date: '2026-11-29', time: '08:00', rrule: 'FREQ=DAILY'),
      Case('Møde hver sidste fredag',
          title: 'Møde', date: '2026-12-25', rrule: 'FREQ=MONTHLY;BYDAY=-1FR'),
    ]);
  });

  group('duration, priority, tags and lists', () {
    runCases('da', context, const [
      Case('Fokus i 45 min', title: 'Fokus', duration: 45, noDate: true),
      Case('Workshop i morgen i 2 timer',
          title: 'Workshop', date: '2026-11-29', duration: 120),
      Case('Møde i morgen kl. 14.30 i 45 min',
          title: 'Møde', date: '2026-11-29', time: '14:30', duration: 45),
      Case('Lur i en halv time', title: 'Lur', duration: 30),
      Case('Mail til Sam p2', title: 'Mail til Sam', priority: Priority.medium),
      Case('Ret fejl !3', title: 'Ret fejl', priority: Priority.low),
      Case('Læs bog #læsning', title: 'Læs bog', tags: ['læsning']),
      Case('Køb gave @Hjem', title: 'Køb gave', list: 'Hjem'),
    ]);
  });

  group('English is the second grammar', () {
    runCases('da', context, const [
      Case('Call bank tomorrow 5pm',
          title: 'Call bank', date: '2026-11-29', time: '17:00'),
    ]);
  });

  group('what must not be recognised', () {
    runCases('da', context, const [
      Case('Se solopgangen', title: 'Se solopgangen', noDate: true),
      Case('Køb 2 liter mælk', title: 'Køb 2 liter mælk', noDate: true),
      Case('Find mandagens noter', title: 'Find mandagens noter', noDate: true),
      Case('Ryd op i dagligstuen', title: 'Ryd op i dagligstuen', noDate: true),
    ]);
  });

  test('spans cover exactly the recognised Danish text', () {
    const text = 'Ring til tandlægen i morgen kl. 9';
    final parsed = NlParser.forLanguage('da').parse(text, context);
    expect(parsed.spans.map((s) => s.text), ['i morgen', 'kl. 9']);
    expect(parsed.spans.map((s) => s.kind), [SpanKind.date, SpanKind.time]);
  });
}
