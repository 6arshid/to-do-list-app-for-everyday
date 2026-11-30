import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/time/clock.dart';
import '../../../core/time/day.dart';
import '../domain/reminder_planner.dart';
import 'tz_wall_clock_zone.dart';

/// The device's current time zone. [refresh] picks up a change (travel, or
/// the user changing it) so reminders keep their wall-clock times.
class DeviceZone extends WallClockZone {
  DeviceZone._(this._zone);

  TzWallClockZone _zone;

  String get name => _zone.location.name;

  static bool _loaded = false;

  static Future<DeviceZone> load() async {
    if (!_loaded) {
      tzdata.initializeTimeZones();
      _loaded = true;
    }
    return DeviceZone._(TzWallClockZone(await _current()));
  }

  /// Returns whether the zone changed.
  Future<bool> refresh() async {
    final location = await _current();
    if (location.name == _zone.location.name) return false;
    _zone = TzWallClockZone(location);
    return true;
  }

  static Future<tz.Location> _current() async {
    tz.Location location;
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      location = tz.getLocation(info.identifier);
    } on Object {
      location = _byOffset();
    }
    tz.setLocalLocation(location);
    return location;
  }

  /// When the system names a zone the database does not know: any zone with
  /// the device's current offset, or UTC.
  static tz.Location _byOffset() {
    final now = const SystemClock().now();
    final offset = now.timeZoneOffset;
    final nowMs = now.millisecondsSinceEpoch;
    for (final location in tz.timeZoneDatabase.locations.values) {
      if (location.timeZone(nowMs).offset == offset) return location;
    }
    return tz.UTC;
  }

  @override
  DateTime instantOf(Day day, int minutes) => _zone.instantOf(day, minutes);
}
