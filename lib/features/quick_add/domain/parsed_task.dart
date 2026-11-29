import '../../../core/l10n/calendar/calendar_system.dart';
import '../../../core/time/day.dart';
import '../../tasks/domain/recurrence.dart';
import '../../tasks/domain/task.dart';

/// What a recognised fragment of the typed text means.
enum SpanKind { date, time, recurrence, duration, priority, tag, list }

/// A recognised fragment: where it sits in the typed text and what it is.
/// The composer highlights these and lets a tap cancel one.
class RecognisedSpan {
  const RecognisedSpan(this.start, this.end, this.kind, this.text);

  final int start;
  final int end;
  final SpanKind kind;

  /// The fragment as typed.
  final String text;

  @override
  String toString() => '$kind[$start..$end]"$text"';
}

/// The result of reading one typed sentence.
class ParsedTask {
  const ParsedTask({
    required this.title,
    required this.original,
    this.date,
    this.minutes,
    this.durationMinutes,
    this.rule,
    this.fromCompletion = false,
    this.calendar,
    this.priority,
    this.tags = const [],
    this.listName,
    this.spans = const [],
  });

  /// The text with every recognised fragment taken out.
  final String title;

  /// The text exactly as typed.
  final String original;

  /// The planned date, when anything implied one.
  final Day? date;

  /// Minutes after midnight, when a time was given.
  final int? minutes;
  final int? durationMinutes;

  /// The recurrence, with the calendar it runs in and what it counts from.
  final RecurrenceRule? rule;
  final bool fromCompletion;
  final CalendarKind? calendar;

  final Priority? priority;

  /// Tag names as typed, without the `#`.
  final List<String> tags;

  /// The name of the list after `@`, when it matched a known list.
  final String? listName;

  final List<RecognisedSpan> spans;

  bool get hasRecognition => spans.isNotEmpty;

  RepeatBase? get repeatBase => rule == null
      ? null
      : (fromCompletion ? RepeatBase.completion : RepeatBase.dueDate);
}

/// What the parser needs to know about the moment and the user.
class ParseContext {
  const ParseContext({
    required this.now,
    this.calendar = CalendarKind.gregorian,
    this.monthFirst = false,
    this.firstDayOfWeek = DateTime.monday,
    this.weekendStart = DateTime.saturday,
    this.workdays = const [1, 2, 3, 4, 5],
    this.listNames = const [],
    this.ignored = const {},
  });

  /// The current local wall-clock time.
  final DateTime now;

  /// The user's primary calendar: how numeric dates are read and which
  /// calendar monthly and yearly repeats run in.
  final CalendarKind calendar;

  /// Whether `10/15` reads as month/day (true) or day/month. Jalali numeric
  /// dates are always month/day.
  final bool monthFirst;

  /// ISO weekday the week starts on.
  final int firstDayOfWeek;

  /// ISO weekday "this weekend" resolves to.
  final int weekendStart;

  /// ISO weekdays "every weekday" means.
  final List<int> workdays;

  /// Names of the user's lists, for `@name`.
  final List<String> listNames;

  /// Fragments (folded) the user cancelled by tapping their highlight; they
  /// are left in the title.
  final Set<String> ignored;

  Day get today => Day.fromDateTime(now);

  int get minutesNow => now.hour * 60 + now.minute;
}
