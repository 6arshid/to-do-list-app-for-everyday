import '../../../core/l10n/calendar/calendar_system.dart';
import '../../tasks/domain/recurrence.dart';
import 'grammar.dart';
import 'parsed_task.dart';

/// Persian recognition rules. The text is folded before matching (Latin
/// digits, Persian forms of ی and ک, آ as ا), and every pattern accepts a
/// zero-width non-joiner, a space, or neither between the parts of a word:
/// پس‌فردا, پس فردا and پسفردا all read the same.
class PersianGrammar extends Grammar {
  PersianGrammar();

  @override
  String get code => 'fa';

  /// Optional joiner between the parts of a compound: ZWNJ, space or none.
  static const _z = '[\\u200c\\s]?';

  /// Optional ezafe after a word ending in ه: هفته‌ی بعد, هفتهٔ بعد.
  static const _ezafe = '(?:\\u0654|[\\u200c\\s]?ی)?';

  /// Removes joiners so compound words can be looked up in one form.
  static String _tight(String text) =>
      foldText(text).replaceAll(RegExp('[\\u200c\\u0654\\s]'), '');

  static final _weekdays = folded(<String, int>{
    'شنبه': 6,
    'یکشنبه': 7,
    'دوشنبه': 1,
    'سهشنبه': 2,
    'چهارشنبه': 3,
    'پنجشنبه': 4,
    'جمعه': 5,
    'آدینه': 5,
  });

  static final _wd =
      foldPattern('(?:(?:یک|دو|سه|چهار|پنج)$_z)?شنبه|جمعه|آدینه');

  static int? _weekday(String? text) =>
      text == null ? null : _weekdays[_tight(text)];

  static final _jalaliMonths = folded(<String, int>{
    'فروردین': 1, 'اردیبهشت': 2, 'خرداد': 3, 'تیر': 4, 'مرداد': 5,
    'امرداد': 5, 'شهریور': 6, 'مهر': 7, 'آبان': 8, 'آذر': 9, 'دی': 10,
    'بهمن': 11, 'اسفند': 12,
  });

  static final _gregorianMonths = folded(<String, int>{
    'ژانویه': 1, 'فوریه': 2, 'مارس': 3, 'آوریل': 4, 'مه': 5, 'می': 5,
    'ژوئن': 6, 'جون': 6, 'ژوئیه': 7, 'جولای': 7, 'اوت': 8, 'آگوست': 8,
    'سپتامبر': 9, 'اکتبر': 10, 'نوامبر': 11, 'دسامبر': 12,
  });

  static final _jm = alternation(_jalaliMonths.keys);
  static final _gm = alternation(_gregorianMonths.keys);

  static final _numbers = folded(<String, int>{
    'یک': 1, 'یه': 1, 'دو': 2, 'سه': 3, 'چهار': 4, 'پنج': 5, 'شش': 6,
    'شیش': 6, 'هفت': 7, 'هشت': 8, 'نه': 9, 'ده': 10, 'یازده': 11,
    'دوازده': 12, 'پانزده': 15, 'بیست': 20, 'سی': 30,
  });

  static final _num = '\\d{1,4}|${alternation(_numbers.keys)}';

  static int? _n(String? text) =>
      text == null ? null : (int.tryParse(text) ?? _numbers[_tight(text)]);

  /// Ordinal words for days of the month: اول … سی‌ویکم.
  static final _ordinals = () {
    const units = ['یکم', 'دوم', 'سوم', 'چهارم', 'پنجم', 'ششم', 'هفتم', 'هشتم', 'نهم'];
    final table = <String, int>{
      'اول': 1,
      for (var i = 0; i < 9; i++) units[i]: i + 1,
      'دهم': 10, 'یازدهم': 11, 'دوازدهم': 12, 'سیزدهم': 13, 'چهاردهم': 14,
      'پانزدهم': 15, 'شانزدهم': 16, 'هفدهم': 17, 'هجدهم': 18, 'هیجدهم': 18,
      'نوزدهم': 19, 'بیستم': 20, 'سیام': 30, 'سیم': 30,
      for (var i = 0; i < 9; i++) 'بیستو${units[i]}': 21 + i,
      'سیویکم': 31,
    };
    return folded(table);
  }();

  static final _ord = foldPattern(
      '(?:بیست|سی)$_zو$_z(?:یکم|دوم|سوم|چهارم|پنجم|ششم|هفتم|هشتم|نهم)'
      '|سی$_z(?:ام|م)|بیستم|نوزدهم|هجدهم|هیجدهم|هفدهم|شانزدهم|پانزدهم'
      '|چهاردهم|سیزدهم|دوازدهم|یازدهم|دهم|نهم|هشتم|هفتم|ششم|پنجم|چهارم'
      '|سوم|دوم|یکم|اول');

