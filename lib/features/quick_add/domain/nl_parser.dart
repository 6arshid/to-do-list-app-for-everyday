import '../../../core/l10n/calendar/calendar_system.dart';
import '../../../core/text/normalise.dart';
import '../../../core/time/date_shortcuts.dart';
import '../../../core/time/day.dart';
import '../../tasks/domain/recurrence.dart';
import '../../tasks/domain/task.dart';
import 'grammar.dart';
import 'grammar_da.dart';
import 'grammar_en.dart';
import 'grammar_fa.dart';
import 'parsed_task.dart';

/// Reads a typed sentence into a scheduled task. One engine, one grammar
/// table per language: the app language is tried first, then English.
/// It is pure: the current time comes in through [ParseContext].
class NlParser {
  NlParser._(this._grammars);

  /// A parser for the app language [code] (`en`, `fa` or `da`), with English
  /// as the second grammar.
  factory NlParser.forLanguage(String code) {
    final primary = _grammar(code);
    return NlParser._([
      primary,
      if (primary.code != 'en') _grammar('en'),
    ]);
  }

  static final _cache = <String, Grammar>{};

  static Grammar _grammar(String code) => _cache.putIfAbsent(
      code,
      () => switch (code) {
            'fa' => PersianGrammar(),
            'da' => DanishGrammar(),
            _ => EnglishGrammar(),
          });

  final List<Grammar> _grammars;

  static final _tag = RegExp(r'(?<![\p{L}\p{N}_#])#([\p{L}\p{N}_\-‌]+)',
      unicode: true);
  static final _priority =
      RegExp(r'(?<![^\s])(?:!([1-3])|p([1-3]))(?![^\s])', unicode: true);

  ParsedTask parse(String text, ParseContext context) {
    final working = foldText(text);
    final state = _State(text, working, context);

    _symbols(state);
    for (final grammar in _grammars) {
      for (final rule in grammar.rules) {
        for (final match in rule.pattern.allMatches(working)) {
          if (!state.isFree(match.start, match.end)) continue;
          if (state.isIgnored(match.start, match.end)) continue;
          final fact = rule.build(match);
          if (fact == null) continue;
          if (!state.accept(fact, grammar)) continue;
          state.claim(match.start, match.end, rule.kind);
        }
      }
    }
    return state.resolve();
  }

  /// `#tag`, `@list` and `!1`/`p1`: the same in every language.
  void _symbols(_State state) {
    final working = state.working;
    final context = state.context;

    for (final match in _tag.allMatches(working)) {
      if (!state.isFree(match.start, match.end)) continue;
      if (state.isIgnored(match.start, match.end)) continue;
      final name = state.text
          .substring(match.start + 1, match.end)
          .replaceAll('‌', '‌')
          .trim();
      if (name.isEmpty) continue;
      state.tags.add(name);
      state.claim(match.start, match.end, SpanKind.tag);
    }

    // A list name may contain spaces, so the longest known name wins.
    final lists = [...context.listNames]
      ..sort((a, b) => b.length.compareTo(a.length));
    var at = working.indexOf('@');
    while (at >= 0 && state.listName == null) {
      final before = at == 0 ? ' ' : working[at - 1];
      if (before.trim().isEmpty) {
        final rest = normaliseForSearch(state.text.substring(at + 1));
        for (final name in lists) {
          final wanted = normaliseForSearch(name);
          if (wanted.isEmpty || !rest.startsWith(wanted)) continue;
          final end = _endOfName(state.text, at + 1, wanted);
          if (end == null) continue;
          if (!state.isFree(at, end) || state.isIgnored(at, end)) continue;
          state.listName = name;
          state.claim(at, end, SpanKind.list);
          break;
        }
      }
      at = working.indexOf('@', at + 1);
    }

    for (final match in _priority.allMatches(working)) {
      if (state.priority != null) break;
      if (!state.isFree(match.start, match.end)) continue;
      if (state.isIgnored(match.start, match.end)) continue;
      final level = int.parse(match.group(1) ?? match.group(2)!);
      state.priority = switch (level) {
        1 => Priority.high,
        2 => Priority.medium,
        _ => Priority.low,
      };
      state.claim(match.start, match.end, SpanKind.priority);
    }
  }

