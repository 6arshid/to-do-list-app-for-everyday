import '../../../core/l10n/calendar/calendar_system.dart';
import '../../../core/l10n/fmt.dart';
import '../domain/recurrence.dart';

/// A recurrence rule in words, in the user's language: "Every week on Mon,
/// Wed", «هر ماه، روز ۱۵», "Hver måned, den 15.".
String describeRecurrence(
  RecurrenceRule rule, {
  required Fmt fmt,
  CalendarKind calendar = CalendarKind.gregorian,
  bool fromCompletion = false,
}) {
  final l10n = fmt.l10n;
  final n = rule.interval;
  final every = switch (rule.frequency) {
    Frequency.daily => n == 1 ? l10n.repeatEveryDay : l10n.repeatEveryNDays(n),
    Frequency.weekly =>
      n == 1 ? l10n.repeatEveryWeek : l10n.repeatEveryNWeeks(n),
    Frequency.monthly =>
      n == 1 ? l10n.repeatEveryMonth : l10n.repeatEveryNMonths(n),
    Frequency.yearly =>
      n == 1 ? l10n.repeatEveryYear : l10n.repeatEveryNYears(n),
  };

  var text = every;
  switch (rule.frequency) {
    case Frequency.daily:
      break;
    case Frequency.weekly:
      if (rule.weekdays.isNotEmpty) {
        final workdays = fmt.profile.workdays.toSet();
        if (n == 1 &&
            rule.weekdays.length == workdays.length &&
            rule.weekdays.containsAll(workdays)) {
          text = l10n.repeatWorkdays;
        } else {
          final days = [
            for (final weekday in fmt.profile.weekdayOrder)
              if (rule.weekdays.contains(weekday))
                fmt.capitalise(fmt.weekdayShort(weekday))
          ];
          text = l10n.repeatOnDays(every, fmt.list(days));
        }
      }
    case Frequency.monthly:
      if (rule.nth != null && rule.nthWeekday != null) {
        text = l10n.repeatOnNthWeekday(
          every,
          rule.nth == -1 ? 'last' : 'n${rule.nth}',
          fmt.weekday(rule.nthWeekday!),
        );
      } else if (rule.monthDay == -1) {
        text = l10n.repeatOnLastDay(every);
      } else if (rule.monthDay != null) {
        text = l10n.repeatOnDayOfMonth(every, rule.monthDay!);
      }
    case Frequency.yearly:
      if (rule.month != null && rule.monthDay != null && rule.monthDay! > 0) {
        text = l10n.repeatOnDate(
          every,
          fmt.dayAndMonth(rule.monthDay!, rule.month!, calendar: calendar),
        );
      }
  }

  if (fromCompletion) text = l10n.repeatAfterCompletion(text);
  if (rule.until != null) {
    text = l10n.repeatUntil(text, fmt.shortFullDate(rule.until!));
  } else if (rule.count != null) {
    text = l10n.repeatTimes(text, rule.count!);
  }
  return fmt.digits(text);
}
