import 'package:everyday_todo/core/l10n/calendar/calendar_system.dart';
import 'package:everyday_todo/core/l10n/fmt.dart';
import 'package:everyday_todo/core/l10n/locale_profile.dart';
import 'package:everyday_todo/core/time/day.dart';
import 'package:everyday_todo/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';

Fmt fmtFor(
  AppLanguage language, {
  Map<String, String> settings = const {},
  String country = 'GB',
  bool device24 = true,
}) {
  final profile = LocaleProfile.resolve(
    settings: AppSettings({SettingKeys.language: language.code, ...settings}),
    deviceLanguageCode: 'en',
    deviceCountryCode: country,
    deviceUses24Hour: device24,
  );
  return Fmt.forProfile(profile);
}

void main() {
  const saturday = Day(2026, 11, 28); // 7 Azar 1405
  final en = fmtFor(AppLanguage.en);
  final fa = fmtFor(AppLanguage.fa);
  final da = fmtFor(AppLanguage.da);

  group('short date matches the brief', () {
    test('English', () => expect(en.shortDate(saturday), 'Sat 28 Nov'));
    test('Persian', () => expect(fa.shortDate(saturday), 'شنبه ۷ آذر'));
    test('Danish', () => expect(da.shortDate(saturday), 'lør. 28. nov.'));
  });

  group('dates', () {
    test('English', () {
      expect(en.dayMonth(saturday), '28 November');
      expect(en.fullDate(saturday), '28 November 2026');
      expect(en.weekdayDate(saturday), 'Saturday 28 November');
      expect(en.monthYear(2026, 11), 'November 2026');
      expect(en.dayOfMonth(saturday), '28');
      expect(en.secondaryDate(saturday), '7 Azar 1405');
    });

    test('Persian is Jalali with Persian digits', () {
      expect(fa.dayMonth(saturday), '۷ آذر');
      expect(fa.fullDate(saturday), '۷ آذر ۱۴۰۵');
      expect(fa.weekdayDate(saturday), 'شنبه ۷ آذر');
      expect(fa.monthYear(1405, 9), 'آذر ۱۴۰۵');
      expect(fa.dayOfMonth(saturday), '۷');
      expect(fa.secondaryDate(saturday), '۲۸ نوامبر ۲۰۲۶');
      expect(fa.dayOfMonth(saturday, calendar: CalendarKind.gregorian), '۲۸');
    });

    test('Danish', () {
      expect(da.dayMonth(saturday), '28. november');
      expect(da.fullDate(saturday), '28. november 2026');
      expect(da.weekdayDate(saturday), 'lørdag 28. november');
      expect(da.monthYear(2026, 11), 'November 2026');
      expect(da.weekNumber(saturday), 'Uge 48');
    });

    test('Persian with Latin digits and the Gregorian calendar', () {
      final latin =
          fmtFor(AppLanguage.fa, settings: {SettingKeys.persianDigits: 'latin'});
      expect(latin.fullDate(saturday), '7 آذر 1405');
      final gregorian = fmtFor(AppLanguage.fa,
          settings: {SettingKeys.primaryCalendar: 'gregorian'});
      expect(gregorian.shortDate(saturday), 'شنبه ۲۸ نوامبر');
      expect(gregorian.secondaryDate(saturday), '۷ آذر ۱۴۰۵');
    });

    test('English on the Jalali calendar', () {
      final jalali = fmtFor(AppLanguage.en,
          settings: {SettingKeys.primaryCalendar: 'jalali'});
      expect(jalali.shortDate(saturday), 'Sat 7 Azar');
      expect(jalali.fullDate(saturday), '7 Azar 1405');
      expect(jalali.secondaryDate(saturday), '28 November 2026');
    });
  });

  group('relative days', () {
    test('English', () {
      expect(en.relativeDay(saturday, today: saturday), 'Today');
      expect(en.relativeDay(saturday.addDays(1), today: saturday), 'Tomorrow');
      expect(en.relativeDay(saturday.addDays(-1), today: saturday), 'Yesterday');
      expect(en.relativeDay(saturday.addDays(3), today: saturday), 'Tuesday');
      expect(en.relativeDay(saturday.addDays(9), today: saturday), 'Mon 7 Dec');
      expect(en.relativeDay(const Day(2027, 2, 1), today: saturday),
          'Mon 1 Feb 2027');
      expect(en.rowDate(saturday.addDays(-2), today: saturday), 'Thu');
      expect(en.rowDate(saturday.addDays(20), today: saturday), '18 Dec');
      expect(en.rowDate(const Day(2027, 2, 1), today: saturday), '1 Feb 2027');
    });

    test('Persian', () {
      expect(fa.relativeDay(saturday, today: saturday), 'امروز');
      expect(fa.relativeDay(saturday.addDays(1), today: saturday), 'فردا');
      expect(fa.relativeDay(saturday.addDays(3), today: saturday), 'سه‌شنبه');
      expect(fa.rowDate(saturday.addDays(24), today: saturday), '۱ دی');
      // 1 Farvardin 1406 is in the next Jalali year.
      expect(fa.rowDate(const Day(2027, 3, 21), today: saturday),
          '۱ فروردین ۱۴۰۶');
    });

    test('Danish', () {
      expect(da.relativeDay(saturday, today: saturday), 'I dag');
      expect(da.relativeDay(saturday.addDays(1), today: saturday), 'I morgen');
      expect(da.relativeDay(saturday.addDays(-1), today: saturday), 'I går');
      expect(da.relativeDay(saturday.addDays(3), today: saturday), 'Tirsdag');
      expect(da.rowDate(saturday.addDays(-2), today: saturday), 'Tors.');
    });
  });

  group('times', () {
    test('24-hour', () {
      expect(en.time(17 * 60), '17:00');
      expect(en.time(9 * 60 + 5), '09:05');
      expect(fa.time(14 * 60 + 30), '۱۴:۳۰');
      expect(da.time(17 * 60 + 30), '17.30');
    });

    test('12-hour', () {
      final us = fmtFor(AppLanguage.en, country: 'US', device24: false);
      expect(us.time(17 * 60), '5:00 PM');
      expect(us.time(0), '12:00 AM');
      expect(us.time(12 * 60 + 15), '12:15 PM');
      final forced =
          fmtFor(AppLanguage.da, settings: {SettingKeys.timeFormat: 'h12'});
      expect(forced.time(17 * 60 + 30), '5.30 PM');
    });

    test('durations and timers', () {
      expect(en.duration(45), '45 min');
      expect(en.duration(120), '2 h');
      expect(en.duration(90), '1 h 30 min');
      expect(fa.duration(45), '۴۵ دقیقه');
      expect(fa.duration(90), '۱ ساعت و ۳۰ دقیقه');
      expect(da.duration(120), '2 t');
      expect(en.timer(25 * 60), '25:00');
      expect(en.timer(3725), '1:02:05');
      expect(fa.timer(65), '۰۱:۰۵');
    });
  });

  group('numbers', () {
    test('digits follow the profile', () {
      expect(en.number(7), '7');
      expect(fa.number(1405), '۱۴۰۵');
      expect(fa.number(2.5), '۲٫۵');
      expect(da.number(2.5), '2,5');
      expect(en.number(3.0), '3');
      expect(fa.fraction(2, 5), '۲/۵');
      expect(fa.digits('7 tasks'), '۷ tasks');
      expect(en.digits('7 tasks'), '7 tasks');
    });
  });

  group('names', () {
    test('weekdays', () {
      expect(en.weekday(DateTime.monday), 'Monday');
      expect(fa.weekday(DateTime.friday), 'جمعه');
      expect(da.weekday(DateTime.sunday), 'søndag');
      expect(en.weekdayNarrow(DateTime.wednesday), 'W');
    });

    test('months in both calendars', () {
      expect(en.monthName(1), 'January');
      expect(en.monthName(1, calendar: CalendarKind.jalali), 'Farvardin');
      expect(fa.monthName(10), 'دی');
      expect(fa.monthName(1, calendar: CalendarKind.gregorian), 'ژانویه');
      expect(da.monthName(5, short: true), 'maj');
      expect(da.monthName(12, calendar: CalendarKind.jalali), 'Esfand');
    });
  });
}