  /// A day of the month: digits (optionally with an ordinal ending) or an
  /// ordinal word.
  static final _day = '(\\d{1,2})$_z(?:${foldPattern('ام|م')})?|($_ord)';

  static int? _dayOf(String? digits, String? word) {
    if (digits != null) return int.tryParse(digits);
    if (word != null) return _ordinals[_tight(word)];
    return null;
  }

  static final _units = folded(<String, OffsetUnit>{
    'دقیقه': OffsetUnit.minutes,
    'ساعت': OffsetUnit.hours,
    'روز': OffsetUnit.days,
    'هفته': OffsetUnit.weeks,
    'ماه': OffsetUnit.months,
    'سال': OffsetUnit.years,
  });

  static final _unit = alternation(_units.keys);

  static final _parts = folded(<String, PartOfDay>{
    'صبح': PartOfDay.morning,
    'بامداد': PartOfDay.morning,
    'ظهر': PartOfDay.noon,
    'بعدازظهر': PartOfDay.afternoon,
    'عصر': PartOfDay.evening,
    'غروب': PartOfDay.evening,
    'شب': PartOfDay.night,
  });

  static final _part =
      foldPattern('بعد$_zاز$_zظهر|صبح|بامداد|ظهر|عصر|غروب|شب');

  static PartOfDay? _partOf(String? text) =>
      text == null ? null : _parts[_tight(text)];

  static final _later = foldPattern('دیگر|دیگه|بعد|آینده');

  static Frequency? _freq(OffsetUnit? unit) => switch (unit) {
        OffsetUnit.days => Frequency.daily,
        OffsetUnit.weeks => Frequency.weekly,
        OffsetUnit.months => Frequency.monthly,
        OffsetUnit.years => Frequency.yearly,
        _ => null,
      };

  static String _p(String pattern) => foldPattern(pattern);

