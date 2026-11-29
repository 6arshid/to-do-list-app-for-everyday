import 'dart:ui' show Locale;

import 'package:intl/date_symbol_data_local.dart' show dateTimeSymbolMap;
import 'package:intl/date_symbols.dart';

import '../time/day.dart';
import 'calendar/calendar_system.dart';
import 'digits.dart';
import 'gen/app_localizations.dart';
import 'locale_profile.dart';

/// The single place numbers, dates and times become text. It applies the
/// user's language, calendar, digit and clock settings, so no widget ever
/// formats a date on its own.
class Fmt {
  Fmt(this.profile, this.l10n)
      : _symbols = dateTimeSymbolMap()[profile.language.code]!;

  /// Builds a formatter for [profile] without a widget tree, for
  /// notifications and background work.
  factory Fmt.forProfile(LocaleProfile profile) =>
      Fmt(profile, lookupAppLocalizations(localeOf(profile.language)));

  final LocaleProfile profile;
  final AppLocalizations l10n;
  final DateSymbols _symbols;

  AppLanguage get _lang => profile.language;

  // ---------------------------------------------------------------- numbers

  /// Rewrites Latin digits in [text] in the user's digit script. Wrap every
  /// localised string that carries a number in this.
  String digits(String text) {
    if (!profile.persianDigits) return text;
    return Digits.toPersian(text);
  }

  /// A whole or decimal number in the user's digit script.
  String number(num value, {int maxDecimals = 1}) {
    String text;
    if (value is int || value == value.roundToDouble()) {
      text = value.toInt().toString();
    } else {
      text = value.toStringAsFixed(maxDecimals);
      if (text.contains('.')) {
        text = text.replaceFirst(RegExp(r'0+$'), '');
        if (text.endsWith('.')) text = text.substring(0, text.length - 1);
      }
    }
    if (profile.persianDigits) {
      return Digits.toPersian(text).replaceAll('.', '٫');
    }
    if (_lang == AppLanguage.da) return text.replaceAll('.', ',');
    return text;
  }

  /// "2/5"-style progress, kept left-to-right as a unit.
  String fraction(int done, int total) => digits('$done/$total');

  // ------------------------------------------------------------------ times

  /// A time of day given as minutes after midnight.
  String time(int minutes) {
    final h = (minutes ~/ 60) % 24;
    final m = minutes % 60;
    final mm = m.toString().padLeft(2, '0');
    final sep = _lang == AppLanguage.da ? '.' : ':';
    if (profile.use24Hour) {
      return digits('${h.toString().padLeft(2, '0')}$sep$mm');
    }
    final h12 = h % 12 == 0 ? 12 : h % 12;
    final marker = _lang == AppLanguage.da
        ? (h < 12 ? 'AM' : 'PM')
        : _symbols.AMPMS[h < 12 ? 0 : 1];
    return digits('$h12$sep$mm $marker');
  }

  /// A duration such as "45 min" or "1 h 30 min".
  String duration(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return digits(l10n.durationMinutes(m));
    if (m == 0) return digits(l10n.durationHours(h));
    return digits(l10n.durationHoursMinutes(h, m));
  }

  /// A stopwatch reading, `mm:ss` or `h:mm:ss`. Always left to right.
  String timer(int totalSeconds) {
    final s = totalSeconds < 0 ? 0 : totalSeconds;
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    final sec = s % 60;
    final mm = m.toString().padLeft(2, '0');
    final ss = sec.toString().padLeft(2, '0');
    return digits(h > 0 ? '$h:$mm:$ss' : '$mm:$ss');
  }

  // ------------------------------------------------------------------ names

  /// Full weekday name for an ISO weekday (Monday is 1).
  String weekday(int isoWeekday) =>
      _symbols.STANDALONEWEEKDAYS[isoWeekday % 7];

  /// Abbreviated weekday name ("Sat", "lør.", and the full name in Persian,
  /// which does not abbreviate weekdays).
  String weekdayShort(int isoWeekday) =>
      _symbols.STANDALONESHORTWEEKDAYS[isoWeekday % 7];

  /// One-letter weekday for calendar column heads.
  String weekdayNarrow(int isoWeekday) =>
      _symbols.STANDALONENARROWWEEKDAYS[isoWeekday % 7];

  /// Month name in [calendar] (the primary calendar by default).
  String monthName(int month, {CalendarKind? calendar, bool short = false}) {
    final kind = calendar ?? profile.calendar;
    if (kind == CalendarKind.jalali) return l10n.jalaliMonth('m$month');
    return short
        ? _symbols.STANDALONESHORTMONTHS[month - 1]
        : _symbols.STANDALONEMONTHS[month - 1];
  }

  String calendarName(CalendarKind kind) => kind == CalendarKind.jalali
      ? l10n.calendarJalali
      : l10n.calendarGregorian;

  // ------------------------------------------------------------------ dates

  CalDate _cal(Day day, CalendarKind? calendar) =>
      CalendarSystem.of(calendar ?? profile.calendar).fromDay(day);

  /// The day of the month in the user's digits, for calendar cells and the
  /// big number on Today.
  String dayOfMonth(Day day, {CalendarKind? calendar}) =>
      digits(_cal(day, calendar).day.toString());

