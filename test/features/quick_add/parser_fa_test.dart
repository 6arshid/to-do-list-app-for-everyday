import 'package:everyday_todo/core/l10n/calendar/calendar_system.dart';
import 'package:everyday_todo/features/quick_add/domain/nl_parser.dart';
import 'package:everyday_todo/features/quick_add/domain/parsed_task.dart';
import 'package:everyday_todo/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';

import 'parser_support.dart';

void main() {
  // Persian conventions: Jalali calendar, week from Saturday, Thursday as
  // "the weekend", Saturday to Wednesday as working days.
  final context = ParseContext(
    now: parserNow,
    calendar: CalendarKind.jalali,
    firstDayOfWeek: DateTime.saturday,
    weekendStart: DateTime.thursday,
    workdays: const [6, 7, 1, 2, 3],
    listNames: const ['خانه', 'کار'],
  );

  group('reference cases from the brief', () {
    runCases('fa', context, const [
      Case('خرید نان فردا ساعت ۸ صبح',
          title: 'خرید نان', date: '2026-11-29', time: '08:00'),
      Case('جلسه سه‌شنبه ۱۴:۳۰',
          title: 'جلسه', date: '2026-12-01', time: '14:30'),
      // 1 Dey 1405: monthly on day 1 of the Jalali month.
      Case('پرداخت اجاره اول هر ماه',
          title: 'پرداخت اجاره',
          date: '2026-12-22',
          rrule: 'FREQ=MONTHLY;BYMONTHDAY=1',
          calendar: CalendarKind.jalali),
    ]);
  });

  group('relative days, with every way of writing the joiner', () {
    runCases('fa', context, const [
      Case('تماس با دکتر امروز', title: 'تماس با دکتر', date: '2026-11-28'),
      Case('ورزش فردا', title: 'ورزش', date: '2026-11-29', noTime: true),
      Case('سفر پس‌فردا', title: 'سفر', date: '2026-11-30'),
      Case('سفر پس فردا', title: 'سفر', date: '2026-11-30'),
      Case('سفر پسفردا', title: 'سفر', date: '2026-11-30'),
      Case('فیلم امشب', title: 'فیلم', date: '2026-11-28', time: '19:00'),
    ]);
  });

  group('weekdays', () {
    runCases('fa', context, const [
      // Today is Saturday: the name means the next one.
      Case('جلسه شنبه', title: 'جلسه', date: '2026-12-05'),
      Case('جلسه یکشنبه', title: 'جلسه', date: '2026-11-29'),
      Case('جلسه یک‌شنبه', title: 'جلسه', date: '2026-11-29'),
      Case('جلسه دوشنبه', title: 'جلسه', date: '2026-11-30'),
      Case('جلسه سه شنبه', title: 'جلسه', date: '2026-12-01'),
      Case('جلسه چهارشنبه ساعت ۱۰',
          title: 'جلسه', date: '2026-12-02', time: '10:00'),
      Case('جلسه پنج‌شنبه', title: 'جلسه', date: '2026-12-03'),
      Case('مهمانی جمعه', title: 'مهمانی', date: '2026-12-04'),
      Case('جلسه شنبه‌ی بعد', title: 'جلسه', date: '2026-12-05'),
      Case('جلسه شنبه آینده', title: 'جلسه', date: '2026-12-05'),
      Case('جلسه دوشنبهٔ بعد', title: 'جلسه', date: '2026-12-07'),
      Case('دکتر روز دوشنبه ساعت ۱۶',
          title: 'دکتر', date: '2026-11-30', time: '16:00'),
    ]);
  });

  group('offsets and week words', () {
    runCases('fa', context, const [
      Case('گزارش ۳ روز دیگر', title: 'گزارش', date: '2026-12-01'),
      Case('سفر ۲ هفته دیگه', title: 'سفر', date: '2026-12-12'),
      Case('تماس یک ساعت دیگر',
          title: 'تماس', date: '2026-11-28', time: '11:00'),
      Case('تماس ۳۰ دقیقه دیگر',
          title: 'تماس', date: '2026-11-28', time: '10:30'),
      // The Persian week starts on Saturday.
      Case('برنامه هفته بعد', title: 'برنامه', date: '2026-12-05'),
      Case('برنامه هفته آینده', title: 'برنامه', date: '2026-12-05'),
      Case('برنامه هفتهٔ بعد', title: 'برنامه', date: '2026-12-05'),
      // "The weekend" is Thursday.
      Case('کوه آخر هفته', title: 'کوه', date: '2026-12-03'),
      // The first day of the next Jalali month: 1 Dey.
      Case('پروژه ماه بعد', title: 'پروژه', date: '2026-12-22'),
    ]);
  });

  group('dates in both calendars', () {
    runCases('fa', context, const [
      Case('تولد ۱۵ دی', title: 'تولد', date: '2027-01-05'),
      Case('تولد ۱۵ دی ۱۴۰۵', title: 'تولد', date: '2027-01-05'),
      Case('تولد پانزدهم دی', title: 'تولد', date: '2027-01-05'),
      Case('قرار ۱۴۰۵/۱۰/۱۵', title: 'قرار', date: '2027-01-05'),
      // Two numbers are month/day in the Jalali calendar.
      Case('قرار ۱۰/۱۵', title: 'قرار', date: '2027-01-05'),
      // A Persian name of a Gregorian month gives a Gregorian date.
      Case('همایش ۵ ژانویه', title: 'همایش', date: '2027-01-05'),
      Case('همایش ۲۰۲۷/۰۱/۰۵', title: 'همایش', date: '2027-01-05'),
      // 5 Azar has passed this year: 5 Azar 1406.
      Case('قرار ۵ آذر', title: 'قرار', date: '2027-11-26'),
      Case('نوبت دکتر ۲۵ اسفند', title: 'نوبت دکتر', date: '2027-03-16'),
      // 30 Esfand does not exist in 1405 or 1406; the next leap year is 1408.
      Case('جشن ۳۰ اسفند', title: 'جشن', date: '2030-03-20'),
      Case('قرار ۳۱ مهر', title: 'قرار ۳۱ مهر', noDate: true),
    ]);
  });

  group('times', () {
    runCases('fa', context, const [
      // A bare hour from 1 to 6 means the afternoon.
      Case('جلسه ساعت ۵', title: 'جلسه', date: '2026-11-28', time: '17:00'),
      Case('جلسه ۱۷:۳۰', title: 'جلسه', date: '2026-11-28', time: '17:30'),
      // Already past today: tomorrow.
      Case('بیداری ۸ صبح', title: 'بیداری', date: '2026-11-29', time: '08:00'),
      Case('چای ۵ عصر', title: 'چای', date: '2026-11-28', time: '17:00'),
      Case('ناهار ظهر', title: 'ناهار', date: '2026-11-28', time: '12:00'),
      Case('خواب ۱۱ شب', title: 'خواب', date: '2026-11-28', time: '23:00'),
      Case('ورزش صبح', title: 'ورزش', date: '2026-11-29', time: '09:00'),
      Case('مطالعه بعدازظهر',
          title: 'مطالعه', date: '2026-11-28', time: '15:00'),
      Case('مطالعه بعد از ظهر',
          title: 'مطالعه', date: '2026-11-28', time: '15:00'),
      Case('پیاده‌روی عصر',
          title: 'پیاده‌روی', date: '2026-11-28', time: '19:00'),
      Case('فیلم شب', title: 'فیلم', date: '2026-11-28', time: '21:00'),
      Case('جلسه فردا ساعت ۸ و نیم',
          title: 'جلسه', date: '2026-11-29', time: '08:30'),
      Case('جلسه امروز نیمه‌شب',
          title: 'جلسه', date: '2026-11-28', time: '00:00'),
      Case('قرار فردا ۳ بعدازظهر',
          title: 'قرار', date: '2026-11-29', time: '15:00'),
    ]);
  });

  group('recurrence', () {
    runCases('fa', context, const [
      Case('آب دادن گل‌ها هر روز',
          title: 'آب دادن گل‌ها', date: '2026-11-28', rrule: 'FREQ=DAILY'),
      Case('ویتامین روزانه',
          title: 'ویتامین', date: '2026-11-28', rrule: 'FREQ=DAILY'),
      // Today is a Saturday, so the first occurrence is today.
      Case('جلسه هر شنبه',
          title: 'جلسه', date: '2026-11-28', rrule: 'FREQ=WEEKLY;BYDAY=SA'),
      Case('کلاس هر شنبه و دوشنبه',
          title: 'کلاس', date: '2026-11-28', rrule: 'FREQ=WEEKLY;BYDAY=MO,SA'),
      Case('کلاس شنبه‌ها',
          title: 'کلاس', date: '2026-11-28', rrule: 'FREQ=WEEKLY;BYDAY=SA'),
      Case('زباله هر ۲ هفته',
          title: 'زباله', date: '2026-11-28', rrule: 'FREQ=WEEKLY;INTERVAL=2'),
      Case('بودجه ماهانه',
          title: 'بودجه',
          date: '2026-11-28',
          rrule: 'FREQ=MONTHLY',
          calendar: CalendarKind.jalali),
      // 15 Azar 1405.
      Case('قبض پانزدهم هر ماه',
          title: 'قبض',
          date: '2026-12-06',
          rrule: 'FREQ=MONTHLY;BYMONTHDAY=15',
          calendar: CalendarKind.jalali),
      Case('قبض ۱۵ هر ماه',
          title: 'قبض', date: '2026-12-06', rrule: 'FREQ=MONTHLY;BYMONTHDAY=15'),
      Case('مالیات سالانه',
          title: 'مالیات',
          date: '2026-11-28',
          rrule: 'FREQ=YEARLY',
          calendar: CalendarKind.jalali),
      Case('تولد مادر هر سال ۱۵ دی',
          title: 'تولد مادر',
          date: '2027-01-05',
          rrule: 'FREQ=YEARLY;BYMONTH=10;BYMONTHDAY=15',
          calendar: CalendarKind.jalali),
      Case('فیلتر هر! ۳ روز',
          title: 'فیلتر',
          date: '2026-11-28',
          rrule: 'FREQ=DAILY;INTERVAL=3',
          fromCompletion: true),
      // Working days in Persian run from Saturday to Wednesday.
      Case('گزارش هر روز کاری',
          title: 'گزارش',
          date: '2026-11-28',
          rrule: 'FREQ=WEEKLY;BYDAY=MO,TU,WE,SA,SU'),
      Case('جلسه هر دوشنبه ساعت ۹',
          title: 'جلسه',
          date: '2026-11-30',
          time: '09:00',
          rrule: 'FREQ=WEEKLY;BYDAY=MO'),
    ]);
  });

  group('duration, priority, tags and lists', () {
    runCases('fa', context, const [
      Case('تمرین به مدت ۴۵ دقیقه', title: 'تمرین', duration: 45, noDate: true),
      Case('جلسه فردا به مدت ۲ ساعت',
          title: 'جلسه', date: '2026-11-29', duration: 120),
      Case('مطالعه به مدت نیم ساعت', title: 'مطالعه', duration: 30),
      Case('خرید #خانه !1',
          title: 'خرید', tags: ['خانه'], priority: Priority.high),
      Case('تماس p2', title: 'تماس', priority: Priority.medium),
      Case('خرید هدیه @خانه', title: 'خرید هدیه', list: 'خانه'),
      Case('گزارش #کار‌های‌فوری', title: 'گزارش', tags: ['کار‌های‌فوری']),
    ]);
  });

  group('digit scripts and letter forms', () {
    runCases('fa', context, const [
      Case('خرید نان فردا ساعت 8 صبح',
          title: 'خرید نان', date: '2026-11-29', time: '08:00'),
      // Arabic-Indic digits.
      Case('جلسه سه شنبه ٣ بعدازظهر',
          title: 'جلسه', date: '2026-12-01', time: '15:00'),
      // Arabic yeh and kaf.
      Case('قرار يكشنبه', title: 'قرار', date: '2026-11-29'),
      // آذر typed without its madda.
      Case('قرار ۱۵ اذر', title: 'قرار', date: '2026-12-06'),
    ]);
  });

  group('English is the second grammar', () {
    runCases('fa', context, const [
      Case('meeting tomorrow 5pm',
          title: 'meeting', date: '2026-11-29', time: '17:00'),
      Case('جلسه tomorrow', title: 'جلسه', date: '2026-11-29'),
    ]);
  });

  group('what must not be recognised', () {
    runCases('fa', context, const [
      Case('خرید ۲ کیلو سیب', title: 'خرید ۲ کیلو سیب', noDate: true),
      Case('نامه به مهران', title: 'نامه به مهران', noDate: true),
      Case('تعمیر شیر آب', title: 'تعمیر شیر آب', noDate: true),
      Case('خرید دیوارکوب', title: 'خرید دیوارکوب', noDate: true),
    ]);
  });

  test('with the Gregorian calendar chosen, monthly repeats are Gregorian', () {
    final gregorian = ParseContext(
      now: parserNow,
      firstDayOfWeek: DateTime.saturday,
      weekendStart: DateTime.thursday,
    );
    final parsed = NlParser.forLanguage('fa')
        .parse('پرداخت اجاره اول هر ماه', gregorian);
    expect(parsed.calendar, CalendarKind.gregorian);
    expect(parsed.date!.toIso(), '2026-12-01');
  });

  test('spans cover exactly the recognised Persian text', () {
    const text = 'خرید نان فردا ساعت ۸ صبح';
    final parsed = NlParser.forLanguage('fa').parse(text, context);
    expect(parsed.spans.map((s) => s.text), ['فردا', 'ساعت ۸ صبح']);
    expect(parsed.spans.map((s) => s.kind), [SpanKind.date, SpanKind.time]);
  });
}
