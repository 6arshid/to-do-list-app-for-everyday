import '../../features/settings/domain/app_settings.dart';
import 'calendar/calendar_system.dart';

/// The languages the app ships in.
enum AppLanguage {
  en('en'),
  fa('fa'),
  da('da');

  const AppLanguage(this.code);

  final String code;

  bool get isRtl => this == fa;

  static AppLanguage fromCode(String? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return en;
  }
}

/// Everything that decides how dates, numbers and weeks read for the user:
/// the language plus the calendar, digit, clock and week settings resolved
/// against the device.
class LocaleProfile {
  const LocaleProfile({
    required this.language,
    required this.calendar,
    required this.showSecondaryCalendar,
    required this.firstDayOfWeek,
    required this.use24Hour,
    required this.persianDigits,
    required this.showWeekNumbers,
  });

  /// Resolves the effective profile from [settings] and the device's
  /// language, region and clock preference.
  factory LocaleProfile.resolve({
    required AppSettings settings,
    required String deviceLanguageCode,
    String? deviceCountryCode,
    required bool deviceUses24Hour,
  }) {
    final language = switch (settings.language) {
      LanguageSetting.en => AppLanguage.en,
      LanguageSetting.fa => AppLanguage.fa,
      LanguageSetting.da => AppLanguage.da,
      LanguageSetting.system => _supported(deviceLanguageCode),
    };

    final calendar = settings.primaryCalendar ??
        (language == AppLanguage.fa
            ? CalendarKind.jalali
            : CalendarKind.gregorian);

    final firstDay = switch (settings.firstDayOfWeek) {
      FirstDaySetting.saturday => DateTime.saturday,
      FirstDaySetting.sunday => DateTime.sunday,
      FirstDaySetting.monday => DateTime.monday,
      FirstDaySetting.auto => switch (language) {
          AppLanguage.fa => DateTime.saturday,
          AppLanguage.da => DateTime.monday,
          AppLanguage.en => _regionFirstDay(deviceCountryCode),
        },
    };

    final use24Hour = switch (settings.timeFormat) {
      TimeFormatSetting.h12 => false,
      TimeFormatSetting.h24 => true,
      TimeFormatSetting.auto =>
        language == AppLanguage.en ? deviceUses24Hour : true,
    };

    return LocaleProfile(
      language: language,
      calendar: calendar,
      showSecondaryCalendar: settings.showSecondaryCalendar,
      firstDayOfWeek: firstDay,
      use24Hour: use24Hour,
      persianDigits: language == AppLanguage.fa &&
          settings.persianDigits == DigitsSetting.persian,
      showWeekNumbers: settings.showWeekNumbers ?? language == AppLanguage.da,
    );
  }

  final AppLanguage language;

  /// The calendar dates are shown and picked in.
  final CalendarKind calendar;

  final bool showSecondaryCalendar;

  /// ISO weekday (Monday is 1) the week starts on.
  final int firstDayOfWeek;

  final bool use24Hour;
  final bool persianDigits;
  final bool showWeekNumbers;

  bool get isRtl => language.isRtl;

  CalendarSystem get calendarSystem => CalendarSystem.of(calendar);

  /// The secondary calendar is only meaningful where two calendars are in
  /// daily use: Persian, or anyone who picked Jalali as primary.
  bool get hasSecondaryCalendar =>
      showSecondaryCalendar &&
      (language == AppLanguage.fa || calendar == CalendarKind.jalali);

  /// ISO weekdays tinted as the weekend: Friday in Persian, otherwise
  /// Saturday and Sunday.
  Set<int> get weekendDays => language == AppLanguage.fa
      ? const {DateTime.friday}
      : const {DateTime.saturday, DateTime.sunday};

  /// The day "this weekend" resolves to.
  int get weekendStart =>
      language == AppLanguage.fa ? DateTime.thursday : DateTime.saturday;

  /// ISO weekdays that "every weekday" means.
  List<int> get workdays => language == AppLanguage.fa
      ? const [
          DateTime.saturday,
          DateTime.sunday,
          DateTime.monday,
          DateTime.tuesday,
          DateTime.wednesday,
        ]
      : const [
          DateTime.monday,
          DateTime.tuesday,
          DateTime.wednesday,
          DateTime.thursday,
          DateTime.friday,
        ];

  /// The seven ISO weekdays in display order, starting at [firstDayOfWeek].
  List<int> get weekdayOrder =>
      [for (var i = 0; i < 7; i++) (firstDayOfWeek - 1 + i) % 7 + 1];

  static AppLanguage _supported(String code) {
    for (final language in AppLanguage.values) {
      if (language.code == code) return language;
    }
    return AppLanguage.en;
  }

  static const _sundayFirst = {
    'US', 'CA', 'MX', 'BR', 'AR', 'CO', 'PE', 'VE', 'CL', 'JP', 'KR', 'TW',
    'HK', 'IL', 'IN', 'PH', 'TH', 'ZA', 'AU', 'SA', 'ID', 'SG', 'PK', 'KE',
  };

  static const _saturdayFirst = {
    'IR', 'AF', 'EG', 'AE', 'BH', 'DZ', 'IQ', 'JO', 'KW', 'LY', 'OM', 'QA',
    'SY', 'DJ', 'SD',
  };

  static int _regionFirstDay(String? country) {
    final code = country?.toUpperCase();
    if (code == null) return DateTime.monday;
    if (_sundayFirst.contains(code)) return DateTime.sunday;
    if (_saturdayFirst.contains(code)) return DateTime.saturday;
    return DateTime.monday;
  }

  @override
  bool operator ==(Object other) =>
      other is LocaleProfile &&
      other.language == language &&
      other.calendar == calendar &&
      other.showSecondaryCalendar == showSecondaryCalendar &&
      other.firstDayOfWeek == firstDayOfWeek &&
      other.use24Hour == use24Hour &&
      other.persianDigits == persianDigits &&
      other.showWeekNumbers == showWeekNumbers;

  @override
  int get hashCode => Object.hash(language, calendar, showSecondaryCalendar,
      firstDayOfWeek, use24Hour, persianDigits, showWeekNumbers);
}