  /// Where a list name that normalises to [wanted] ends in [text], starting
  /// at [start]; null when the name is followed by more of a word.
  int? _endOfName(String text, int start, String wanted) {
    for (var end = start + 1; end <= text.length; end++) {
      final candidate = normaliseForSearch(text.substring(start, end));
      if (candidate == wanted) {
        final atEnd = end == text.length;
        if (atEnd || text[end].trim().isEmpty) return end;
      }
      if (candidate.length > wanted.length) return null;
    }
    return null;
  }
}

class _Claim {
  _Claim(this.start, this.end, this.kind);

  final int start;
  final int end;
  final SpanKind kind;
}

/// Collects facts while the rules run, then resolves them against the clock.
class _State {
  _State(this.text, this.working, this.context);

  final String text;
  final String working;
  final ParseContext context;

  final claims = <_Claim>[];
  final tags = <String>[];
  String? listName;
  Priority? priority;

  DateFact? date;
  TimeFact? time;
  TimeWithPartFact? timeWithPart;
  PartOfDayFact? part;
  bool midnight = false;
  RecurrenceFact? recurrence;
  DurationFact? duration;

  /// The grammar that supplied the time, which decides how a bare hour reads.
  Grammar? timeGrammar;

  bool isFree(int start, int end) {
    for (final claim in claims) {
      if (start < claim.end && end > claim.start) return false;
    }
    return true;
  }

  bool isIgnored(int start, int end) =>
      context.ignored.isNotEmpty &&
      context.ignored.contains(normaliseForSearch(text.substring(start, end)));

  void claim(int start, int end, SpanKind kind) =>
      claims.add(_Claim(start, end, kind));

  bool get _hasClockTime => time != null || timeWithPart != null || midnight;

  /// Takes [fact] if its slot is still empty. A second date or a second time
  /// in the same sentence is left in the title.
  bool accept(Fact fact, Grammar grammar) {
    switch (fact) {
      case DateFact():
        if (date != null) return false;
        date = fact;
      case TimeFact():
        if (_hasClockTime) return false;
        time = fact;
        timeGrammar = grammar;
      case TimeWithPartFact():
        if (_hasClockTime) return false;
        timeWithPart = fact;
      case MidnightFact():
        if (_hasClockTime) return false;
        midnight = true;
      case PartOfDayFact():
        if (part != null) return false;
        part = fact;
      case RecurrenceFact():
        if (recurrence != null) return false;
        recurrence = fact;
      case DurationFact():
        if (duration != null) return false;
        duration = fact;
    }
    return true;
  }

  // -------------------------------------------------------------- resolve

  ParsedTask resolve() {
    final today = context.today;
    int? minutes = _resolveTime();
    Day? day;

    final dateFact = date;
    if (dateFact != null) {
      final resolved = _resolveDate(dateFact);
      day = resolved?.day;
      minutes = resolved?.minutes ?? minutes;
      if (dateFact is RelativeDayFact && dateFact.evening && minutes == null) {
        minutes = PartOfDay.evening.minutes;
      }
      if (day == null) {
        // The date did not exist (31 February): leave it in the title.
        claims.removeWhere((c) => c.kind == SpanKind.date);
      }
    }

    RecurrenceRule? rule;
    CalendarKind? ruleCalendar;
    final recurrenceFact = recurrence;
    if (recurrenceFact != null) {
      ruleCalendar = recurrenceFact.monthCalendar ??
          (recurrenceFact.frequency == Frequency.monthly ||
                  recurrenceFact.frequency == Frequency.yearly
              ? context.calendar
              : CalendarKind.gregorian);
      rule = RecurrenceRule(
        frequency: recurrenceFact.frequency,
        interval: recurrenceFact.interval,
        weekdays: recurrenceFact.workdays
            ? context.workdays.toSet()
            : recurrenceFact.weekdays,
        monthDay: recurrenceFact.monthDay,
        nth: recurrenceFact.nth,
        nthWeekday: recurrenceFact.nthWeekday,
        month: recurrenceFact.month,
        weekStart: context.firstDayOfWeek,
      );
      if (day == null) {
        // No date given: the series starts at the first day from today on
        // that fits the pattern, whatever its interval ("every other
        // Tuesday" starts this coming Tuesday). With a time that has
        // already passed today, the fitting day after.
        final engine = RecurrenceEngine.of(ruleCalendar);
        final everyTime = RecurrenceRule(
          frequency: rule.frequency,
          weekdays: rule.weekdays,
          monthDay: rule.monthDay,
          nth: rule.nth,
          nthWeekday: rule.nthWeekday,
          month: rule.month,
          weekStart: rule.weekStart,
        );
        day = engine.firstOnOrAfter(everyTime, today, today);
        if (day == today && minutes != null && minutes <= context.minutesNow) {
          day = engine.next(everyTime, today, after: today);
        }
      }
    }

    if (day == null && minutes != null) {
      // A bare time: today, or tomorrow when it has already passed.
      day = minutes > context.minutesNow ? today : today.addDays(1);
    }

    claims.sort((a, b) => a.start.compareTo(b.start));
    return ParsedTask(
      title: _title(),
      original: text,
      date: day,
      minutes: day == null ? null : minutes,
      durationMinutes: duration?.minutes,
      rule: rule,
      fromCompletion: recurrenceFact?.fromCompletion ?? false,
      calendar: ruleCalendar,
      priority: priority,
      tags: tags,
      listName: listName,
      spans: [
        for (final claim in claims)
          RecognisedSpan(claim.start, claim.end, claim.kind,
              text.substring(claim.start, claim.end)),
      ],
    );
  }

