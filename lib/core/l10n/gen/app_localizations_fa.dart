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

  @override
  String get taskAdded => 'کار افزوده شد';

  @override
  String tasksAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کار افزوده شد',
    );
    return '$_temp0';
  }

  @override
  String tasksCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کار انجام شد',
    );
    return '$_temp0';
  }

  @override
  String tasksMarkedWontDo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کار کنار گذاشته شد',
      one: 'کنار گذاشته شد',
    );
    return '$_temp0';
  }

  @override
  String tasksReopened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کار دوباره باز شد',
      one: 'کار دوباره باز شد',
    );
    return '$_temp0';
  }

  @override
  String tasksDeleted(int count) {
    return '$count کار حذف شد. تا ۳۰ روز می‌توانید آن‌ها را از زباله‌دان برگردانید.';
  }

  @override
  String tasksRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کار بازگردانده شد',
      one: 'کار بازگردانده شد',
    );
    return '$_temp0';
  }

  @override
  String get priorityChanged => 'اولویت تغییر کرد';

  @override
  String get dateChanged => 'تاریخ تغییر کرد';

  @override
  String get dateCleared => 'تاریخ برداشته شد';

  @override
  String get taskPinned => 'سنجاق شد';

  @override
  String get taskUnpinned => 'سنجاق برداشته شد';

  @override
  String get taskChanged => 'کار تغییر کرد';

  @override
  String get tagsChanged => 'برچسب‌ها تغییر کرد';

  @override
  String movedToList(String list) {
    return 'به «$list» منتقل شد';
  }

  @override
  String get taskMoved => 'کار جابه‌جا شد';

  @override
  String get nothingToUndo => 'چیزی برای واگرد نیست.';

  @override
  String get actionAdd => 'افزودن';

  @override
  String get actionSave => 'ذخیره';

  @override
  String get actionDelete => 'حذف';

  @override
  String get actionRestore => 'بازگردانی';

  @override
  String get actionDeleteForever => 'حذف برای همیشه';

  @override
  String get actionEmptyTrash => 'خالی کردن زباله‌دان';

  @override
  String get actionComplete => 'انجام شد';

  @override
  String get actionReopen => 'باز کردن دوباره';

  @override
  String get actionWontDo => 'کنار گذاشتن';

  @override
  String get actionRename => 'تغییر نام';

  @override
  String get actionEdit => 'ویرایش';

  @override
  String get actionDuplicate => 'تکثیر';

  @override
  String get actionArchive => 'بایگانی';

  @override
  String get actionUnarchive => 'خروج از بایگانی';

  @override
  String get actionMove => 'انتقال';

  @override
  String get actionMoveTo => 'انتقال به';

  @override
  String get actionMoveUp => 'یکی بالاتر';

  @override
  String get actionMoveDown => 'یکی پایین‌تر';

  @override
  String get actionIndent => 'تبدیل به زیرکار';

  @override
  String get actionOutdent => 'یک سطح بیرون';

  @override
  String get actionPin => 'سنجاق کردن';

  @override
  String get actionUnpin => 'برداشتن سنجاق';

  @override
  String get actionSelect => 'انتخاب';

  @override
  String get actionSelectAll => 'انتخاب همه';

  @override
  String get actionOpen => 'باز کردن';

  @override
  String get actionCollapse => 'جمع کردن';

  @override
  String get actionExpand => 'باز کردن';

  @override
  String selectedCount(int count) {
    return '$count مورد انتخاب شد';
  }

  @override
  String get priorityLabel => 'اولویت';

  @override
  String get priorityHigh => 'زیاد';

  @override
  String get priorityMedium => 'متوسط';

  @override
  String get priorityLow => 'کم';

  @override
  String get priorityNone => 'بدون اولویت';

  @override
  String a11yPriority(String priority) {
    String _temp0 = intl.Intl.selectLogic(priority, {
      'high': 'اولویت زیاد',
      'medium': 'اولویت متوسط',
      'low': 'اولویت کم',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String a11yStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'done': 'انجام‌شده',
      'wontDo': 'کنارگذاشته',
      'other': 'انجام‌نشده',
    });
    return '$_temp0';
  }

  @override
  String a11ySubtasks(int done, int total) {
    return '$done از $total زیرکار انجام شده';
  }

  @override
  String get a11yPinned => 'سنجاق‌شده';

  @override
  String get a11yRepeats => 'تکرارشونده';

  @override
  String get a11yHasReminder => 'یادآور دارد';

  @override
  String get a11yHasNotes => 'یادداشت دارد';

  @override
  String get a11yOverdue => 'عقب‌افتاده';

  @override
  String get a11yNote => 'یادداشت';

  @override
  String get taskTitleHint => 'نام کار';

  @override
  String get notesLabel => 'یادداشت';

  @override
  String get notesHint => 'افزودن یادداشت';

  @override
  String get subtasksLabel => 'زیرکارها';

  @override
  String get addSubtaskHint => 'افزودن زیرکار';

  @override
  String get fieldList => 'فهرست';

  @override
  String get fieldDate => 'تاریخ';

  @override
  String get fieldTags => 'برچسب‌ها';

  @override
  String get fieldSection => 'بخش';

  @override
  String get noDate => 'بدون تاریخ';

  @override
  String get noSection => 'بدون بخش';

  @override
  String get noTags => 'بدون برچسب';

  @override
  String get taskNotFound => 'این کار دیگر وجود ندارد.';

  @override
  String get maxDepthReached => 'زیرکارها حداکثر تا چهار سطح تو در تو می‌شوند.';

  @override
  String createdOn(String date) {
    return 'ساخته‌شده در $date';
  }

  @override
  String completedOn(String date) {
    return 'انجام‌شده در $date';
  }

  @override
  String deletedOn(String date) {
    return 'حذف‌شده در $date';
  }

  @override
  String get convertToNote => 'تبدیل به یادداشت';

  @override
  String get convertToTask => 'تبدیل به کار';

  @override
  String get completeSubtasksTitle =>
      'زیرکارهای باز هم انجام‌شده علامت بخورند؟';

  @override
  String completeSubtasksBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count زیرکار هنوز باز است.',
    );
    return '$_temp0 پاسخ شما به خاطر سپرده می‌شود و در تنظیمات قابل تغییر است.';
  }

  @override
  String get completeSubtasksAll => 'همه انجام شد';

  @override
  String get completeSubtasksOnlyThis => 'فقط همین کار';

  @override
  String get groupCompleted => 'انجام‌شده';

  @override
  String get groupNextDays => '۷ روز آینده';

  @override
  String get groupLater => 'بعدتر';

  @override
  String get smartAll => 'همه';

  @override
  String get smartWontDo => 'کنارگذاشته‌ها';

  @override
  String get smartTrash => 'زباله‌دان';

  @override
  String get sortBy => 'مرتب‌سازی';

  @override
  String get sortManual => 'ترتیب دلخواه';

  @override
  String get sortDueDate => 'تاریخ';

  @override
  String get sortPriority => 'اولویت';

  @override
  String get sortTitle => 'نام';

  @override
  String get sortCreated => 'تاریخ افزودن';

  @override
  String get groupBy => 'گروه‌بندی';

  @override
  String get groupNone => 'هیچ';

  @override
  String get groupSection => 'بخش';

  @override
  String get groupTag => 'برچسب';

  @override
  String get groupList => 'فهرست';

  @override
  String get showCompleted => 'نمایش انجام‌شده‌ها';

  @override
  String get viewOptions => 'گزینه‌های نمایش';

  @override
  String get newList => 'فهرست تازه';

  @override
  String get editList => 'ویرایش فهرست';

  @override
  String get listNameHint => 'نام فهرست';

  @override
  String get newFolder => 'پوشهٔ تازه';

  @override
  String get folderNameHint => 'نام پوشه';

  @override
  String get fieldFolder => 'پوشه';

  @override
  String get noFolder => 'بدون پوشه';

  @override
  String get newSection => 'افزودن بخش';

  @override
  String get sectionNameHint => 'نام بخش';

  @override
  String get newTag => 'برچسب تازه';

  @override
  String get editTag => 'ویرایش برچسب';

  @override
  String get tagNameHint => 'نام برچسب';

  @override
  String get fieldColor => 'رنگ';

  @override
  String get fieldIcon => 'نماد';

  @override
  String get noIcon => 'بدون نماد';

  @override
  String get archivedLists => 'بایگانی';

  @override
  String copyOfName(String name) {
    return '$name (رونوشت)';
  }

  @override
  String deleteListTitle(String name) {
    return '«$name» حذف شود؟';
  }

  @override
  String get deleteListBody =>
      'کارهای آن به زباله‌دان می‌روند و ۳۰ روز آنجا می‌مانند.';

  @override
  String get listDeleted => 'فهرست حذف شد';

  @override
  String get deleteFolderBody =>
      'فهرست‌های داخل آن باقی می‌مانند و فقط از پوشه بیرون می‌آیند.';

  @override
  String get deleteSectionBody => 'کارهای آن بدون بخش در همین فهرست می‌مانند.';

  @override
  String get deleteTagBody =>
      'برچسب از همهٔ کارها برداشته می‌شود. خود کارها می‌مانند.';

  @override
  String get emptyTrashTitle => 'زباله‌دان خالی شود؟';

  @override
  String emptyTrashBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کار برای همیشه حذف می‌شود.',
    );
    return '$_temp0 این کار قابل بازگشت نیست.';
  }

  @override
  String get deleteForeverBody => 'این کار قابل بازگشت نیست.';

  @override
  String get trashInfo => 'کارهای حذف‌شده ۳۰ روز اینجا می‌مانند.';

  @override
  String get emptyList => 'هنوز کاری اینجا نیست.';

  @override
  String get emptyTrash => 'زباله‌دان خالی است.';

  @override
  String get emptyCompleted => 'هنوز کاری انجام نشده است.';

  @override
  String get emptyWontDo => 'چیزی اینجا نیست.';

  @override
  String get emptyTag => 'کاری با این برچسب نیست.';

  @override
  String get emptyAll => 'کار بازی نمانده است.';

  @override
  String get emptyNoLists =>
      'برای هر چه می‌خواهید کنار هم بماند یک فهرست بسازید.';

  @override
  String get emptyNoTags => 'در نام کار # بنویسید تا برچسب بخورد.';

  @override
  String get quickThisWeekend => 'آخر این هفته';

  @override
  String get quickNextWeek => 'هفتهٔ آینده';

  @override
  String get pickDate => 'انتخاب تاریخ';

  @override
  String createTagNamed(String name) {
    return 'ساختن برچسب «$name»';
  }

  @override
  String get listNotFound => 'این فهرست دیگر وجود ندارد.';

  @override
  String get fieldTime => 'ساعت';

  @override
  String get noTime => 'بدون ساعت';

  @override
  String get fieldDuration => 'مدت';

  @override
  String get noDuration => 'بدون مدت';

  @override
  String get fieldRepeat => 'تکرار';

  @override
  String get fieldReminder => 'یادآور';

  @override
  String get fieldDeadline => 'مهلت';

  @override
  String get actionClear => 'پاک کردن';

  @override
  String get previousMonth => 'ماه قبل';

  @override
  String get nextMonth => 'ماه بعد';

  @override
  String get goToToday => 'رفتن به امروز';

  @override
  String switchCalendarTo(String calendar) {
    return 'نمایش تقویم $calendar';
  }

  @override
  String get repeatNone => 'بدون تکرار';

  @override
  String get repeatEveryDay => 'هر روز';

  @override
  String repeatEveryNDays(int count) {
    return 'هر $count روز';
  }

  @override
  String get repeatEveryWeek => 'هر هفته';

  @override
  String repeatEveryNWeeks(int count) {
    return 'هر $count هفته';
  }

  @override
  String get repeatEveryMonth => 'هر ماه';

  @override
  String repeatEveryNMonths(int count) {
    return 'هر $count ماه';
  }

  @override
  String get repeatEveryYear => 'هر سال';

  @override
  String repeatEveryNYears(int count) {
    return 'هر $count سال';
  }

  @override
  String get repeatWorkdays => 'روزهای کاری';

  @override
  String repeatOnDays(String every, String days) {
    return '$every، $days';
  }

  @override
  String repeatOnDayOfMonth(String every, int day) {
    return '$every، روز $day';
  }

  @override
  String repeatOnLastDay(String every) {
    return '$every، روز آخر ماه';
  }

  @override
  String repeatOnNthWeekday(String every, String nth, String weekday) {
    String _temp0 = intl.Intl.selectLogic(nth, {
      'n1': 'اولین',
      'n2': 'دومین',
      'n3': 'سومین',
      'n4': 'چهارمین',
      'other': 'آخرین',
    });
    return '$every، $_temp0 $weekday';
  }

  @override
  String repeatOnDate(String every, String date) {
    return '$every، $date';
  }

  @override
  String repeatAfterCompletion(String rule) {
    return '$rule، پس از انجام';
  }

  @override
  String repeatUntil(String rule, String date) {
    return '$rule، تا $date';
  }

  @override
  String repeatTimes(String rule, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بار',
    );
    return '$rule، $_temp0';
  }

  @override
  String pasteManyTitle(int count) {
    return '$count کار افزوده شود؟';
  }

  @override
  String pasteManyBody(int count) {
    return 'متنی که چسباندید $count خط دارد.';
  }

  @override
  String pasteManyAll(int count) {
    return 'افزودن $count کار';
  }

  @override
  String get pasteManyOne => 'یک کار بماند';

  @override
  String recognisedHint(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'day': 'تاریخ',
      'clock': 'ساعت',
      'recurrence': 'تکرار',
      'length': 'مدت',
      'priority': 'اولویت',
      'tag': 'برچسب',
      'other': 'فهرست',
    });
    return 'به‌عنوان $_temp0 شناخته شد. برای ماندن به‌صورت متن، لمس کنید.';
  }

  @override
  String dayArcCount(int done, int total) {
    return '$done از $total';
  }

  @override
  String dayArcSemantics(int done, int total) {
    return '$done از $total کار امروز انجام شده';
  }

  @override
  String get dayDone => 'روز تمام شد.';

  @override
  String get rescheduleAll => 'انتقال همه به امروز';

  @override
  String movedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کار به امروز منتقل شد',
      one: 'به امروز منتقل شد',
    );
    return '$_temp0';
  }

  @override
  String get todaySummaryTitle => 'امروز تا اینجا';

  @override
  String todaySummaryBody(int done, int left) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done کار انجام شده',
    );
    return '$_temp0، $left کار مانده.';
  }

  @override
  String get emptyUpcomingDay => 'برنامه‌ای نیست';

  @override
  String get addToDay => 'افزودن به این روز';

  @override
  String get actionSkipOccurrence => 'رد کردن این نوبت';

  @override
  String occurrenceSkipped(String date) {
    return 'این نوبت رد شد. نوبت بعد: $date';
  }

  @override
  String get previousWeek => 'هفتهٔ قبل';

  @override
  String get nextWeek => 'هفتهٔ بعد';

  @override
  String get notificationChannelReminders => 'یادآوری‌ها';

  @override
  String get notificationChannelSummary => 'خلاصهٔ روزانه';

  @override
  String get actionSnooze => 'تعویق';

  @override
  String reminderWhen(String day, String clock) {
    return '$day، $clock';
  }

  @override
  String get summaryTitle => 'برنامهٔ امروز';

  @override
  String summaryToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کار برای امروز',
      zero: 'برای امروز کاری نیست',
    );
    return '$_temp0';
  }

  @override
  String summaryOverdue(int count) {
    return '$count عقب‌افتاده';
  }

  @override
  String get testNotificationTitle => 'اعلان آزمایشی';

  @override
  String get testNotificationBody => 'یادآوری‌ها این‌طور نشان داده می‌شوند.';

  @override
  String get fieldReminders => 'یادآوری‌ها';

  @override
  String get reminderNone => 'هیچ';

  @override
  String get reminderAtTime => 'سر وقت';

  @override
  String reminderBefore(String length) {
    return '$length قبل';
  }

  @override
  String reminderDaysBefore(int count) {
    return '$count روز قبل';
  }

  @override
  String get reminderSpecificTime => 'در زمانی مشخص…';

  @override
  String get reminderLimit => 'حداکثر پنج یادآوری.';

  @override
  String get notificationPermissionTitle => 'اجازهٔ نمایش اعلان؟';

  @override
  String get notificationPermissionBody =>
      'یادآوری‌ها به‌صورت اعلان به شما می‌رسند و چیز دیگری فرستاده نمی‌شود.';

  @override
  String get actionAllow => 'اجازه می‌دهم';

  @override
  String get actionNotNow => 'حالا نه';

  @override
  String get snoozeTitle => 'دوباره یادآوری کن';

  @override
  String snoozeIn(String length) {
    return '$length دیگر';
  }

  @override
  String get snoozeThisEvening => 'امروز عصر';

  @override
  String get snoozeTomorrowMorning => 'فردا صبح';

  @override
  String get snoozePickTime => 'انتخاب زمان…';

  @override
  String snoozedUntil(String when) {
    return 'تا $when به تعویق افتاد.';
  }

  @override
  String get settingsNotifications => 'اعلان‌ها';

  @override
  String get settingsDefaultReminder => 'یادآوری پیش‌فرض';

  @override
  String get settingsDailySummary => 'خلاصهٔ روزانه';

  @override
  String get settingsDailySummaryTime => 'ساعت خلاصه';

  @override
  String get settingsAllDayReminderTime => 'ساعت یادآوری کارهای بدون ساعت';

  @override
  String get settingsSnoozeLength => 'مدت تعویق';

  @override
  String get settingsRemindersTrouble => 'یادآوری‌ها نمی‌رسند؟';

  @override
  String get troubleSendTest => 'فرستادن اعلان آزمایشی';

  @override
  String get troubleAllowed => 'مجاز';

  @override
  String get troubleBlocked => 'مسدود';

  @override
  String get troubleExactAlarms => 'زنگ دقیق';

  @override
  String get troubleExactDenied =>
      'مجاز نیست؛ ممکن است یادآوری‌ها چند دقیقه دیرتر برسند.';

  @override
  String get troubleAllowExact => 'اجازهٔ زنگ دقیق';

  @override
  String get troubleBattery =>
      'بعضی گوشی‌ها برای صرفه‌جویی در باتری، برنامه‌ها را در پس‌زمینه متوقف می‌کنند. اگر یادآوری‌ها دیر می‌رسند یا نمی‌رسند، در تنظیمات سیستم مصرف باتری این برنامه را روی «بدون محدودیت» بگذارید.';

  @override
  String get troubleOpenSystem => 'باز کردن تنظیمات اعلان سیستم';

  @override
  String get troubleWindowsButtons =>
      'یادآوری‌ها به ویندوز سپرده می‌شوند، پس حتی وقتی برنامه بسته است سر وقت نمایش داده می‌شوند. دکمه‌های «انجام شد» و «تعویق» تا وقتی برنامه در حال اجراست کار می‌کنند، حتی وقتی در سینی سیستم است.';
}
