import 'package:timezone/timezone.dart' as tz;

import '../../../core/time/day.dart';
import '../domain/reminder_planner.dart';

/// [WallClockZone] backed by the IANA database of the `timezone` package.
class TzWallClockZone extends WallClockZone {
  const TzWallClockZone(this.location);

  final tz.Location location;

  @override
  DateTime instantOf(Day day, int minutes) {
    final wanted = DateTime.utc(day.year, day.month, day.day, 0, minutes);
    // A wall-clock minute that a daylight-saving change skips does not
    // exist; the first minute after the gap is the next one that does.
    for (var step = 0; step <= 180; step++) {
      final w = wanted.add(Duration(minutes: step));
      final t = tz.TZDateTime(location, w.year, w.month, w.day, w.hour, w.minute);
      if (t.year == w.year &&
          t.month == w.month &&
          t.day == w.day &&
          t.hour == w.hour &&
          t.minute == w.minute) {
        return t.toUtc();
      }
    }
    return tz.TZDateTime(location, wanted.year, wanted.month, wanted.day,
            wanted.hour, wanted.minute)
        .toUtc();
  }
}
