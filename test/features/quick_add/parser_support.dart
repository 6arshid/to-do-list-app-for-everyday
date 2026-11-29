import 'package:everyday_todo/core/l10n/calendar/calendar_system.dart';
import 'package:everyday_todo/features/quick_add/domain/nl_parser.dart';
import 'package:everyday_todo/features/quick_add/domain/parsed_task.dart';
import 'package:everyday_todo/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';

/// The clock every reference case in the brief is written against:
/// Saturday 28 November 2026, 10:00 (7 Azar 1405).
final parserNow = DateTime(2026, 11, 28, 10);

/// One row of a parser test table.
class Case {
  const Case(
    this.input, {
    this.title,
    this.date,
    this.time,
    this.rrule,
    this.calendar,
    this.fromCompletion,
    this.duration,
    this.priority,
    this.tags,
    this.list,
    this.noDate = false,
    this.noTime = false,
    this.noRule = false,
  });

  final String input;
  final String? title;

  /// `YYYY-MM-DD`.
  final String? date;

  /// `HH:MM`.
  final String? time;

  /// The RRULE without its week start.
  final String? rrule;
  final CalendarKind? calendar;
  final bool? fromCompletion;
  final int? duration;
  final Priority? priority;
  final List<String>? tags;
  final String? list;
  final bool noDate;
  final bool noTime;
  final bool noRule;
}

String? _hhmm(int? minutes) => minutes == null
    ? null
    : '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
        '${(minutes % 60).toString().padLeft(2, '0')}';

String? ruleCore(ParsedTask parsed) =>
    parsed.rule?.toRRule().replaceAll(RegExp(r';WKST=\w\w'), '');

/// Declares one test per row.
void runCases(String language, ParseContext context, List<Case> cases) {
  final parser = NlParser.forLanguage(language);
  for (final c in cases) {
    test(c.input, () {
      final parsed = parser.parse(c.input, context);
      final why = 'parsed as: title="${parsed.title}" date=${parsed.date} '
          'time=${_hhmm(parsed.minutes)} rule=${parsed.rule} '
          'spans=${parsed.spans}';
      if (c.title != null) expect(parsed.title, c.title, reason: why);
      if (c.date != null) {
        expect(parsed.date?.toIso(), c.date, reason: why);
      }
      if (c.noDate) expect(parsed.date, isNull, reason: why);
      if (c.time != null) expect(_hhmm(parsed.minutes), c.time, reason: why);
      if (c.noTime) expect(parsed.minutes, isNull, reason: why);
      if (c.rrule != null) expect(ruleCore(parsed), c.rrule, reason: why);
      if (c.noRule) expect(parsed.rule, isNull, reason: why);
      if (c.calendar != null) {
        expect(parsed.calendar, c.calendar, reason: why);
      }
      if (c.fromCompletion != null) {
        expect(parsed.fromCompletion, c.fromCompletion, reason: why);
      }
      if (c.duration != null) {
        expect(parsed.durationMinutes, c.duration, reason: why);
      }
      if (c.priority != null) expect(parsed.priority, c.priority, reason: why);
      if (c.tags != null) expect(parsed.tags, c.tags, reason: why);
      if (c.list != null) expect(parsed.listName, c.list, reason: why);
    });
  }
}
