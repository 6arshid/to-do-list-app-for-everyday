import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/app_icon.dart';
import '../../../core/design/widgets/dialogs.dart';
import '../../../core/design/widgets/field_chip.dart';
import '../../../core/design/widgets/tile_checkbox.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/text/normalise.dart';
import '../../dates/presentation/date_picker.dart';
import '../../lists/domain/task_list.dart';
import '../../lists/presentation/list_badge.dart';
import '../../reminders/presentation/notification_permission.dart';
import '../../reminders/presentation/reminder_editor.dart';
import '../../settings/application/settings_controller.dart';
import '../../tags/domain/tag.dart';
import '../../tasks/application/task_providers.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/presentation/pickers.dart';
import '../../tasks/presentation/recurrence_text.dart';
import '../../tasks/presentation/task_style.dart';
import '../application/add_context.dart';
import '../application/quick_add.dart';
import '../domain/parsed_task.dart';
import 'add_row_registry.dart';

/// A text controller that paints the recognised fragments of what was
/// typed, so the user sees what the parser understood.
class RecognisingController extends TextEditingController {
  List<RecognisedSpan> spans = const [];
  TextStyle highlight = const TextStyle();

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final text = this.text;
    final valid = [
      for (final span in spans)
        if (span.end <= text.length &&
            text.substring(span.start, span.end) == span.text)
          span
    ];
    if (valid.isEmpty) {
      return super.buildTextSpan(
          context: context, style: style, withComposing: withComposing);
    }
    final composing = withComposing && value.isComposingRangeValid
        ? value.composing
        : TextRange.empty;
    final cuts = <int>{0, text.length};
    for (final span in valid) {
      cuts
        ..add(span.start)
        ..add(span.end);
    }
    if (composing.isValid && !composing.isCollapsed) {
      cuts
        ..add(composing.start)
        ..add(composing.end);
    }
    final sorted = cuts.toList()..sort();
    final children = <InlineSpan>[];
    for (var i = 0; i + 1 < sorted.length; i++) {
      final a = sorted[i];
      final b = sorted[i + 1];
      if (a == b) continue;
      TextStyle? segment;
      if (valid.any((span) => span.start <= a && b <= span.end)) {
        segment = highlight;
      }
      if (composing.isValid && composing.start <= a && b <= composing.end) {
        segment = (segment ?? const TextStyle())
            .merge(const TextStyle(decoration: TextDecoration.underline));
      }
      children.add(TextSpan(text: text.substring(a, b), style: segment));
    }
    return TextSpan(style: style, children: children);
  }
}

/// Turns line breaks into intents: a typed Enter submits, and pasted text
/// with several lines asks whether to add one task per line.
class _LineBreaks extends TextInputFormatter {
  _LineBreaks({required this.onEnter, required this.onLines});

  final VoidCallback onEnter;
  final void Function(List<String> lines, TextEditingValue before) onLines;

  static final _breaks = RegExp(r'\r\n|\r|\n');

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final b = newValue.text;
    if (!b.contains('\n') && !b.contains('\r')) return newValue;
    final a = oldValue.text;
    var prefix = 0;
    while (prefix < a.length && prefix < b.length && a[prefix] == b[prefix]) {
      prefix++;
    }
    var suffix = 0;
    while (suffix < a.length - prefix &&
        suffix < b.length - prefix &&
        a[a.length - 1 - suffix] == b[b.length - 1 - suffix]) {
      suffix++;
    }
    final inserted = b.substring(prefix, b.length - suffix);
    final lines = inserted
        .split(_breaks)
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    if (lines.length > 1) {
      scheduleMicrotask(() => onLines(lines, oldValue));
      return oldValue;
    }
    if (lines.isEmpty) {
      scheduleMicrotask(onEnter);
      return oldValue;
    }
    // One line that came with a break: keep the line, drop the break.
    final text = a.substring(0, prefix) + lines.single + a.substring(a.length - suffix);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: prefix + lines.single.length),
    );
  }
}

/// The two places the editor lives: the floating composer, and the inline
/// "Add a task" row at the top of a desktop list.
enum QuickAddVariant { composer, inline }

/// One suggestion for the `#tag` or `@list` being typed.
class _Suggestion {
  const _Suggestion(this.symbol, this.name, {this.tag, this.list});

