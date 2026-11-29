import '../../../core/l10n/calendar/calendar_system.dart';
import '../../tasks/domain/recurrence.dart';
import 'grammar.dart';
import 'parsed_task.dart';

/// English recognition rules.
class EnglishGrammar extends Grammar {
  EnglishGrammar();

  @override
  String get code => 'en';

  static const weekdays = <String, int>{
    'monday': 1, 'mon': 1,
    'tuesday': 2, 'tue': 2, 'tues': 2,
    'wednesday': 3, 'wed': 3, 'weds': 3,
    'thursday': 4, 'thu': 4, 'thur': 4, 'thurs': 4,
    'friday': 5, 'fri': 5,
    'saturday': 6, 'sat': 6,
    'sunday': 7, 'sun': 7,
  };

  static const months = <String, int>{
    'january': 1, 'jan': 1,
    'february': 2, 'feb': 2,
    'march': 3, 'mar': 3,
    'april': 4, 'apr': 4,
    'may': 5,
    'june': 6, 'jun': 6,
    'july': 7, 'jul': 7,
    'august': 8, 'aug': 8,
    'september': 9, 'sep': 9, 'sept': 9,
    'october': 10, 'oct': 10,
    'november': 11, 'nov': 11,
    'december': 12, 'dec': 12,
  };

  static const numbers = <String, int>{
    'a': 1, 'an': 1, 'one': 1, 'two': 2, 'three': 3, 'four': 4, 'five': 5,
    'six': 6, 'seven': 7, 'eight': 8, 'nine': 9, 'ten': 10, 'eleven': 11,
    'twelve': 12, 'other': 2, 'second': 2, 'couple of': 2,
  };

  static const ordinals = <String, int>{
    'first': 1, 'second': 2, 'third': 3, 'fourth': 4, 'last': -1,
    '1st': 1, '2nd': 2, '3rd': 3, '4th': 4,
  };

  static const units = <String, OffsetUnit>{
    'minute': OffsetUnit.minutes, 'minutes': OffsetUnit.minutes,
    'min': OffsetUnit.minutes, 'mins': OffsetUnit.minutes,
    'hour': OffsetUnit.hours, 'hours': OffsetUnit.hours,
    'hr': OffsetUnit.hours, 'hrs': OffsetUnit.hours,
    'day': OffsetUnit.days, 'days': OffsetUnit.days,
    'week': OffsetUnit.weeks, 'weeks': OffsetUnit.weeks,
    'month': OffsetUnit.months, 'months': OffsetUnit.months,
    'year': OffsetUnit.years, 'years': OffsetUnit.years,
  };

  static const parts = <String, PartOfDay>{
    'morning': PartOfDay.morning,
    'afternoon': PartOfDay.afternoon,
    'evening': PartOfDay.evening,
    'night': PartOfDay.night,
  };

  static final _wd = alternation(weekdays.keys);
  static final _mo = alternation(months.keys);
  static final _num = '\\d{1,3}|${alternation(numbers.keys)}';
  static final _ord = alternation(ordinals.keys);
  static final _unit = alternation(units.keys);

  static int? _n(String? text) =>
      text == null ? null : (int.tryParse(text) ?? lookup(numbers, text));

  static Frequency? _freq(OffsetUnit? unit) => switch (unit) {
        OffsetUnit.days => Frequency.daily,
        OffsetUnit.weeks => Frequency.weekly,
        OffsetUnit.months => Frequency.monthly,
        OffsetUnit.years => Frequency.yearly,
        _ => null,
      };

  static Meridiem? _meridiem(String? text) {
    if (text == null) return null;
    return text.startsWith('a') ? Meridiem.am : Meridiem.pm;
  }

