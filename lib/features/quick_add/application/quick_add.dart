import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/text/normalise.dart';
import '../../lists/domain/task_list.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/domain/app_settings.dart';
import '../../tasks/application/task_actions.dart';
import '../../tasks/application/task_providers.dart';
import '../../tasks/domain/schedule.dart';
import '../../tasks/domain/task.dart';
import '../domain/nl_parser.dart';
import '../domain/parsed_task.dart';
import 'add_context.dart';

final quickAddProvider = Provider<QuickAdd>(QuickAdd.new);

/// What the composer's chips set by hand. Each one wins over what was typed.
class ComposerPicks {
  const ComposerPicks(
      {this.schedule, this.priority, this.listId, this.tagIds, this.reminders});

  static const none = ComposerPicks();

  final Schedule? schedule;
  final Priority? priority;
  final String? listId;

  /// Tags picked by hand, on top of the recognised ones.
  final List<String>? tagIds;

  /// Reminders picked by hand. Null leaves the default reminder to apply.
  final List<ReminderSpec>? reminders;

  bool get isEmpty =>
      schedule == null &&
      priority == null &&
      listId == null &&
      tagIds == null &&
      reminders == null;

  ComposerPicks copyWith({
    Schedule? schedule,
    Priority? priority,
    String? listId,
    List<String>? tagIds,
    List<ReminderSpec>? reminders,
  }) =>
      ComposerPicks(
        schedule: schedule ?? this.schedule,
        priority: priority ?? this.priority,
        listId: listId ?? this.listId,
        tagIds: tagIds ?? this.tagIds,
        reminders: reminders ?? this.reminders,
      );
}

/// A task as the composer would save it right now: what was typed, read by
/// the parser and merged with the chips and the place it is added from.
class QuickAddPreview {
  const QuickAddPreview({
    required this.text,
    required this.title,
    required this.schedule,
    required this.priority,
    required this.listId,
    required this.sectionId,
    required this.parentId,
    required this.tagIds,
    required this.newTagNames,
    this.reminders,
    this.parsed,
  });

  final String text;

  /// The title to save: the text without its recognised fragments.
  final String title;
  final Schedule schedule;
  final Priority priority;
  final String listId;
  final String? sectionId;
  final String? parentId;

  /// Existing tags.
  final List<String> tagIds;

  /// Tags typed with `#` that do not exist yet; created on save.
  final List<String> newTagNames;

  /// Picked in the composer; null for the default.
  final List<ReminderSpec>? reminders;

  /// Null when smart recognition is off.
  final ParsedTask? parsed;

  List<RecognisedSpan> get spans => parsed?.spans ?? const [];

  bool get isBlank => text.trim().isEmpty;
}

/// Turns what was typed into a saved task, filling in what the context, the
/// chips and the settings imply.
class QuickAdd {
  QuickAdd(this._ref);

  final Ref _ref;

  /// The list new tasks go to when the context names none: the default list
  /// from settings if it still exists, otherwise the Inbox.
  String defaultListId() {
    final settings = _ref.read(settingsProvider);
    final wanted = settings.defaultListId;
    final lists = _ref.read(listsByIdProvider);
    if (wanted != null && lists[wanted] != null && !lists[wanted]!.archived) {
      return wanted;
    }
    return inboxListId;
  }

  /// The draft for [title] in [context], before any recognition.
  TaskDraft draftFor(String title, AddContext context) {
    final settings = _ref.read(settingsProvider);
    final today = _ref.read(todayProvider);
    final dueDate = context.dueDate ??
        switch (settings.defaultDate) {
          DefaultDateSetting.today => today,
          DefaultDateSetting.tomorrow => today.addDays(1),
          DefaultDateSetting.none => null,
        };
    return TaskDraft(
      title: title.trim(),
      listId: context.listId ?? defaultListId(),
      sectionId: context.sectionId,
      parentId: context.parentId,
      dueDate: dueDate,
      tagIds: context.tagIds,
      priority: context.priority,
    );
  }

  /// Adds a task from plain text. Returns null when the text is blank.
  Future<Task?> addPlain(String text, AddContext context) async {
    if (text.trim().isEmpty) return null;
    return _ref.read(taskActionsProvider).add(draftFor(text, context));
  }

  /// What the parser needs to know about now and about the user.
  ParseContext parseContext({Set<String> ignored = const {}}) {
    final profile = _ref.read(localeProfileProvider);
    final lists = _ref.read(listsProvider).value ?? const <TaskList>[];
    final l10n = _ref.read(l10nProvider);
    return ParseContext(
      now: _ref.read(clockProvider).now(),
      calendar: profile.calendar,
      monthFirst: _ref.read(monthFirstProvider),
      firstDayOfWeek: profile.firstDayOfWeek,
      weekendStart: profile.weekendStart,
      workdays: profile.workdays,
      listNames: [
        for (final list in lists)
          if (!list.archived) list.isInbox ? l10n.navInbox : list.name
      ],
      ignored: ignored,
    );
  }