  int? _resolveTime() {
    if (midnight) return 0;
    final withPart = timeWithPart;
    if (withPart != null) {
      return _applyPart(withPart.hour, withPart.part) * 60 + withPart.minute;
    }
    final clock = time;
    if (clock != null) {
      var hour = clock.hour;
      if (clock.meridiem == Meridiem.pm) {
        if (hour < 12) hour += 12;
      } else if (clock.meridiem == Meridiem.am) {
        if (hour == 12) hour = 0;
      } else if (part != null && hour <= 12) {
        // "tomorrow evening at 8": the part of day says which half.
        hour = _applyPart(hour, part!.part);
      } else if (!clock.twentyFour &&
          (timeGrammar?.bareHourIsAfternoon ?? true) &&
          hour >= 1 &&
          hour <= 6) {
        // A bare hour from 1 to 6 means the afternoon.
        hour += 12;
      }
      return hour * 60 + clock.minute;
    }
    return part?.part.minutes;
  }

  static int _applyPart(int hour, PartOfDay part) {
    switch (part) {
      case PartOfDay.morning:
        return hour == 12 ? 0 : hour;
      case PartOfDay.noon:
        return hour == 12 || hour >= 11 ? hour : hour + 12;
      case PartOfDay.afternoon:
      case PartOfDay.evening:
        return hour < 12 ? hour + 12 : hour;
      case PartOfDay.night:
        if (hour == 12) return 0;
        return hour >= 6 ? hour + 12 : hour;
    }
  }

