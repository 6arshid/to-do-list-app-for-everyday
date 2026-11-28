/// A calendar date on the proleptic Gregorian calendar with no time and no
/// time zone. This is the wall-clock date the whole app stores and reasons
/// about; it is never converted to an instant unless a fire time is needed.
class Day implements Comparable<Day> {
  const Day(this.year, this.month, this.day);

  /// Days since 1970-01-01.
  factory Day.fromEpochDay(int epochDay) {
    // Civil-from-days (Howard Hinnant), valid for the whole int range we use.
    final z = epochDay + 719468;
    final era = (z >= 0 ? z : z - 146096) ~/ 146097;
    final doe = z - era * 146097;
    final yoe = (doe - doe ~/ 1460 + doe ~/ 36524 - doe ~/ 146096) ~/ 365;
    final y = yoe + era * 400;
    final doy = doe - (365 * yoe + yoe ~/ 4 - yoe ~/ 100);
    final mp = (5 * doy + 2) ~/ 153;
    final d = doy - (153 * mp + 2) ~/ 5 + 1;
    final m = mp < 10 ? mp + 3 : mp - 9;
    return Day(m <= 2 ? y + 1 : y, m, d);
  }

  /// The date part of a local [DateTime].
  factory Day.fromDateTime(DateTime local) =>
      Day(local.year, local.month, local.day);

  /// Parses `YYYY-MM-DD`.
  factory Day.parse(String iso) {
    final day = tryParse(iso);
    if (day == null) throw FormatException('Not a date: $iso');
    return day;
  }

  static Day? tryParse(String? iso) {
    if (iso == null || iso.length != 10) return null;
    final y = int.tryParse(iso.substring(0, 4));
    final m = int.tryParse(iso.substring(5, 7));
    final d = int.tryParse(iso.substring(8, 10));
    if (y == null || m == null || d == null) return null;
    if (iso[4] != '-' || iso[7] != '-') return null;
    if (m < 1 || m > 12 || d < 1 || d > daysInGregorianMonth(y, m)) return null;
    return Day(y, m, d);
  }

  final int year;
  final int month;
  final int day;

  static bool isGregorianLeapYear(int y) =>
      (y % 4 == 0 && y % 100 != 0) || y % 400 == 0;

  static int daysInGregorianMonth(int y, int m) {
    const lengths = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    return m == 2 && isGregorianLeapYear(y) ? 29 : lengths[m - 1];
  }

  /// Days since 1970-01-01.
  int get epochDay {
    final y = month <= 2 ? year - 1 : year;
    final era = (y >= 0 ? y : y - 399) ~/ 400;
    final yoe = y - era * 400;
    final mp = month > 2 ? month - 3 : month + 9;
    final doy = (153 * mp + 2) ~/ 5 + day - 1;
    final doe = yoe * 365 + yoe ~/ 4 - yoe ~/ 100 + doy;
    return era * 146097 + doe - 719468;
  }

  /// ISO weekday: Monday is 1, Sunday is 7.
  int get weekday {
    final r = (epochDay + 3) % 7; // 1970-01-01 was a Thursday
    return (r < 0 ? r + 7 : r) + 1;
  }

  Day addDays(int days) => days == 0 ? this : Day.fromEpochDay(epochDay + days);

  int differenceInDays(Day other) => epochDay - other.epochDay;

  bool isBefore(Day other) => compareTo(other) < 0;
  bool isAfter(Day other) => compareTo(other) > 0;

  /// The first day on or after this one that falls on [isoWeekday].
  Day nextOrSame(int isoWeekday) => addDays((isoWeekday - weekday + 7) % 7);

  /// The last day on or before this one that falls on [isoWeekday].
  Day previousOrSame(int isoWeekday) => addDays(-((weekday - isoWeekday + 7) % 7));

  /// A local [DateTime] at [minutes] after midnight. Only for handing to
  /// platform APIs; do not do arithmetic on the result.
  DateTime atMinutes(int minutes) =>
      DateTime(year, month, day, minutes ~/ 60, minutes % 60);

  /// `YYYY-MM-DD`, the storage format.
  String toIso() {
    final y = year.toString().padLeft(4, '0');
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  int compareTo(Day other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  bool operator <(Day other) => compareTo(other) < 0;
  bool operator <=(Day other) => compareTo(other) <= 0;
  bool operator >(Day other) => compareTo(other) > 0;
  bool operator >=(Day other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      other is Day &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIso();
}

/// ISO 8601 week number and week-based year of [day].
({int year, int week}) isoWeekOf(Day day) {
  // The week belongs to the year that contains its Thursday.
  final thursday = day.addDays(4 - day.weekday);
  final jan1 = Day(thursday.year, 1, 1);
  final week = (thursday.epochDay - jan1.epochDay) ~/ 7 + 1;
  return (year: thursday.year, week: week);
}

/// The Monday of ISO week [week] in week-based year [year].
Day mondayOfIsoWeek(int year, int week) {
  // 4 January is always in week 1.
  final jan4 = Day(year, 1, 4);
  final week1Monday = jan4.addDays(1 - jan4.weekday);
  return week1Monday.addDays((week - 1) * 7);
}

/// Number of ISO weeks (52 or 53) in week-based year [year].
int isoWeeksInYear(int year) => isoWeekOf(Day(year, 12, 28)).week;