  /// Reads [text] as the composer would save it. With smart recognition off
  /// the whole text is the title.
  QuickAddPreview preview(
    String text,
    AddContext context, {
    ComposerPicks picks = ComposerPicks.none,
    Set<String> ignored = const {},
  }) {
    final settings = _ref.read(settingsProvider);
    final base = draftFor(text, context);
    final parsed = settings.smartRecognition
        ? NlParser.forLanguage(_ref.read(localeProfileProvider).language.code)
            .parse(text, parseContext(ignored: ignored))
        : null;

    var title = text.trim();
    if (parsed != null && !settings.keepRecognisedText) {
      // A sentence that was nothing but a date keeps its words as the title.
      if (parsed.title.isNotEmpty) title = parsed.title;
    }

    final Schedule schedule;
    if (picks.schedule != null) {
      schedule = picks.schedule!;
    } else if (parsed?.date != null) {
      // A bare time ("5pm") added to a particular day lands on that day;
      // the parser alone would pick today or tomorrow.
      final dateTyped = parsed!.spans.any((span) =>
          span.kind == SpanKind.date || span.kind == SpanKind.recurrence);
      final contextDay = context.dueDate;
      final today = _ref.read(todayProvider);
      schedule = Schedule(
        date: !dateTyped && contextDay != null && contextDay != today
            ? contextDay
            : parsed.date,
        minutes: parsed.minutes,
        durationMinutes: parsed.durationMinutes,
        rule: parsed.rule,
        base: parsed.repeatBase ?? RepeatBase.dueDate,
        calendar: parsed.calendar ?? _ref.read(localeProfileProvider).calendar,
      );
    } else {
      schedule = Schedule(
          date: base.dueDate, durationMinutes: parsed?.durationMinutes);
    }

    final lists = _ref.read(listsProvider).value ?? const <TaskList>[];
    final l10n = _ref.read(l10nProvider);
    String? parsedListId;
    final listName = parsed?.listName;
    if (listName != null) {
      final wanted = normaliseForSearch(listName);
      for (final list in lists) {
        final name = list.isInbox ? l10n.navInbox : list.name;
        if (!list.archived && normaliseForSearch(name) == wanted) {
          parsedListId = list.id;
          break;
        }
      }
    }
    final listId = picks.listId ?? parsedListId ?? base.listId;
    // A section or parent only applies inside the list it belongs to.
    final sameList = listId == base.listId;

    final tags = _ref.read(tagsProvider).value ?? const [];
    final byName = {for (final tag in tags) normaliseForSearch(tag.name): tag};
    final tagIds = <String>[...base.tagIds, ...?picks.tagIds];
    final newTagNames = <String>[];
    for (final name in parsed?.tags ?? const <String>[]) {
      final existing = byName[normaliseForSearch(name)];
      if (existing != null) {
        if (!tagIds.contains(existing.id)) tagIds.add(existing.id);
      } else if (!newTagNames
          .any((n) => normaliseForSearch(n) == normaliseForSearch(name))) {
        newTagNames.add(name);
      }
    }

    return QuickAddPreview(
      text: text,
      title: title,
      schedule: schedule.normalised,
      priority: picks.priority ?? parsed?.priority ?? base.priority,
      listId: listId,
      sectionId: sameList ? base.sectionId : null,
      parentId: sameList ? base.parentId : null,
      tagIds: tagIds,
      newTagNames: newTagNames,
      reminders: picks.reminders,
      parsed: parsed,
    );
  }

  Future<TaskDraft> _draftOf(QuickAddPreview preview) async {
    final tagIds = [...preview.tagIds];
    final tagRepository = _ref.read(tagRepositoryProvider);
    for (final name in preview.newTagNames) {
      final tag = await tagRepository.findOrCreate(name);
      if (!tagIds.contains(tag.id)) tagIds.add(tag.id);
    }
    final schedule = preview.schedule;
    return TaskDraft(
      title: preview.title,
      listId: preview.listId,
      sectionId: preview.sectionId,
      parentId: preview.parentId,
      priority: preview.priority,
      dueDate: schedule.date,
      dueMinutes: schedule.minutes,
      durationMinutes: schedule.durationMinutes,
      rrule: schedule.rule?.toRRule(),
      repeatBase: schedule.repeats ? schedule.base : null,
      repeatCalendar: schedule.repeats ? schedule.calendar : null,
      tagIds: tagIds,
      reminders: _remindersFor(preview.reminders, schedule),
    );
  }

  /// Relative reminders need a date to count from.
  static List<ReminderSpec> _remindersFor(
      List<ReminderSpec>? picked, Schedule schedule) {
    if (picked == null) return const [];
    if (schedule.date != null) return picked;
    return [
      for (final r in picked)
        if (r.kind != ReminderKind.relative) r,
    ];
  }

  /// Saves [preview] as a new task. Returns null when it is blank.
  Future<Task?> save(QuickAddPreview preview) async {
    if (preview.isBlank) return null;
    return _ref.read(taskActionsProvider).add(await _draftOf(preview));
  }

  /// Adds one task per line, each read on its own, as pasting several lines
  /// does. The chips apply to every line.
  Future<List<Task>> saveLines(
    List<String> lines,
    AddContext context, {
    ComposerPicks picks = ComposerPicks.none,
  }) async {
    final drafts = <TaskDraft>[];
    for (final line in lines) {
      if (line.trim().isEmpty) continue;
      drafts.add(await _draftOf(preview(line, context, picks: picks)));
    }
    return _ref.read(taskActionsProvider).addAll(drafts);
  }
}
