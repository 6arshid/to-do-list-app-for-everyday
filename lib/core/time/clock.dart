import 'day.dart';

/// The only source of "now" in the app. Inject it; never call
/// `DateTime.now()` anywhere else.
abstract class Clock {
  const Clock();

  /// The current local wall-clock time.
  DateTime now();

  /// The current instant in UTC, for `createdAt`-style timestamps.
  DateTime nowUtc() => now().toUtc();

  Day today() => Day.fromDateTime(now());

  /// Minutes after local midnight.
  int minutesNow() {
    final n = now();
    return n.hour * 60 + n.minute;
  }
}

class SystemClock extends Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// A clock that stands still until moved. For tests and golden images.
class FixedClock extends Clock {
  FixedClock(this._now);

  DateTime _now;

  @override
  DateTime now() => _now;

  void set(DateTime value) => _now = value;

  void advance(Duration by) => _now = _now.add(by);
}