  final String symbol;
  final String name;
  final Tag? tag;
  final TaskList? list;
}

/// The quick-add field: the most used surface in the app. As the user
/// types it recognises dates, times, repeats, priorities, tags and lists,
/// highlights them in the text and mirrors them in a row of chips. Tapping
/// a highlight keeps that fragment as plain text.
class QuickAddEditor extends ConsumerStatefulWidget {
  const QuickAddEditor({
    super.key,
    required this.addContext,
    this.variant = QuickAddVariant.composer,
    this.focusNode,
    this.autofocus = false,
    this.hint,
    this.shortcutHint,
  });

  final AddContext addContext;
  final QuickAddVariant variant;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? hint;

  /// Shown at the end edge of the inline row while it is not focused.
  final String? shortcutHint;

  @override
  ConsumerState<QuickAddEditor> createState() => _QuickAddEditorState();
}

class _QuickAddEditorState extends ConsumerState<QuickAddEditor> {
  final _controller = RecognisingController();
  late final FocusNode _focus = widget.focusNode ?? FocusNode();
  String _lastText = '';
  Set<String> _ignored = const {};
  ComposerPicks _picks = ComposerPicks.none;
  bool _focused = false;
  bool _busy = false;

  List<_Suggestion> _suggestions = const [];
  int _highlighted = 0;
  TextRange _token = TextRange.empty;

  bool get _inline => widget.variant == QuickAddVariant.inline;

