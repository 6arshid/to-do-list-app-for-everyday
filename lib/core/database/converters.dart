import 'package:drift/drift.dart';

import '../time/day.dart';

/// A wall-clock date stored as `YYYY-MM-DD` text. Never an instant.
class DayConverter extends TypeConverter<Day, String> {
  const DayConverter();

  @override
  Day fromSql(String fromDb) => Day.parse(fromDb);

  @override
  String toSql(Day value) => value.toIso();
}

/// A true instant stored as UTC milliseconds since the epoch.
class UtcConverter extends TypeConverter<DateTime, int> {
  const UtcConverter();

  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMillisecondsSinceEpoch(fromDb, isUtc: true);

  @override
  int toSql(DateTime value) => value.toUtc().millisecondsSinceEpoch;
}
