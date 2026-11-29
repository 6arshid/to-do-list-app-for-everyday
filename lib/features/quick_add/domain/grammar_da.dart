import '../../../core/l10n/calendar/calendar_system.dart';
import '../../tasks/domain/recurrence.dart';
import 'grammar.dart';
import 'parsed_task.dart';

/// Danish recognition rules. `kl.` times are always read on the 24-hour
/// clock, dates are day before month, and `uge 50` is an ISO week.
class DanishGrammar extends Grammar {
  DanishGrammar();

  @override
  String get code => 'da';

  @override
  bool get bareHourIsAfternoon => false;

  static const weekdays = <String, int>{
    'mandag': 1, 'man': 1,
    'tirsdag': 2, 'tirs': 2, 'tir': 2,
    'onsdag': 3, 'ons': 3,
    'torsdag': 4, 'tors': 4, 'tor': 4,
    'fredag': 5, 'fre': 5,
    'lørdag': 6, 'lør': 6,
    'søndag': 7, 'søn': 7,
  };

  static const months = <String, int>{
    'januar': 1, 'jan': 1,
    'februar': 2, 'feb': 2,
    'marts': 3, 'mar': 3,
    'april': 4, 'apr': 4,
    'maj': 5,
    'juni': 6, 'jun': 6,
    'juli': 7, 'jul': 7,
    'august': 8, 'aug': 8,
    'september': 9, 'sep': 9, 'sept': 9,
    'oktober': 10, 'okt': 10,
    'november': 11, 'nov': 11,
    'december': 12, 'dec': 12,
  };

  static const numbers = <String, int>{
    'en': 1, 'et': 1, 'to': 2, 'tre': 3, 'fire': 4, 'fem': 5, 'seks': 6,
    'syv': 7, 'otte': 8, 'ni': 9, 'ti': 10, 'elleve': 11, 'tolv': 12,
  };

  static const units = <String, OffsetUnit>{
    'minut': OffsetUnit.minutes, 'minutter': OffsetUnit.minutes,
    'min': OffsetUnit.minutes,
    'time': OffsetUnit.hours, 'timer': OffsetUnit.hours,
    'dag': OffsetUnit.days, 'dage': OffsetUnit.days,
    'uge': OffsetUnit.weeks, 'uger': OffsetUnit.weeks,
    'måned': OffsetUnit.months, 'måneder': OffsetUnit.months,
    'år': OffsetUnit.years,
  };

  static const parts = <String, PartOfDay>{
    'morgen': PartOfDay.morning, 'morgenen': PartOfDay.morning,
    'formiddag': PartOfDay.morning, 'formiddagen': PartOfDay.morning,
    'eftermiddag': PartOfDay.afternoon, 'eftermiddagen': PartOfDay.afternoon,
    'aften': PartOfDay.evening, 'aftenen': PartOfDay.evening,
    'nat': PartOfDay.night, 'natten': PartOfDay.night,
  };

  static const ordinalWords = <String, int>{
    'første': 1, 'anden': 2, 'tredje': 3, 'fjerde': 4, 'sidste': -1,
  };

  static final _wd = alternation(weekdays.keys);
  static final _mo = alternation(months.keys);
  static final _num = '\\d{1,3}|${alternation(numbers.keys)}';
  static final _unit = alternation(units.keys);
  static final _part = alternation(parts.keys);
  static final _ordWord = alternation(ordinalWords.keys);