  @override
  late final List<GrammarRule> rules = [
    // ------------------------------------------------------- recurrence
    // every month on the 15th · monthly on the 1st · every 15th
    GrammarRule(
      SpanKind.recurrence,
      '(?:every(!)?\\s+month|monthly)\\s+on\\s+(?:the\\s+)?(\\d{1,2})(?:st|nd|rd|th)?'
          '|every(!)?\\s+(\\d{1,2})(?:st|nd|rd|th)(?:\\s+of\\s+(?:the|every)\\s+month)?',
      (m) {
        final day = int.parse(m.group(2) ?? m.group(4)!);
        if (day < 1 || day > 31) return null;
        return RecurrenceFact(
          frequency: Frequency.monthly,
          monthDay: day,
          fromCompletion: m.group(1) != null || m.group(3) != null,
        );
      },
    ),
    // every last friday · every first monday of the month
    GrammarRule(
      SpanKind.recurrence,
      'every\\s+($_ord)\\s+($_wd)(?:\\s+of\\s+(?:the|every)\\s+month)?',
      (m) => RecurrenceFact(
        frequency: Frequency.monthly,
        nth: lookup(ordinals, m.group(1)),
        nthWeekday: lookup(weekdays, m.group(2)),
      ),
    ),
    // every last day of the month
    GrammarRule(
      SpanKind.recurrence,
      'every\\s+last\\s+day(?:\\s+of\\s+(?:the|every)\\s+month)?',
      (m) => const RecurrenceFact(frequency: Frequency.monthly, monthDay: -1),
    ),
    // every jan 5 · every 5 january · yearly on jan 5
    GrammarRule(
      SpanKind.recurrence,
      '(?:every(?:\\s+year)?|yearly|annually)(?:\\s+on)?\\s+'
          '(?:($_mo)\\s+(\\d{1,2})(?:st|nd|rd|th)?|(\\d{1,2})(?:st|nd|rd|th)?\\s+(?:of\\s+)?($_mo))',
      (m) {
        final month = lookup(months, m.group(1) ?? m.group(4));
        final day = int.parse(m.group(2) ?? m.group(3)!);
        if (month == null || day < 1 || day > 31) return null;
        return RecurrenceFact(
          frequency: Frequency.yearly,
          month: month,
          monthDay: day,
          monthCalendar: CalendarKind.gregorian,
        );
      },
    ),
    // every 2 weeks · every! 3 days · every other day
    GrammarRule(
      SpanKind.recurrence,
      'every(!)?\\s+($_num)\\s+(days?|weeks?|months?|years?)',
      (m) {
        final interval = _n(m.group(2));
        final frequency = _freq(lookup(units, m.group(3)));
        if (interval == null || interval < 1 || frequency == null) return null;
        return RecurrenceFact(
          frequency: frequency,
          interval: interval,
          fromCompletion: m.group(1) != null,
        );
      },
    ),
    // every weekday · weekdays
    GrammarRule(
      SpanKind.recurrence,
      'every(!)?\\s+(?:weekday|workday|working\\s+day)|(?:on\\s+)?weekdays',
      (m) => RecurrenceFact(
        frequency: Frequency.weekly,
        workdays: true,
        fromCompletion: m.group(1) != null,
      ),
    ),
    // every mon and wed · every other tuesday · every monday, friday
    GrammarRule(
      SpanKind.recurrence,
      'every(!)?\\s+(other\\s+)?((?:$_wd)(?:\\s*(?:,|and|&)\\s*(?:$_wd))*)',
      (m) {
        final days = RegExp(_wd)
            .allMatches(m.group(3)!)
            .map((d) => lookup(weekdays, d.group(0)))
            .whereType<int>()
            .toSet();
        if (days.isEmpty) return null;
        return RecurrenceFact(
          frequency: Frequency.weekly,
          interval: m.group(2) == null ? 1 : 2,
          weekdays: days,
          fromCompletion: m.group(1) != null,
        );
      },
    ),
    // every day · every week · daily · weekly · monthly · yearly
    GrammarRule(
      SpanKind.recurrence,
      'every(!)?\\s+(day|week|month|year)|(daily|weekly|monthly|yearly|annually)',
      (m) {
        final word = m.group(2) ?? m.group(3)!;
        final frequency = switch (word) {
          'day' || 'daily' => Frequency.daily,
          'week' || 'weekly' => Frequency.weekly,
          'month' || 'monthly' => Frequency.monthly,
          _ => Frequency.yearly,
        };
        return RecurrenceFact(
            frequency: frequency, fromCompletion: m.group(1) != null);
      },
    ),

    // --------------------------------------------------------- duration
    // for 45m · for 2h · for 1h30m · for 90 minutes · for 2 hours
    GrammarRule(
      SpanKind.duration,
      'for\\s+(\\d{1,3})\\s*(?:h|hr|hrs|hours?)\\s*(?:and\\s+)?(\\d{1,2})\\s*(?:m|min|mins|minutes?)?',
      (m) => DurationFact(int.parse(m.group(1)!) * 60 + int.parse(m.group(2)!)),
    ),
    GrammarRule(
      SpanKind.duration,
      'for\\s+(\\d{1,3}(?:\\.\\d)?|an?|one|two|three|four|half\\s+an)\\s*(m|min|mins|minutes?|h|hr|hrs|hours?)',
      (m) {
        final raw = m.group(1)!;
        final hours = m.group(2)!.startsWith('h');
        final double amount;
        if (raw.startsWith('half')) {
          amount = 0.5;
        } else {
          final parsed = double.tryParse(raw) ?? _n(raw)?.toDouble();
          if (parsed == null) return null;
          amount = parsed;
        }
        final minutes = (hours ? amount * 60 : amount).round();
        return minutes < 1 ? null : DurationFact(minutes);
      },
    ),

    // ------------------------------------------------------------ dates
    // 2026-12-05
    GrammarRule(
      SpanKind.date,
      '(?:on\\s+)?(\\d{4})-(\\d{1,2})-(\\d{1,2})',
      (m) => IsoDateFact(int.parse(m.group(1)!), int.parse(m.group(2)!),
          int.parse(m.group(3)!)),
    ),
    // 5 jan · 5th of january 2027
    GrammarRule(
      SpanKind.date,
      '(?:on\\s+)?(?:the\\s+)?(\\d{1,2})(?:st|nd|rd|th)?\\s+(?:of\\s+)?($_mo)(?:,?\\s+(\\d{4}))?',
      (m) => DayMonthFact(
        int.parse(m.group(1)!),
        lookup(months, m.group(2))!,
        CalendarKind.gregorian,
        year: _n(m.group(3)),
      ),
    ),
    // jan 5 · january 5th, 2027
    GrammarRule(
      SpanKind.date,
      '(?:on\\s+)?($_mo)\\s+(\\d{1,2})(?:st|nd|rd|th)?(?:,?\\s+(\\d{4}))?',
      (m) => DayMonthFact(
        int.parse(m.group(2)!),
        lookup(months, m.group(1))!,
        CalendarKind.gregorian,
        year: _n(m.group(3)),
      ),
    ),
    // 12/5 · 12/5/2026
    GrammarRule(
      SpanKind.date,
      '(?:on\\s+)?(\\d{1,2})/(\\d{1,2})(?:/(\\d{4}))?',
      (m) => NumericDateFact(int.parse(m.group(1)!), int.parse(m.group(2)!),
          year: _n(m.group(3))),
    ),
    // in 3 days · in 2 weeks · in an hour
    GrammarRule(
      SpanKind.date,
      'in\\s+($_num)\\s+($_unit)',
      (m) {
        final amount = _n(m.group(1));
        final unit = lookup(units, m.group(2));
        if (amount == null || unit == null) return null;
        return OffsetFact(amount, unit);
      },
    ),
    GrammarRule(SpanKind.date, 'next\\s+week', (m) => const NextWeekFact()),
    GrammarRule(SpanKind.date, 'next\\s+month', (m) => const NextMonthFact()),
    GrammarRule(SpanKind.date, '(?:this\\s+|at\\s+the\\s+)?weekend',
        (m) => const WeekendFact()),
    GrammarRule(
      SpanKind.date,
      '(?:in\\s+)?week\\s+(\\d{1,2})',
      (m) {
        final week = int.parse(m.group(1)!);
        return week < 1 || week > 53 ? null : IsoWeekFact(week);
      },
    ),
    // the day after tomorrow
    GrammarRule(SpanKind.date, '(?:the\\s+)?day\\s+after\\s+tomorrow',
        (m) => const RelativeDayFact(2)),
    // mon · on monday · next monday
    GrammarRule(
      SpanKind.date,
      '(?:on\\s+)?(next\\s+)?($_wd)',
      (m) => WeekdayFact(lookup(weekdays, m.group(2))!,
          next: m.group(1) != null),
    ),
    GrammarRule(
      SpanKind.date,
      'today|tod|tomorrow|tmrw|tmr|tonight',
      (m) => switch (m.group(0)!) {
        'today' || 'tod' => const RelativeDayFact(0),
        'tonight' => const RelativeDayFact(0, evening: true),
        _ => const RelativeDayFact(1),
      },
    ),

    // ------------------------------------------------------------ times
    // 5:30pm · at 17:00 · 5.30 pm (a dot only counts with am/pm or "at",
    // so "2.50" in a title stays a number)
    GrammarRule(
      SpanKind.time,
      '(?:at\\s+)?(\\d{1,2}):(\\d{2})\\s*(am|pm|a\\.m\\.|p\\.m\\.)?'
          '|(?:at\\s+)?(\\d{1,2})\\.(\\d{2})\\s*(am|pm|a\\.m\\.|p\\.m\\.)'
          '|at\\s+(\\d{1,2})\\.(\\d{2})',
      (m) {
        final hour = int.parse(m.group(1) ?? m.group(4) ?? m.group(7)!);
        final minute = int.parse(m.group(2) ?? m.group(5) ?? m.group(8)!);
        if (hour > 23 || minute > 59) return null;
        return TimeFact(hour, minute,
            meridiem: _meridiem(m.group(3) ?? m.group(6)));
      },
    ),
    // 5pm · at 5 am
    GrammarRule(
      SpanKind.time,
      '(?:at\\s+)?(\\d{1,2})\\s*(am|pm|a\\.m\\.|p\\.m\\.)',
      (m) {
        final hour = int.parse(m.group(1)!);
        if (hour < 1 || hour > 12) return null;
        return TimeFact(hour, 0, meridiem: _meridiem(m.group(2)));
      },
    ),
    // 8 in the morning · 7 in the evening
    GrammarRule(
      SpanKind.time,
      '(?:at\\s+)?(\\d{1,2})\\s+(?:in\\s+the|at)\\s+(morning|afternoon|evening|night)',
      (m) {
        final hour = int.parse(m.group(1)!);
        if (hour < 1 || hour > 12) return null;
        return TimeWithPartFact(hour, 0, lookup(parts, m.group(2))!);
      },
    ),
    // at 5 · 5 o'clock
    GrammarRule(
      SpanKind.time,
      "at\\s+(\\d{1,2})(?:\\s*o'?clock)?|(\\d{1,2})\\s*o'?clock",
      (m) {
        final hour = int.parse(m.group(1) ?? m.group(2)!);
        return hour > 23 ? null : TimeFact(hour, 0);
      },
    ),
    GrammarRule(SpanKind.time, '(?:at\\s+)?(?:noon|midday)',
        (m) => const PartOfDayFact(PartOfDay.noon)),
    GrammarRule(
        SpanKind.time, '(?:at\\s+)?midnight', (m) => const MidnightFact()),
    // morning · in the afternoon · this evening
    GrammarRule(
      SpanKind.time,
      '(?:in\\s+the\\s+|this\\s+|at\\s+)?(morning|afternoon|evening|night)',
      (m) => PartOfDayFact(lookup(parts, m.group(1))!),
    ),
  ];
}
