import 'day.dart';

/// The quick date choices offered before the calendar grid, and by the
/// schedule menu. Pure functions of today and the user's week conventions.
abstract final class DateShortcuts {
  /// "This weekend": the coming weekend day, or today when it is that day.
  /// Saturday in English and Danish, Thursday in Persian.
  static Day thisWeekend(Day today, int weekendStart) =>
      today.nextOrSame(weekendStart);

  /// "Next week": the first day of the week after this one.
  static Day nextWeek(Day today, int firstDayOfWeek) =>
      today.addDays(1).nextOrSame(firstDayOfWeek);

  /// The first day of the week [day] is in.
  static Day startOfWeek(Day day, int firstDayOfWeek) =>
      day.previousOrSame(firstDayOfWeek);
}