  // Read once, so dispose can still reach it.
  late final AddRowRegistry _registry = ref.read(addRowRegistryProvider);

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
    _focus.addListener(_onFocus);
    _focused = _focus.hasFocus;
    if (_inline) _registry.add(_focus, context);
  }

  @override
  void dispose() {
    if (_inline) _registry.remove(_focus);
    _controller.removeListener(_onChanged);
    _focus.removeListener(_onFocus);
    if (widget.focusNode == null) _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocus() {
    if (_focused != _focus.hasFocus) {
      setState(() => _focused = _focus.hasFocus);
    }
    if (!_focus.hasFocus) _setSuggestions(const [], TextRange.empty);
  }

  void _onChanged() {
    final text = _controller.text;
    if (text != _lastText) {
      _lastText = text;
      // Cancelled fragments only make sense for the sentence they were in.
      if (text.trim().isEmpty) _ignored = const {};
      setState(() {});
    }
    _updateSuggestions();
  }

  QuickAddPreview _preview() => ref.read(quickAddProvider).preview(
        _controller.text,
        widget.addContext,
        picks: _picks,
        ignored: _ignored,
      );

  // ------------------------------------------------------------ recognition

  /// A tap inside a highlight keeps that fragment as text.
  void _onTap() {
    final selection = _controller.selection;
    if (!selection.isValid || !selection.isCollapsed) return;
    final offset = selection.baseOffset;
    for (final span in _preview().spans) {
      if (span.start < offset && offset < span.end) {
        _ignore([span]);
        return;
      }
    }
  }

  void _ignore(Iterable<RecognisedSpan> spans) {
    if (spans.isEmpty) return;
    setState(() => _ignored = {
          ..._ignored,
          for (final span in spans) normaliseForSearch(span.text),
        });
  }

  Iterable<RecognisedSpan> _spansOf(Set<SpanKind> kinds) =>
      _preview().spans.where((span) => kinds.contains(span.kind));

  static const _scheduleKinds = {
    SpanKind.date,
    SpanKind.time,
    SpanKind.recurrence,
    SpanKind.duration,
  };

  // ------------------------------------------------------------ suggestions

  void _updateSuggestions() {
    final text = _controller.text;
    final selection = _controller.selection;
    if (!_focus.hasFocus || !selection.isValid || !selection.isCollapsed) {
      _setSuggestions(const [], TextRange.empty);
      return;
    }
    final cursor = selection.baseOffset.clamp(0, text.length);
    var start = cursor;
    while (start > 0 && text[start - 1].trim().isNotEmpty) {
      start--;
    }
    final word = text.substring(start, cursor);
    if (word.isEmpty || (word[0] != '#' && word[0] != '@')) {
      _setSuggestions(const [], TextRange.empty);
      return;
    }
    final query = normaliseForSearch(word.substring(1));
    // A name typed out in full needs no suggestion.
    bool matches(String name) {
      final folded = normaliseForSearch(name);
      return folded != query && (query.isEmpty || folded.contains(query));
    }

    final found = <_Suggestion>[];
    if (word[0] == '#') {
      for (final tag in ref.read(tagsProvider).value ?? const <Tag>[]) {
        // A tag typed after # cannot contain a space.
        if (tag.name.contains(' ') || !matches(tag.name)) continue;
        found.add(_Suggestion('#', tag.name, tag: tag));
      }
    } else {
      final l10n = ref.read(l10nProvider);
      for (final list in ref.read(listsProvider).value ?? const <TaskList>[]) {
        if (list.archived) continue;
        final name = list.isInbox ? l10n.navInbox : list.name;
        if (matches(name)) found.add(_Suggestion('@', name, list: list));
      }
    }
    _setSuggestions(found.take(5).toList(), TextRange(start: start, end: cursor));
  }

  void _setSuggestions(List<_Suggestion> suggestions, TextRange token) {
    if (suggestions.isEmpty && _suggestions.isEmpty) return;
    setState(() {
      _suggestions = suggestions;
      _token = token;
      _highlighted = 0;
    });
  }

  void _apply(_Suggestion suggestion) {
    final text = _controller.text;
    if (!_token.isValid || _token.end > text.length) return;
    final after = text.substring(_token.end);
    final spaced = after.isEmpty || after[0].trim().isNotEmpty;
    final insert = '${suggestion.symbol}${suggestion.name}${spaced ? ' ' : ''}';
    final next = text.replaceRange(_token.start, _token.end, insert);
    final cursor = _token.start + insert.length + (spaced ? 0 : 1);
    _controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: cursor.clamp(0, next.length)),
    );
    _setSuggestions(const [], TextRange.empty);
    _focus.requestFocus();
  }

  void _moveHighlight(int by) {
    if (_suggestions.isEmpty) return;
    setState(() => _highlighted =
        (_highlighted + by) % _suggestions.length);
  }

  // ------------------------------------------------------------- submitting

  Future<void> _submit() async {
    if (_busy) return;
    final preview = _preview();
    if (preview.isBlank) return;
    _busy = true;
    _controller.clear();
    setState(() {
      _ignored = const {};
      _picks = ComposerPicks.none;
    });
    _focus.requestFocus();
    try {
      await ref.read(quickAddProvider).save(preview);
    } finally {
      _busy = false;
    }
    if (mounted) await askForNotificationsIfNeeded(context, ref);
  }

  Future<void> _onPastedLines(List<String> lines, TextEditingValue before) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final fmt = ref.read(fmtProvider);
    final count = lines.length;
    final all = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(fmt.digits(l10n.pasteManyTitle(count))),
        content: Text(fmt.digits(l10n.pasteManyBody(count))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.pasteManyOne),
          ),
          FilledButton(
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(fmt.digits(l10n.pasteManyAll(count))),
          ),
        ],
      ),
    );
    if (!mounted || all == null) {
      _focus.requestFocus();
      return;
    }
    if (all) {
      await ref
          .read(quickAddProvider)
          .saveLines(lines, widget.addContext, picks: _picks);
    } else {
      final joined = lines.join(' ');
      final text = before.text;
      final selection = before.selection.isValid
          ? before.selection
          : TextSelection.collapsed(offset: text.length);
      final next = text.replaceRange(selection.start, selection.end, joined);
      _controller.value = TextEditingValue(
        text: next,
        selection:
            TextSelection.collapsed(offset: selection.start + joined.length),
      );
    }
    _focus.requestFocus();
  }

  // ------------------------------------------------------------------ chips

  Future<void> _pickDate(QuickAddPreview preview) async {
    final chosen = await pickSchedule(context, initial: preview.schedule);
    if (chosen == null || !mounted) return;
    _ignore(_spansOf(_scheduleKinds));
    setState(() => _picks = _picks.copyWith(schedule: chosen));
    _focus.requestFocus();
  }

  Future<void> _pickReminders(QuickAddPreview preview) async {
    final chosen = await pickReminders(context,
        current: _picks.reminders ?? const [], schedule: preview.schedule);
    if (chosen == null || !mounted) return;
    setState(() => _picks = _picks.copyWith(reminders: chosen));
    _focus.requestFocus();
  }

  Future<void> _pickPriority(Offset anchor, QuickAddPreview preview) async {
    final chosen =
        await pickPriority(context, position: anchor, current: preview.priority);
    if (chosen == null || !mounted) return;
    _ignore(_spansOf({SpanKind.priority}));
    setState(() => _picks = _picks.copyWith(priority: chosen));
    _focus.requestFocus();
  }

  Future<void> _pickList(QuickAddPreview preview) async {
    final chosen = await pickList(context, currentListId: preview.listId);
    if (chosen == null || !mounted) return;
    _ignore(_spansOf({SpanKind.list}));
    setState(() => _picks = _picks.copyWith(listId: chosen.id));
    _focus.requestFocus();
  }

  Future<void> _pickTags(QuickAddPreview preview) async {
    final chosen = await pickTags(context, current: preview.tagIds.toSet());
    if (chosen == null || !mounted) return;
    // A recognised tag that was unticked stays in the text as plain words.
    final tags = ref.read(tagsByIdProvider);
    final keptNames = {
      for (final id in chosen) normaliseForSearch(tags[id]?.name ?? ''),
    };
    final newNames = {
      for (final name in preview.newTagNames) normaliseForSearch(name),
    };
    _ignore(_spansOf({SpanKind.tag}).where((span) {
      final name = normaliseForSearch(span.text.substring(1));
      return !keptNames.contains(name) && !newNames.contains(name);
    }));
    setState(() => _picks = _picks.copyWith(tagIds: chosen.toList()));
    _focus.requestFocus();
  }

  Future<void> _pickRepeat(Offset anchor, QuickAddPreview preview) async {
    final fmt = ref.read(fmtProvider);
    final l10n = AppLocalizations.of(context);
    final profile = ref.read(localeProfileProvider);
    final schedule = preview.schedule.date == null
        ? preview.schedule.copyWith(date: Opt(ref.read(todayProvider)))
        : preview.schedule;
    final presets = repeatPresets(schedule.date!,
        calendar: profile.calendar, profile: profile);
    final current = schedule.rule?.toRRule();
    final choice = await showActionMenu<int>(
      context,
      position: anchor,
      actions: [
        MenuAction(value: -1, label: l10n.repeatNone, checked: current == null),
        for (var i = 0; i < presets.length; i++)
          MenuAction(
            value: i,
            label: describeRecurrence(presets[i].rule,
                fmt: fmt, calendar: presets[i].calendar),
            checked: current == presets[i].rule.toRRule(),
          ),
      ],
    );
    if (choice == null || !mounted) return;
    _ignore(_spansOf(_scheduleKinds));
    setState(() => _picks = _picks.copyWith(
          schedule: choice < 0
              ? schedule.copyWith(rule: const Opt(null))
              : schedule.copyWith(
                  rule: Opt(presets[choice].rule),
                  calendar: presets[choice].calendar,
                  base: RepeatBase.dueDate),
        ));
    _focus.requestFocus();
  }

  Future<void> _pickDuration(Offset anchor, QuickAddPreview preview) async {
    final fmt = ref.read(fmtProvider);
    final l10n = AppLocalizations.of(context);
    final schedule = preview.schedule;
    final choice = await showActionMenu<int>(
      context,
      position: anchor,
      actions: [
        MenuAction(
            value: 0,
            label: l10n.noDuration,
            checked: schedule.durationMinutes == null),
        for (final minutes in durationPresets)
          MenuAction(
            value: minutes,
            label: fmt.duration(minutes),
            checked: schedule.durationMinutes == minutes,
          ),
      ],
    );
    if (choice == null || !mounted) return;
    _ignore(_spansOf(_scheduleKinds));
    setState(() => _picks = _picks.copyWith(
        schedule: schedule.copyWith(
            durationMinutes: Opt(choice == 0 ? null : choice))));
    _focus.requestFocus();
  }

  Future<void> _more(Offset anchor, QuickAddPreview preview) async {
    final l10n = AppLocalizations.of(context);
    final choice = await showActionMenu<int>(
      context,
      position: anchor,
      actions: [
        MenuAction(value: 0, label: l10n.fieldRepeat, icon: Ph.repeat),
        if (preview.schedule.minutes != null)
          MenuAction(
              value: 1, label: l10n.fieldDuration, icon: Ph.hourglassSimple),
      ],
    );
    if (choice == null || !mounted) return;
    if (choice == 0) {
      await _pickRepeat(anchor, preview);
    } else {
      await _pickDuration(anchor, preview);
    }
  }

  // ------------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = AppLocalizations.of(context);
    // Kept alive so names resolve as soon as they load.
    ref.watch(tagsProvider);
    ref.watch(listsProvider);
    ref.watch(settingsSensitiveProvider);

    final preview = _preview();
    _controller
      ..spans = preview.spans
      ..highlight = TextStyle(
        color: colors.onPrimaryContainer,
        backgroundColor: colors.primaryContainer,
      );

    final direction = Directionality.of(context);
    final field = TextField(
      key: const ValueKey('quick-add-field'),
      controller: _controller,
      focusNode: _focus,
      autofocus: widget.autofocus,
      minLines: 1,
      maxLines: _inline ? 3 : 4,
      style: type.body,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.done,
      textCapitalization: TextCapitalization.sentences,
      textDirection: contentDirection(_controller.text, direction),
      textAlign: interfaceStart(context),
      inputFormatters: [
        _LineBreaks(onEnter: _submit, onLines: _onPastedLines),
      ],
      decoration: InputDecoration(
        hintText: widget.hint ?? l10n.addTaskHint,
        filled: false,
        isCollapsed: _inline,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: _inline
            ? EdgeInsets.symmetric(
                vertical: (ref.watch(rowMetricsProvider).minHeight - 24) / 2)
            : null,
      ),
      onTap: _onTap,
      // Without this, "done" would take the focus away; the field stays
      // ready for the next task.
      onEditingComplete: () {},
      onSubmitted: (_) => _submit(),
      onTapOutside: _inline ? (_) {} : null,
    );

    final keyed = CallbackShortcuts(
      bindings: {
        if (_suggestions.isNotEmpty) ...{
          const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
              _moveHighlight(1),
          const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
              _moveHighlight(-1),
          const SingleActivator(LogicalKeyboardKey.enter): () =>
              _apply(_suggestions[_highlighted]),
          const SingleActivator(LogicalKeyboardKey.tab): () =>
              _apply(_suggestions[_highlighted]),
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              _setSuggestions(const [], TextRange.empty),
        },
      },
      child: field,
    );

    final suggestions = _suggestions.isEmpty
        ? null
        : _SuggestionList(
            suggestions: _suggestions,
            highlighted: _highlighted,
            onPick: _apply,
          );

    final chips = _ChipRow(
      preview: preview,
      picks: _picks,
      onDate: () => _pickDate(preview),
      onReminders: () => _pickReminders(preview),
      onPriority: (anchor) => _pickPriority(anchor, preview),
      onList: () => _pickList(preview),
      onTags: () => _pickTags(preview),
      onRepeat: (anchor) => _pickRepeat(anchor, preview),
      onMore: (anchor) => _more(anchor, preview),
    );

    if (_inline) {
      return _InlineFrame(
        focused: _focused,
        field: keyed,
        shortcutHint: _focused || _controller.text.isNotEmpty
            ? null
            : widget.shortcutHint,
        below: _focused || _controller.text.isNotEmpty
            ? [?suggestions, chips]
            : const [],
      );
    }

    final spans = preview.spans;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: keyed),
            ListenableBuilder(
              listenable: _controller,
              builder: (context, _) => IconButton.filled(
                key: const ValueKey('quick-add-send'),
                tooltip: l10n.actionAdd,
                onPressed: _controller.text.trim().isEmpty ? null : _submit,
                // The app-wide icon button theme sets a muted foreground,
                // which would put a grey arrow on the accent fill.
                style: IconButton.styleFrom(
                    foregroundColor: context.colors.onPrimary),
                icon: const AppIcon(Ph.arrowUp, size: 20),
              ),
            ),
          ],
        ),
        if (spans.isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: Space.x2),
            child: Text(
              l10n.recognisedHint(_hintKind(spans.last.kind)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: type.caption.copyWith(color: colors.inkFaint),
            ),
          ),
        ?suggestions,
        chips,
      ],
    );
  }

  static String _hintKind(SpanKind kind) => switch (kind) {
        SpanKind.date => 'day',
        SpanKind.time => 'clock',
        SpanKind.recurrence => 'recurrence',
        SpanKind.duration => 'length',
        SpanKind.priority => 'priority',
        SpanKind.tag => 'tag',
        SpanKind.list => 'list',
      };
}