  ({Day day, int? minutes})? _resolveDate(DateFact fact) {
    final today = context.today;
    switch (fact) {
      case RelativeDayFact():
        return (day: today.addDays(fact.offset), minutes: null);

      case WeekdayFact():
        if (fact.next) {
          final nextWeek =
              DateShortcuts.nextWeek(today, context.firstDayOfWeek);
          return (day: nextWeek.nextOrSame(fact.weekday), minutes: null);
        }
        // Its next occurrence, never today.
        return (
          day: today.addDays(1).nextOrSame(fact.weekday),
          minutes: null
        );

      case OffsetFact():
        switch (fact.unit) {
          case OffsetUnit.minutes:
          case OffsetUnit.hours:
            final delta = fact.unit == OffsetUnit.hours
                ? Duration(hours: fact.amount)
                : Duration(minutes: fact.amount);
            final at = context.now.add(delta);
            return (
              day: Day.fromDateTime(at),
              minutes: at.hour * 60 + at.minute
            );
          case OffsetUnit.days:
            return (day: today.addDays(fact.amount), minutes: null);
          case OffsetUnit.weeks:
            return (day: today.addDays(7 * fact.amount), minutes: null);
          case OffsetUnit.months:
            final calendar = CalendarSystem.of(context.calendar);
            final c = calendar.fromDay(today);
            final target = calendar.addMonths(c.year, c.month, fact.amount);
            return (
              day: calendar.toDayClamped(target.year, target.month, c.day),
              minutes: null
            );
          case OffsetUnit.years:
            final calendar = CalendarSystem.of(context.calendar);
            final c = calendar.fromDay(today);
            return (
              day: calendar.toDayClamped(c.year + fact.amount, c.month, c.day),
              minutes: null
            );
        }

      case NextWeekFact():
        return (
          day: DateShortcuts.nextWeek(today, context.firstDayOfWeek),
          minutes: null
        );

      case NextMonthFact():
        final calendar = CalendarSystem.of(context.calendar);
        final c = calendar.fromDay(today);
        final target = calendar.addMonths(c.year, c.month, 1);
        return (
          day: calendar.firstDayOfMonth(target.year, target.month),
          minutes: null
        );

      case WeekendFact():
        return (
          day: DateShortcuts.thisWeekend(today, context.weekendStart),
          minutes: null
        );

      case IsoWeekFact():
        var year = isoWeekOf(today).year;
        if (fact.week > isoWeeksInYear(year)) return null;
        var monday = mondayOfIsoWeek(year, fact.week);
        // A week already over means that week next year.
        if (monday.addDays(6) < today) {
          year++;
          if (fact.week > isoWeeksInYear(year)) return null;
          monday = mondayOfIsoWeek(year, fact.week);
        }
        return (day: monday, minutes: null);

      case IsoDateFact():
        const gregorian = CalendarSystem.gregorian;
        if (!gregorian.isValid(fact.year, fact.month, fact.day)) return null;
        return (day: Day(fact.year, fact.month, fact.day), minutes: null);

      case DayMonthFact():
        final day =
            _dayMonth(fact.day, fact.month, fact.year, fact.calendar);
        return day == null ? null : (day: day, minutes: null);

      case NumericDateFact():
        final calendar = context.calendar;
        // Jalali numeric dates are month/day; Gregorian ones follow the
        // user's region unless the grammar fixes the order.
        final dayFirst = fact.dayFirst ??
            (calendar == CalendarKind.jalali ? false : !context.monthFirst);
        final dayOfMonth = dayFirst ? fact.first : fact.second;
        final month = dayFirst ? fact.second : fact.first;
        final year = fact.year;
        final kind = year == null
            ? calendar
            : (year < 1700 ? CalendarKind.jalali : CalendarKind.gregorian);
        final day = _dayMonth(dayOfMonth, month, year, kind);
        return day == null ? null : (day: day, minutes: null);
    }
  }

  /// A day and month in [kind]. Without a year: this year, or next year when
  /// that day has already passed.
  Day? _dayMonth(int day, int month, int? year, CalendarKind kind) {
    final calendar = CalendarSystem.of(kind);
    final today = context.today;
    if (year != null) {
      if (!calendar.isValid(year, month, day)) return null;
      return calendar.toDay(year, month, day);
    }
    if (month < 1 || month > 12 || day < 1) return null;
    final thisYear = calendar.fromDay(today).year;
    for (var y = thisYear; y <= thisYear + 8; y++) {
      if (!calendar.isValid(y, month, day)) continue;
      final candidate = calendar.toDay(y, month, day);
      if (candidate >= today) return candidate;
    }
    return null;
  }

  /// The typed text with every recognised fragment taken out and the
  /// leftover spacing tidied.
  String _title() {
    final sorted = [...claims]..sort((a, b) => a.start.compareTo(b.start));
    final out = StringBuffer();
    var cursor = 0;
    for (final claim in sorted) {
      if (claim.start > cursor) out.write(text.substring(cursor, claim.start));
      out.write(' ');
      cursor = claim.end;
    }
    if (cursor < text.length) out.write(text.substring(cursor));
    return out
        .toString()
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'\s+([,.;:،؛])'), r'$1')
        .replaceAll(RegExp(r'^[\s,;:،؛\-]+|[\s,;:،؛\-]+$'), '')
        .trim();
  }
}