  static int? _n(String? text) =>
      text == null ? null : (int.tryParse(text) ?? lookup(numbers, text));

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
    // den 15. hver måned · d. 1. i hver måned
    GrammarRule(
      SpanKind.recurrence,
      _p('(?:den\\s+|d\\.\\s*)?(\\d{1,2})\\.?\\s+(?:i\\s+)?hver(!)?\\s+måned'
          '|hver(!)?\\s+måned\\s+(?:den\\s+|d\\.\\s*)(\\d{1,2})\\.?'),
      (m) {
        final day = int.parse(m.group(1) ?? m.group(4)!);
        if (day < 1 || day > 31) return null;
        return RecurrenceFact(
          frequency: Frequency.monthly,
          monthDay: day,
          fromCompletion: m.group(2) != null || m.group(3) != null,
        );
      },
    ),
    // hver første mandag · hver sidste fredag i måneden
    GrammarRule(
      SpanKind.recurrence,
      _p('hver\\s+($_ordWord)\\s+($_wd)(\\s+i\\s+måneden)?'),
      (m) {
        // "hver anden tirsdag" is every other Tuesday; only with
        // "i måneden" is it the second Tuesday of the month.
        if (m.group(1) == 'anden' && m.group(3) == null) return null;
        return RecurrenceFact(
          frequency: Frequency.monthly,
          nth: lookup(ordinalWords, m.group(1)),
          nthWeekday: lookup(weekdays, m.group(2)),
        );
      },
    ),
    // hvert år den 5. januar
    GrammarRule(
      SpanKind.recurrence,
      _p('(?:hvert\\s+år|årligt)\\s+(?:den\\s+|d\\.\\s*)?(\\d{1,2})\\.?\\s*($_mo)\\.?'),
      (m) {
        final day = int.parse(m.group(1)!);
        final month = lookup(months, m.group(2));
        if (month == null || day < 1 || day > 31) return null;
        return RecurrenceFact(
          frequency: Frequency.yearly,
          month: month,
          monthDay: day,
          monthCalendar: CalendarKind.gregorian,
        );
      },
    ),
    // hver anden uge · hver! 3. dag · hver 2. uge · hvert andet år
    GrammarRule(
      SpanKind.recurrence,
      _p('hver[t]?(!)?\\s+(anden|andet|\\d{1,3}\\.?|${alternation(numbers.keys)})\\s+($_unit)'),
      (m) {
        final raw = m.group(2)!;
        final interval = raw.startsWith('and')
            ? 2
            : _n(raw.replaceAll('.', ''));
        final frequency = _freq(lookup(units, m.group(3)));
        if (interval == null || interval < 1 || frequency == null) return null;
        return RecurrenceFact(
          frequency: frequency,
          interval: interval,
          fromCompletion: m.group(1) != null,
        );
      },
    ),
    // hverdage · alle hverdage · hver hverdag
    GrammarRule(
      SpanKind.recurrence,
      _p('(?:alle\\s+|på\\s+)?hverdage|hver(!)?\\s+hverdag'),
      (m) => RecurrenceFact(
        frequency: Frequency.weekly,
        workdays: true,
        fromCompletion: m.group(1) != null,
      ),
    ),
    // hver mandag og onsdag · hver anden tirsdag
    GrammarRule(
      SpanKind.recurrence,
      _p('hver(!)?\\s+(anden\\s+)?((?:$_wd)(?:\\s*(?:,|og)\\s*(?:$_wd))*)'),
      (m) {
        final days = RegExp(_wd, unicode: true)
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
    // hver dag · hver uge · hver måned · hvert år · dagligt · ugentligt …
    GrammarRule(
      SpanKind.recurrence,
      _p('hver[t]?(!)?\\s+(dag|uge|måned|år)|(dagligt?|ugentligt?|månedligt?|årligt?)'),
      (m) {
        final word = foldText(m.group(2) ?? m.group(3)!);
        final Frequency frequency;
        if (word.startsWith('dag')) {
          frequency = Frequency.daily;
        } else if (word.startsWith('uge')) {
          frequency = Frequency.weekly;
        } else if (word.startsWith(_p('måned'))) {
          frequency = Frequency.monthly;
        } else {
          frequency = Frequency.yearly;
        }
        return RecurrenceFact(
            frequency: frequency, fromCompletion: m.group(1) != null);
      },
    ),

    // --------------------------------------------------------- duration
    // i 45 min · i 2 timer · i 1,5 time · i en halv time
    GrammarRule(
      SpanKind.duration,
      _p('i\\s+(\\d{1,3}(?:[.,]\\d)?|en\\s+halv|en|to|tre|fire)\\s*(min|minutter|minut|timer|time|t)'),
      (m) {
        final raw = m.group(1)!;
        final hours = m.group(2)!.startsWith('t');
        final double amount;
        if (raw.contains('halv')) {
          amount = 0.5;
        } else {
          final parsed =
              double.tryParse(raw.replaceAll(',', '.')) ?? _n(raw)?.toDouble();
          if (parsed == null) return null;
          amount = parsed;
        }
        final minutes = (hours ? amount * 60 : amount).round();
        return minutes < 1 ? null : DurationFact(minutes);
      },
    ),

    // ------------------------------------------------------------ dates
    GrammarRule(
      SpanKind.date,
      '(?:den\\s+|d\\.\\s*)?(\\d{4})-(\\d{1,2})-(\\d{1,2})',
      (m) => IsoDateFact(int.parse(m.group(1)!), int.parse(m.group(2)!),
          int.parse(m.group(3)!)),
    ),
    // 5. jan · 5. januar · den 5. januar 2027
    GrammarRule(
      SpanKind.date,
      _p('(?:den\\s+|d\\.\\s*)?(\\d{1,2})\\.?\\s*($_mo)\\.?(?:\\s+(\\d{4}))?'),
      (m) => DayMonthFact(
        int.parse(m.group(1)!),
        lookup(months, m.group(2))!,
        CalendarKind.gregorian,
        year: int.tryParse(m.group(3) ?? ''),
      ),
    ),
    // d. 5/1 · 5/1 · 5/1-2027 · 5.1.2027
    GrammarRule(
      SpanKind.date,
      _p('(?:den\\s+|d\\.\\s*)?(\\d{1,2})/(\\d{1,2})(?:[-/ ](\\d{4}))?'
          '|(?:den\\s+|d\\.\\s*)?(\\d{1,2})\\.(\\d{1,2})\\.(\\d{4})'),
      (m) => NumericDateFact(
        int.parse(m.group(1) ?? m.group(4)!),
        int.parse(m.group(2) ?? m.group(5)!),
        year: int.tryParse(m.group(3) ?? m.group(6) ?? ''),
        dayFirst: true,
      ),
    ),
    // om 3 dage · om 2 uger · om en time
    GrammarRule(
      SpanKind.date,
      _p('om\\s+($_num)\\s+($_unit)'),
      (m) {
        final amount = _n(m.group(1));
        final unit = lookup(units, m.group(2));
        if (amount == null || unit == null) return null;
        return OffsetFact(amount, unit);
      },
    ),
    GrammarRule(SpanKind.date, _p('(?:i\\s+)?næste\\s+uge'),
        (m) => const NextWeekFact()),
    GrammarRule(SpanKind.date, _p('(?:i\\s+)?næste\\s+måned'),
        (m) => const NextMonthFact()),
    GrammarRule(SpanKind.date, _p('(?:i\\s+|til\\s+)?weekenden'),
        (m) => const WeekendFact()),
    GrammarRule(
      SpanKind.date,
      _p('(?:i\\s+)?uge\\s+(\\d{1,2})'),
      (m) {
        final week = int.parse(m.group(1)!);
        return week < 1 || week > 53 ? null : IsoWeekFact(week);
      },
    ),
    // i dag · i morgen · i overmorgen · i aften · i nat
    GrammarRule(
      SpanKind.date,
      _p('i\\s*(dag|morgen|overmorgen|aften|nat)'),
      (m) => switch (m.group(1)!) {
        'dag' => const RelativeDayFact(0),
        'morgen' => const RelativeDayFact(1),
        'overmorgen' => const RelativeDayFact(2),
        _ => const RelativeDayFact(0, evening: true),
      },
    ),
    // man · mandag · på mandag · næste mandag
    GrammarRule(
      SpanKind.date,
      _p('(?:på\\s+)?(næste\\s+)?($_wd)\\.?'),
      (m) => WeekdayFact(lookup(weekdays, m.group(2))!,
          next: m.group(1) != null),
    ),

    // ------------------------------------------------------------ times
    // kl. 17 · kl 17.30 · klokken 9
    GrammarRule(
      SpanKind.time,
      _p('(?:kl\\.?|klokken)\\s*(\\d{1,2})(?:[.:](\\d{2}))?'),
      (m) {
        final hour = int.parse(m.group(1)!);
        final minute = int.tryParse(m.group(2) ?? '') ?? 0;
        if (hour > 23 || minute > 59) return null;
        return TimeFact(hour, minute, twentyFour: true);
      },
    ),
    // 17:30
    GrammarRule(
      SpanKind.time,
      '(\\d{1,2}):(\\d{2})',
      (m) {
        final hour = int.parse(m.group(1)!);
        final minute = int.parse(m.group(2)!);
        if (hour > 23 || minute > 59) return null;
        return TimeFact(hour, minute, twentyFour: true);
      },
    ),
    GrammarRule(SpanKind.time, _p('(?:ved\\s+)?middag(?:stid)?'),
        (m) => const PartOfDayFact(PartOfDay.noon)),
    GrammarRule(
        SpanKind.time, _p('(?:ved\\s+)?midnat'), (m) => const MidnightFact()),
    // morgen · om morgenen · formiddag · eftermiddag · aften
    GrammarRule(
      SpanKind.time,
      _p('(?:om\\s+|i\\s+)?($_part)'),
      (m) => PartOfDayFact(lookup(parts, m.group(1))!),
    ),
  ];
}