  /// "28 Nov", "28. nov.", "۷ آذر".
  String dayMonthShort(Day day, {CalendarKind? calendar}) {
    final c = _cal(day, calendar);
    final month = monthName(c.month, calendar: calendar, short: true);
    return digits(_joinDayMonth(c.day, month));
  }

  /// "28 November", "28. november", "۷ آذر".
  String dayMonth(Day day, {CalendarKind? calendar}) {
    final c = _cal(day, calendar);
    final month = monthName(c.month, calendar: calendar);
    return digits(_joinDayMonth(c.day, month));
  }

  /// "Sat 28 Nov", "lør. 28. nov.", "شنبه ۷ آذر".
  String shortDate(Day day, {CalendarKind? calendar}) =>
      '${weekdayShort(day.weekday)} ${dayMonthShort(day, calendar: calendar)}';

  /// "28 November 2026", "28. november 2026", "۷ آذر ۱۴۰۵".
  String fullDate(Day day, {CalendarKind? calendar}) {
    final c = _cal(day, calendar);
    return digits('${dayMonth(day, calendar: calendar)} ${c.year}');
  }

  /// "28 Nov 2026", for places that must stay narrow.
  String shortFullDate(Day day, {CalendarKind? calendar}) {
    final c = _cal(day, calendar);
    return digits('${dayMonthShort(day, calendar: calendar)} ${c.year}');
  }

  /// "Saturday 28 November", "lørdag 28. november", "شنبه ۷ آذر".
  String weekdayDate(Day day, {CalendarKind? calendar}) =>
      '${weekday(day.weekday)} ${dayMonth(day, calendar: calendar)}';

  /// The large date on Today as its two parts, in the primary calendar:
  /// ("28", "November"), ("28.", "November"), ("۷", "آذر").
  ({String number, String month}) dateParts(Day day) {
    final c = _cal(day, null);
    return (
      number: digits(_lang == AppLanguage.da ? '${c.day}.' : '${c.day}'),
      month: capitalise(monthName(c.month)),
    );
  }

  /// "November 2026", "آذر ۱۴۰۵". Capitalised because it stands alone.
  String monthYear(int year, int month, {CalendarKind? calendar}) =>
      digits('${capitalise(monthName(month, calendar: calendar))} $year');

  String year(Day day, {CalendarKind? calendar}) =>
      digits(_cal(day, calendar).year.toString());

  /// The date in the other calendar, shown in small type when the secondary
  /// calendar is enabled.
  String secondaryDate(Day day) =>
      fullDate(day, calendar: profile.calendar.other);

  /// The day number in the other calendar, for calendar cells.
  String secondaryDayOfMonth(Day day) =>
      dayOfMonth(day, calendar: profile.calendar.other);

  /// Reads a day relative to [today]: "Today", "Tomorrow", a weekday name
  /// within the coming week, otherwise a short date (with the year when it is
  /// not this year).
  String relativeDay(Day day, {required Day today}) {
    final diff = day.differenceInDays(today);
    if (diff == 0) return l10n.dayToday;
    if (diff == 1) return l10n.dayTomorrow;
    if (diff == -1) return l10n.dayYesterday;
    if (diff > 1 && diff < 7) return capitalise(weekday(day.weekday));
    return _sameYear(day, today)
        ? shortDate(day)
        : '${weekdayShort(day.weekday)} ${shortFullDate(day)}';
  }

  /// The compact date at the end edge of a task row: "Today", "Thu",
  /// "28 Nov", "28 Nov 2027".
  String rowDate(Day day, {required Day today}) {
    final diff = day.differenceInDays(today);
    if (diff == 0) return l10n.dayToday;
    if (diff == 1) return l10n.dayTomorrow;
    if (diff == -1) return l10n.dayYesterday;
    if (diff.abs() < 7) return capitalise(weekdayShort(day.weekday));
    return _sameYear(day, today) ? dayMonthShort(day) : shortFullDate(day);
  }

  String weekNumber(Day day) => digits(l10n.weekNumber(isoWeekOf(day).week));

  /// A day and month that are not tied to a year, in [calendar]: the date
  /// of a yearly repeat or a birthday. "5 January", "5. januar", "۱۵ دی".
  String dayAndMonth(int day, int month, {CalendarKind? calendar}) =>
      digits(_joinDayMonth(day, monthName(month, calendar: calendar)));

  /// Joins short items into one phrase with the language's comma.
  String list(Iterable<String> items) =>
      items.join(_lang == AppLanguage.fa ? '، ' : ', ');

  bool _sameYear(Day a, Day b) => _cal(a, null).year == _cal(b, null).year;

  String _joinDayMonth(int day, String month) =>
      _lang == AppLanguage.da ? '$day. $month' : '$day $month';

  /// Upper-cases the first letter where the script has case. Danish writes
  /// month and weekday names in lower case; a label that stands alone still
  /// starts with a capital.
  String capitalise(String text) {
    if (text.isEmpty || _lang == AppLanguage.fa) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}

/// The Flutter locale for one of the app's languages.
Locale localeOf(AppLanguage language) => Locale(language.code);