/// Rebuilds the editor when a setting that changes recognition does.
final settingsSensitiveProvider = Provider<Object>((ref) {
  final profile = ref.watch(localeProfileProvider);
  final settings = ref.watch(settingsProvider);
  return Object.hash(profile, settings.smartRecognition,
      settings.keepRecognisedText, settings.defaultDate, settings.defaultListId);
});

/// The inline row's frame: a plus tile where a checkbox would be, the field,
/// and once focused, the suggestions and chips under it.
class _InlineFrame extends ConsumerWidget {
  const _InlineFrame({
    required this.focused,
    required this.field,
    required this.below,
    this.shortcutHint,
  });

  final bool focused;
  final Widget field;
  final List<Widget> below;
  final String? shortcutHint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final metrics = ref.watch(rowMetricsProvider);
    final size = LayoutSize.of(context);
    final startPad = size.gutter - metrics.tileInset;
    final textStart = metrics.tileTarget + Space.x3 - metrics.tileInset;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
          Space.x2, Space.x1, Space.x2, Space.x1),
      child: AnimatedContainer(
        duration: Motion.of(context, Motion.fast),
        decoration: BoxDecoration(
          color: focused ? colors.surface : Colors.transparent,
          borderRadius: Radii.cardAll,
          border: Border.all(
            color: focused ? colors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        padding: EdgeInsetsDirectional.only(
          start: (startPad - Space.x2 - 2).clamp(0, double.infinity),
          end: size.gutter - Space.x2 - 2,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SizedBox.square(
                  dimension: metrics.tileTarget,
                  child: Center(
                    child: SizedBox.square(
                      dimension: TileCheckbox.size,
                      child: Center(
                        child: AppIcon(
                          Ph.plus,
                          size: 18,
                          color: focused ? colors.primary : colors.inkFaint,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: Space.x3 - metrics.tileInset),
                Expanded(child: field),
                if (shortcutHint != null)
                  Text(
                    shortcutHint!,
                    textDirection: TextDirection.ltr,
                    style: context.type.caption.copyWith(color: colors.inkFaint),
                  ),
              ],
            ),
            if (below.isNotEmpty)
              Padding(
                padding: EdgeInsetsDirectional.only(
                    start: textStart, bottom: Space.x2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: below,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionList extends StatelessWidget {
  const _SuggestionList({
    required this.suggestions,
    required this.highlighted,
    required this.onPick,
  });

  final List<_Suggestion> suggestions;
  final int highlighted;
  final ValueChanged<_Suggestion> onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.x2),
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: Radii.cardAll,
          side: BorderSide(color: colors.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < suggestions.length; i++)
              InkWell(
                onTap: () => onPick(suggestions[i]),
                child: Container(
                  color: i == highlighted ? colors.surfaceAlt : null,
                  constraints: const BoxConstraints(minHeight: 40),
                  padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: Space.x3),
                  child: Row(
                    children: [
                      if (suggestions[i].list != null)
                        ListBadge(list: suggestions[i].list!, size: 16)
                      else
                        AppIcon(Ph.hash,
                            size: 16,
                            color: tileColorOf(
                                colors, suggestions[i].tag?.color)),
                      const SizedBox(width: Space.x2),
                      Expanded(
                        child: Text(
                          suggestions[i].name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.body,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The chips under the field: Date, Priority, List, Tags and an overflow
/// for Repeat and Duration. Each mirrors what was typed and opens the same
/// picker the task detail uses.
class _ChipRow extends ConsumerWidget {
  const _ChipRow({
    required this.preview,
    required this.picks,
    required this.onDate,
    required this.onReminders,
    required this.onPriority,
    required this.onList,
    required this.onTags,
    required this.onRepeat,
    required this.onMore,
  });

  final QuickAddPreview preview;
  final ComposerPicks picks;
  final VoidCallback onDate;
  final VoidCallback onReminders;
  final ValueChanged<Offset> onPriority;
  final VoidCallback onList;
  final VoidCallback onTags;
  final ValueChanged<Offset> onRepeat;
  final ValueChanged<Offset> onMore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final fmt = ref.watch(fmtProvider);
    final today = ref.watch(todayProvider);
    final lists = ref.watch(listsByIdProvider);
    final tags = ref.watch(tagsByIdProvider);
    final kinds = {for (final span in preview.spans) span.kind};
    final schedule = preview.schedule;
    final list = lists[preview.listId];

    bool recognised(Set<SpanKind> wanted) => kinds.any(wanted.contains);

    final tagNames = [
      for (final id in preview.tagIds)
        if (tags[id] != null) tags[id]!.name,
      ...preview.newTagNames,
    ];

    final chips = <Widget>[
      FieldChip(
        key: const ValueKey('quick-add-date'),
        dense: true,
        icon: Ph.calendarBlank,
        label: schedule.date == null
            ? l10n.fieldDate
            : scheduleLabel(schedule, fmt, today),
        active: schedule.date != null,
        highlighted: picks.schedule == null &&
            recognised({SpanKind.date, SpanKind.time, SpanKind.duration}),
        onTap: onDate,
      ),
      if (picks.reminders != null || schedule.date != null)
        FieldChip(
          key: const ValueKey('quick-add-reminders'),
          dense: true,
          icon: Ph.bellSimple,
          label: picks.reminders == null
              ? l10n.fieldReminders
              : remindersSummary(picks.reminders!,
                  fmt: fmt,
                  l10n: l10n,
                  today: today,
                  allDay: schedule.minutes == null,
                  allDayMinutes: ref.watch(settingsProvider
                      .select((s) => s.allDayReminderMinutes))),
          active: picks.reminders?.isNotEmpty ?? false,
          onTap: onReminders,
        ),
      if (schedule.repeats)
        Builder(
          builder: (context) => FieldChip(
            dense: true,
            icon: Ph.repeat,
            label: describeRecurrence(schedule.rule!,
                fmt: fmt,
                calendar: schedule.calendar,
                fromCompletion: schedule.base == RepeatBase.completion),
            active: true,
            highlighted:
                picks.schedule == null && recognised({SpanKind.recurrence}),
            onTap: () => onRepeat(menuAnchorOf(context)),
          ),
        ),
      Builder(
        builder: (context) => FieldChip(
          key: const ValueKey('quick-add-priority'),
          dense: true,
          icon: preview.priority.icon,
          iconColor: preview.priority == Priority.none
              ? null
              : preview.priority.color(colors),
          label: preview.priority == Priority.none
              ? l10n.priorityLabel
              : preview.priority.label(l10n),
          active: preview.priority != Priority.none,
          highlighted:
              picks.priority == null && recognised({SpanKind.priority}),
          onTap: () => onPriority(menuAnchorOf(context)),
        ),
      ),
      if (list != null)
        FieldChip(
          key: const ValueKey('quick-add-list'),
          dense: true,
          leading: ListBadge(list: list, size: 16),
          label: list.isInbox ? l10n.navInbox : list.name,
          active: true,
          highlighted: picks.listId == null && recognised({SpanKind.list}),
          onTap: onList,
        ),
      FieldChip(
        key: const ValueKey('quick-add-tags'),
        dense: true,
        icon: Ph.hash,
        label: tagNames.isEmpty ? l10n.fieldTags : fmt.list(tagNames),
        active: tagNames.isNotEmpty,
        highlighted: recognised({SpanKind.tag}),
        onTap: onTags,
      ),
      Builder(
        builder: (context) => FieldChip(
          dense: true,
          icon: Ph.dotsThree,
          label: '',
          tooltip: l10n.actionMore,
          onTap: () => onMore(menuAnchorOf(context)),
        ),
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: Space.x1),
      child: Row(
        children: [
          for (var i = 0; i < chips.length; i++) ...[
            if (i > 0) const SizedBox(width: Space.x2),
            chips[i],
          ],
        ],
      ),
    );
  }
}
