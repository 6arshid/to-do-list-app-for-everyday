import 'package:everyday_todo/core/l10n/calendar/calendar_system.dart';
import 'package:everyday_todo/core/l10n/locale_profile.dart';
import 'package:everyday_todo/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';

LocaleProfile resolve(
  Map<String, String> settings, {
  String language = 'en',
  String? country = 'GB',
  bool device24 = true,
}) =>
    LocaleProfile.resolve(
      settings: AppSettings(settings),
      deviceLanguageCode: language,
      deviceCountryCode: country,
      deviceUses24Hour: device24,
    );

void main() {
  test('follows the device language, falling back to English', () {
    expect(resolve({}, language: 'fa').language, AppLanguage.fa);
    expect(resolve({}, language: 'da').language, AppLanguage.da);
    expect(resolve({}, language: 'de').language, AppLanguage.en);
    expect(resolve({SettingKeys.language: 'da'}, language: 'fa').language,
        AppLanguage.da);
  });

  test('Persian defaults: right to left, Jalali, Saturday, Friday weekend', () {
    final fa = resolve({SettingKeys.language: 'fa'});
    expect(fa.isRtl, isTrue);
    expect(fa.calendar, CalendarKind.jalali);
    expect(fa.firstDayOfWeek, DateTime.saturday);
    expect(fa.weekendDays, {DateTime.friday});
    expect(fa.weekendStart, DateTime.thursday);
    expect(fa.use24Hour, isTrue);
    expect(fa.persianDigits, isTrue);
    expect(fa.showWeekNumbers, isFalse);
    expect(fa.hasSecondaryCalendar, isTrue);
    expect(fa.workdays.first, DateTime.saturday);
    expect(fa.workdays.last, DateTime.wednesday);
    expect(fa.weekdayOrder, [6, 7, 1, 2, 3, 4, 5]);
  });

  test('Danish defaults: Monday, week numbers, 24-hour', () {
    final da = resolve({SettingKeys.language: 'da'}, device24: false);
    expect(da.isRtl, isFalse);
    expect(da.calendar, CalendarKind.gregorian);
    expect(da.firstDayOfWeek, DateTime.monday);
    expect(da.weekendDays, {DateTime.saturday, DateTime.sunday});
    expect(da.use24Hour, isTrue);
    expect(da.showWeekNumbers, isTrue);
    expect(da.hasSecondaryCalendar, isFalse);
    expect(da.weekdayOrder, [1, 2, 3, 4, 5, 6, 7]);
  });

  test('English takes week start and clock from the device region', () {
    final us = resolve({}, country: 'US', device24: false);
    expect(us.firstDayOfWeek, DateTime.sunday);
    expect(us.use24Hour, isFalse);
    final gb = resolve({}, country: 'GB', device24: true);
    expect(gb.firstDayOfWeek, DateTime.monday);
    expect(gb.use24Hour, isTrue);
    expect(resolve({}, country: null).firstDayOfWeek, DateTime.monday);
  });

  test('settings override the defaults', () {
    final profile = resolve({
      SettingKeys.language: 'fa',
      SettingKeys.primaryCalendar: 'gregorian',
      SettingKeys.firstDayOfWeek: 'monday',
      SettingKeys.timeFormat: 'h12',
      SettingKeys.persianDigits: 'latin',
      SettingKeys.showWeekNumbers: '1',
      SettingKeys.showSecondaryCalendar: '0',
    });
    expect(profile.calendar, CalendarKind.gregorian);
    expect(profile.firstDayOfWeek, DateTime.monday);
    expect(profile.use24Hour, isFalse);
    expect(profile.persianDigits, isFalse);
    expect(profile.showWeekNumbers, isTrue);
    expect(profile.hasSecondaryCalendar, isFalse);
  });

  test('Latin digits never apply outside Persian', () {
    expect(resolve({SettingKeys.language: 'en'}).persianDigits, isFalse);
    expect(resolve({SettingKeys.language: 'da'}).persianDigits, isFalse);
  });
}