  @override
  late final List<GrammarRule> rules = [
    // ------------------------------------------------------- recurrence
    // پانزدهم هر ماه · ۱۵ هر ماه · اول هر ماه · روز ۵ هر ماه
    GrammarRule(
      SpanKind.recurrence,
      _p('(?:روز\\s+)?(?:$_day)\\s*هر(!)?\\s*ماه'),
      (m) {
        final day = _dayOf(m.group(1), m.group(2));
        if (day == null || day < 1 || day > 31) return null;
        return RecurrenceFact(
          frequency: Frequency.monthly,
          monthDay: day,
          fromCompletion: m.group(3) != null,
        );
      },
    ),
    // هر ماه روز ۱۵
    GrammarRule(
      SpanKind.recurrence,
      _p('هر(!)?\\s*ماه\\s+(?:روز\\s+)?(?:$_day)'),
      (m) {
        final day = _dayOf(m.group(2), m.group(3));
        if (day == null || day < 1 || day > 31) return null;
        return RecurrenceFact(
          frequency: Frequency.monthly,
          monthDay: day,
          fromCompletion: m.group(1) != null,
        );
      },
    ),
    // هر سال ۱۵ دی · ۱۵ دی هر سال
    GrammarRule(
      SpanKind.recurrence,
      _p('هر\\s*سال\\s+(?:$_day)\\s*($_jm|$_gm)'
          '|(?:$_day)\\s*($_jm|$_gm)\\s+هر\\s*سال'),
      (m) {
        final day = _dayOf(m.group(1) ?? m.group(4), m.group(2) ?? m.group(5));
        final name = foldText(m.group(3) ?? m.group(6)!);
        final jalali = _jalaliMonths[name];
        final month = jalali ?? _gregorianMonths[name];
        if (day == null || month == null || day < 1 || day > 31) return null;
        return RecurrenceFact(
          frequency: Frequency.yearly,
          month: month,
          monthDay: day,
          monthCalendar:
              jalali != null ? CalendarKind.jalali : CalendarKind.gregorian,
        );
      },
    ),
    // هر ۲ هفته · هر! ۳ روز · هر دو هفته یک‌بار
    GrammarRule(
      SpanKind.recurrence,
      _p('هر(!)?\\s*($_num)\\s*($_unit)(?:\\s*یک$_zبار)?'),
      (m) {
        final interval = _n(m.group(2));
        final frequency = _freq(_units[foldText(m.group(3)!)]);
        if (interval == null || interval < 1 || frequency == null) return null;
        return RecurrenceFact(
          frequency: frequency,
          interval: interval,
          fromCompletion: m.group(1) != null,
        );
      },
    ),
    // هر روز کاری · روزهای کاری
    GrammarRule(
      SpanKind.recurrence,
      _p('هر(!)?\\s*روز\\s*کاری|روز$_zهای\\s*کاری'),
      (m) => RecurrenceFact(
        frequency: Frequency.weekly,
        workdays: true,
        fromCompletion: m.group(1) != null,
      ),
    ),
    // هر شنبه · هر شنبه و دوشنبه · شنبه‌ها
    GrammarRule(
      SpanKind.recurrence,
      _p('هر(!)?\\s*((?:$_wd)(?:\\s*(?:و|،|,)\\s*(?:$_wd))*)'
          '|((?:$_wd)$_zها(?:\\s*(?:و|،|,)\\s*(?:$_wd)$_zها)*)'),
      (m) {
        final list = m.group(2) ?? m.group(3)!;
        final days = RegExp(_wd, unicode: true)
            .allMatches(list)
            .map((d) => _weekday(d.group(0)))
            .whereType<int>()
            .toSet();
        if (days.isEmpty) return null;
        return RecurrenceFact(
          frequency: Frequency.weekly,
          weekdays: days,
          fromCompletion: m.group(1) != null,
        );
      },
    ),
    // هر روز · هر هفته · هر ماه · هر سال · روزانه · هفتگی · ماهانه · سالانه
    GrammarRule(
      SpanKind.recurrence,
      _p('هر(!)?\\s*(روز|هفته|ماه|سال)|(روزانه|هفتگی|ماهانه|ماهیانه|سالانه|سالیانه)'),
      (m) {
        final word = foldText(m.group(2) ?? m.group(3)!);
        final Frequency frequency;
        if (word.startsWith(_p('روز'))) {
          frequency = Frequency.daily;
        } else if (word.startsWith(_p('هفت'))) {
          frequency = Frequency.weekly;
        } else if (word.startsWith(_p('ماه'))) {
          frequency = Frequency.monthly;
        } else {
          frequency = Frequency.yearly;
        }
        return RecurrenceFact(
            frequency: frequency, fromCompletion: m.group(1) != null);
      },
    ),

    // --------------------------------------------------------- duration
    // به مدت ۴۵ دقیقه · به مدت ۲ ساعت · به مدت نیم ساعت
    GrammarRule(
      SpanKind.duration,
      _p('(?:به\\s*مدت|برای\\s*مدت)\\s*($_num|نیم)\\s*(دقیقه|ساعت)(?:\\s*و\\s*(نیم|\\d{1,2}\\s*دقیقه))?'),
      (m) {
        final raw = foldText(m.group(1)!);
        final hours = foldText(m.group(2)!) == _p('ساعت');
        final double amount;
        if (raw == _p('نیم')) {
          amount = 0.5;
        } else {
          final parsed = _n(raw);
          if (parsed == null) return null;
          amount = parsed.toDouble();
        }
        var minutes = (hours ? amount * 60 : amount).round();
        final extra = m.group(3);
        if (hours && extra != null) {
          minutes += foldText(extra) == _p('نیم')
              ? 30
              : int.parse(RegExp('\\d+').firstMatch(extra)!.group(0)!);
        }
        return minutes < 1 ? null : DurationFact(minutes);
      },
    ),

    // ------------------------------------------------------------ dates
    // ۱۴۰۵/۱۰/۱۵ (the size of the year tells the calendar)
    GrammarRule(
      SpanKind.date,
      '(\\d{4})[/-](\\d{1,2})[/-](\\d{1,2})',
      (m) {
        final year = int.parse(m.group(1)!);
        final month = int.parse(m.group(2)!);
        final day = int.parse(m.group(3)!);
        if (year >= 1700) return IsoDateFact(year, month, day);
        return DayMonthFact(day, month, CalendarKind.jalali, year: year);
      },
    ),
    // ۱۵ دی · ۱۵ دی ۱۴۰۵ · پانزدهم دی‌ماه
    GrammarRule(
      SpanKind.date,
      _p('(?:$_day)\\s*($_jm)(?:$_zماه)?(?:\\s+(\\d{4}))?'),
      (m) {
        final day = _dayOf(m.group(1), m.group(2));
        final month = _jalaliMonths[foldText(m.group(3)!)];
        if (day == null || month == null) return null;
        return DayMonthFact(day, month, CalendarKind.jalali,
            year: int.tryParse(m.group(4) ?? ''));
      },
    ),
    // ۵ ژانویه · ۵ ژانویه ۲۰۲۷
    GrammarRule(
      SpanKind.date,
      _p('(?:$_day)\\s*($_gm)(?:\\s+(\\d{4}))?'),
      (m) {
        final day = _dayOf(m.group(1), m.group(2));
        final month = _gregorianMonths[foldText(m.group(3)!)];
        if (day == null || month == null) return null;
        return DayMonthFact(day, month, CalendarKind.gregorian,
            year: int.tryParse(m.group(4) ?? ''));
      },
    ),
    // ۱۰/۱۵ (month/day in the user's calendar)
    GrammarRule(
      SpanKind.date,
      '(\\d{1,2})/(\\d{1,2})',
      (m) => NumericDateFact(int.parse(m.group(1)!), int.parse(m.group(2)!)),
    ),
    // ۳ روز دیگر · ۲ هفته دیگه · یک ساعت دیگر
    GrammarRule(
      SpanKind.date,
      _p('($_num)\\s*($_unit)\\s*(?:$_later)'),
      (m) {
        final amount = _n(m.group(1));
        final unit = _units[foldText(m.group(2)!)];
        if (amount == null || unit == null) return null;
        return OffsetFact(amount, unit);
      },
    ),
    // هفته بعد · هفتهٔ آینده · هفته‌ی دیگه
    GrammarRule(SpanKind.date, _p('هفته$_ezafe\\s*(?:$_later)'),
        (m) => const NextWeekFact()),
    GrammarRule(SpanKind.date, _p('ماه$_ezafe\\s*(?:$_later)'),
        (m) => const NextMonthFact()),
    GrammarRule(SpanKind.date, _p('آخر$_ezafe\\s*(?:این\\s*)?هفته'),
        (m) => const WeekendFact()),
    // شنبه · روز شنبه · شنبه‌ی بعد · شنبه آینده
    GrammarRule(
      SpanKind.date,
      _p('(?:روز\\s+)?($_wd)(?:$_ezafe\\s*($_later))?'),
      (m) {
        final weekday = _weekday(m.group(1));
        if (weekday == null) return null;
        return WeekdayFact(weekday, next: m.group(2) != null);
      },
    ),
    GrammarRule(
      SpanKind.date,
      _p('پس$_zفردا|پسین$_zفردا|فردا|امروز|امشب'),
      (m) {
        final word = _tight(m.group(0)!);
        if (word == _p('امروز')) return const RelativeDayFact(0);
        if (word == _p('امشب')) return const RelativeDayFact(0, evening: true);
        if (word == _p('فردا')) return const RelativeDayFact(1);
        return const RelativeDayFact(2);
      },
    ),

    // ------------------------------------------------------------ times
    // ساعت ۸ صبح · ساعت ۵ · ساعت ۱۷:۳۰ · ساعت ۸ و نیم
    GrammarRule(
      SpanKind.time,
      _p('(?:در\\s+|راس\\s+)?ساعت\\s*(\\d{1,2})(?:[:.٫](\\d{2}))?'
          '(?:\\s*و\\s*(نیم|ربع))?(?:\\s*($_part))?'),
      (m) => _time(m.group(1)!, m.group(2), m.group(3), m.group(4)),
    ),
    // ۱۷:۳۰ · ۸:۳۰ صبح
    GrammarRule(
      SpanKind.time,
      _p('(\\d{1,2}):(\\d{2})(?:\\s*($_part))?'),
      (m) => _time(m.group(1)!, m.group(2), null, m.group(3)),
    ),
    // ۸ صبح · ۵ عصر · ۹ و نیم شب
    GrammarRule(
      SpanKind.time,
      _p('(\\d{1,2})(?:\\s*و\\s*(نیم|ربع))?\\s*($_part)'),
      (m) => _time(m.group(1)!, null, m.group(2), m.group(3)),
    ),
    GrammarRule(SpanKind.time, _p('نیمه$_zشب'), (m) => const MidnightFact()),
    // صبح · ظهر · بعدازظهر · عصر · شب
    GrammarRule(
      SpanKind.time,
      _part,
      (m) {
        final part = _partOf(m.group(0));
        return part == null ? null : PartOfDayFact(part);
      },
    ),
  ];

  static Fact? _time(String hourText, String? minuteText, String? fraction,
      String? partText) {
    final hour = int.parse(hourText);
    var minute = int.tryParse(minuteText ?? '') ?? 0;
    if (fraction != null) {
      minute = foldText(fraction) == _p('نیم') ? 30 : 15;
    }
    if (hour > 23 || minute > 59) return null;
    final part = _partOf(partText);
    if (part == null) return TimeFact(hour, minute);
    if (hour > 12) return TimeFact(hour, minute, twentyFour: true);
    return TimeWithPartFact(hour, minute, part);
  }
}
