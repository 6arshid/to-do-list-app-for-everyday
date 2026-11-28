// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get navToday => 'امروز';

  @override
  String get navUpcoming => 'پیش‌رو';

  @override
  String get navInbox => 'صندوق ورودی';

  @override
  String get navLists => 'فهرست‌ها';

  @override
  String get navCalendar => 'تقویم';

  @override
  String get navHabits => 'عادت‌ها';

  @override
  String get navFocus => 'تمرکز';

  @override
  String get navStatistics => 'آمار';

  @override
  String get navCountdowns => 'روزشمار';

  @override
  String get navMatrix => 'ماتریس';

  @override
  String get navSearch => 'جست‌وجو';

  @override
  String get navTags => 'برچسب‌ها';

  @override
  String get navFilters => 'فیلترها';

  @override
  String get settings => 'تنظیمات';

  @override
  String get addTaskHint => 'افزودن کار';

  @override
  String get overdue => 'عقب‌افتاده';

  @override
  String get planMyDay => 'برنامه‌ریزی امروز';

  @override
  String get taskCompleted => 'کار انجام شد';

  @override
  String get undo => 'واگرد';

  @override
  String get emptyToday => 'برای امروز کاری نمانده است.';

  @override
  String get emptyInbox =>
      'صندوق ورودی خالی است. هر چه در ذهن دارید اینجا بنویسید.';

  @override
  String get deletedInfo =>
      'حذف شد. تا ۳۰ روز می‌توانید آن را از زباله‌دان برگردانید.';

  @override
  String get actionCancel => 'لغو';

  @override
  String get actionClose => 'بستن';

  @override
  String get actionBack => 'بازگشت';

  @override
  String get actionMore => 'بیشتر';

  @override
  String get actionDone => 'تأیید';

  @override
  String get actionSkip => 'رد کردن';

  @override
  String get actionNext => 'بعدی';

  @override
  String jalaliMonth(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'm1': 'فروردین',
      'm2': 'اردیبهشت',
      'm3': 'خرداد',
      'm4': 'تیر',
      'm5': 'مرداد',
      'm6': 'شهریور',
      'm7': 'مهر',
      'm8': 'آبان',
      'm9': 'آذر',
      'm10': 'دی',
      'm11': 'بهمن',
      'm12': 'اسفند',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get dayToday => 'امروز';

  @override
  String get dayTomorrow => 'فردا';

  @override
  String get dayYesterday => 'دیروز';

  @override
  String weekNumber(int week) {
    return 'هفتهٔ $week';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes دقیقه';
  }

  @override
  String durationHours(int hours) {
    return '$hours ساعت';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours ساعت و $minutes دقیقه';
  }

  @override
  String get settingsGeneral => 'عمومی';

  @override
  String get settingsAppearance => 'ظاهر';

  @override
  String get settingsAbout => 'درباره';

  @override
  String get settingsLanguage => 'زبان';

  @override
  String get languageSystem => 'مطابق دستگاه';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePersian => 'فارسی';

  @override
  String get languageDanish => 'Dansk';

  @override
  String get settingsTheme => 'پوسته';

  @override
  String get themeSystem => 'مطابق دستگاه';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeDark => 'تیره';

  @override
  String get settingsTrueBlack => 'سیاه خالص در پوستهٔ تیره';

  @override
  String get settingsAccent => 'رنگ تأکید';

  @override
  String get colorFiroozeh => 'فیروزه‌ای';

  @override
  String get colorLapis => 'لاجوردی';

  @override
  String get colorPomegranate => 'اناری';

  @override
  String get colorSaffron => 'زعفرانی';

  @override
  String get colorPistachio => 'پسته‌ای';

  @override
  String get colorPlum => 'آلویی';

  @override
  String get colorRose => 'گلی';

  @override
  String get colorSumac => 'سماقی';

  @override
  String get colorSky => 'آسمانی';

  @override
  String get colorOlive => 'زیتونی';

  @override
  String get colorSlate => 'خاکستری';

  @override
  String get colorInk => 'مرکبی';

  @override
  String get settingsTextSize => 'اندازهٔ متن';

  @override
  String get settingsDensity => 'فشردگی';

  @override
  String get densityComfortable => 'راحت';

  @override
  String get densityCompact => 'فشرده';

  @override
  String get settingsPrimaryCalendar => 'تقویم';

  @override
  String get calendarGregorian => 'میلادی';

  @override
  String get calendarJalali => 'هجری خورشیدی';

  @override
  String get settingsSecondaryCalendar => 'نمایش تاریخ در تقویم دیگر';

  @override
  String get settingsFirstDay => 'آغاز هفته';

  @override
  String get optionAutomatic => 'خودکار';

  @override
  String get settingsTimeFormat => 'قالب ساعت';

  @override
  String get timeFormat12 => '۱۲ ساعته';

  @override
  String get timeFormat24 => '۲۴ ساعته';

  @override
  String get settingsDigits => 'ارقام';

  @override
  String get digitsPersian => 'فارسی (۱۲۳)';

  @override
  String get digitsLatin => 'لاتین (123)';

  @override
  String get settingsWeekNumbers => 'نمایش شمارهٔ هفته';

  @override
  String aboutVersion(String version) {
    return 'نسخهٔ $version';
  }

  @override
  String aboutMadeBy(String developer) {
    return 'ساختهٔ $developer';
  }

  @override
  String get aboutPrivacy => 'هر چه می‌نویسید روی همین دستگاه می‌ماند.';

  @override
  String get aboutLicences => 'مجوزهای متن‌باز';

  @override
  String aboutCopyright(String year, String developer) {
    return '© $year $developer. همهٔ حقوق محفوظ است.';
  }

  @override
  String get aboutSendEmail => 'فرستادن ایمیل';

  @override
  String get aboutOpenWebsite => 'باز کردن وب‌سایت';

  @override
  String get linkCopiedInstead =>
      'برنامه‌ای برای باز کردن این نشانی پیدا نشد؛ نشانی کپی شد.';
}
