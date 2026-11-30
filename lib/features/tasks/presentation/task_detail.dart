import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/app_icon.dart';
import '../../../core/design/widgets/dialogs.dart';
import '../../../core/design/widgets/field_chip.dart';
import '../../../core/design/widgets/tile_checkbox.dart';
import '../../../core/l10n/calendar/calendar_system.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/platform/link_opener.dart';
import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../dates/presentation/date_picker.dart';
import '../../lists/presentation/list_badge.dart';
import '../../reminders/presentation/notification_permission.dart';
import '../../reminders/presentation/reminder_editor.dart';
import '../../settings/application/settings_controller.dart';
import '../application/task_actions.dart';
import '../application/task_providers.dart';
import '../application/task_ui_state.dart';
import '../domain/recurrence.dart';
import '../domain/schedule.dart';
import '../domain/task.dart';
import '../domain/task_repository.dart';
import 'pickers.dart';
import 'recurrence_text.dart';
import 'schedule_menu.dart';
import 'task_commands.dart';
import 'task_style.dart';

/// A task's details: the bottom sheet on phones and the third pane on wide
/// windows. Edits save as you type; there is no Save button.
class TaskDetail extends ConsumerStatefulWidget {
  const TaskDetail({
    super.key,
    required this.taskId,
    this.scrollController,
    this.onClose,
  });

  final String taskId;
  final ScrollController? scrollController;

  /// Shows a close button when set (the pane); a sheet is dragged away.
  final VoidCallback? onClose;

  @override
  ConsumerState<TaskDetail> createState() => _TaskDetailState();
}

class _TaskDetailState extends ConsumerState<TaskDetail> {
  static const _debounce = Duration(milliseconds: 400);

  final _title = TextEditingController();
  final _notes = TextEditingController();
  final _titleFocus = FocusNode();
  final _notesFocus = FocusNode();
  final _subtaskField = TextEditingController();
  final _subtaskFocus = FocusNode();
  Timer? _titleTimer;
  Timer? _notesTimer;
  bool _editingNotes = false;
  bool _seeded = false;

  // Captured so pending edits can still be saved while disposing.
  late final TaskActions _actions = ref.read(taskActionsProvider);

  @override
  void initState() {
    super.initState();
    _notesFocus.addListener(() {
      if (!_notesFocus.hasFocus && _editingNotes) {
        _flushNotes();
        setState(() => _editingNotes = false);
      }
    });
    _titleFocus.addListener(() {
      if (!_titleFocus.hasFocus) _flushTitle();
    });
  }

  @override
  void dispose() {
    _flushTitle();
    _flushNotes();
    _title.dispose();
    _notes.dispose();
    _titleFocus.dispose();
    _notesFocus.dispose();
    _subtaskField.dispose();
    _subtaskFocus.dispose();
    super.dispose();
  }

  void _flushTitle() {
    if (_titleTimer?.isActive ?? false) {
      _titleTimer!.cancel();
      _saveTitle();
    }
  }

  void _flushNotes() {
    if (_notesTimer?.isActive ?? false) {
      _notesTimer!.cancel();
      _saveNotes();
    }
  }

  void _saveTitle() {
    final text = _title.text.trim();
    if (text.isNotEmpty) _actions.rename(widget.taskId, text);
  }

  void _saveNotes() => _actions.setNotes(widget.taskId, _notes.text);

  /// Brings the fields in line with the stored task unless the user is in
  /// the middle of typing in them.
  void _sync(Task task) {
    if (!_seeded || (!_titleFocus.hasFocus && _title.text != task.title)) {
      if (!(_titleTimer?.isActive ?? false)) _title.text = task.title;
    }
    if (!_seeded || (!_notesFocus.hasFocus && _notes.text != task.notes)) {
      if (!(_notesTimer?.isActive ?? false)) _notes.text = task.notes;
    }
    _seeded = true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final type = context.type;
    final async = ref.watch(taskProvider(widget.taskId));
    final item = async.value;

    if (item == null) {
      return Center(
        child: async.isLoading
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.all(Space.x8),
                child: Text(
                  l10n.taskNotFound,
                  textAlign: TextAlign.center,
                  style: type.body.copyWith(color: colors.inkMuted),
                ),
              ),
      );
    }

    final task = item.task;
    _sync(task);
    final fmt = ref.watch(fmtProvider);
    final today = ref.watch(todayProvider);
    final minutesNow = ref.watch(minutesNowProvider);
    final lists = ref.watch(listsByIdProvider);
    final tags = ref.watch(tagsByIdProvider);
    final list = lists[task.listId];
    final overdue = task.isOverdue(today, minutesNow);
    final trashed = task.isDeleted;
    final direction = Directionality.of(context);

    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsetsDirectional.fromSTEB(
          Space.x4, Space.x2, Space.x4, Space.x8),
      children: [
        if (task.parentId != null) _ParentLink(parentId: task.parentId!),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: TileCheckbox(
                state: task.tileState,
                ringColor: task.priority.color(colors),
                targetSize: 40,
                semanticLabel: task.isClosed
                    ? l10n.actionReopen
                    : l10n.actionComplete,
                onChanged:
                    trashed ? null : (_) => toggleTask(context, ref, task),
              ),
            ),
            const SizedBox(width: Space.x1),
            Expanded(
              child: TextField(
                controller: _title,
                focusNode: _titleFocus,
                readOnly: trashed,
                maxLines: null,
                textInputAction: TextInputAction.done,
                textCapitalization: TextCapitalization.sentences,
                textDirection: contentDirection(_title.text, direction),
                textAlign: interfaceStart(context),
                style: type.titleM.copyWith(
                  color: task.isClosed ? colors.inkMuted : colors.ink,
                  decoration:
                      task.isDone ? TextDecoration.lineThrough : null,
                  decorationColor: colors.inkFaint,
                ),
                decoration: InputDecoration(
                  hintText: l10n.taskTitleHint,
                  filled: false,
                  isCollapsed: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
                onChanged: (_) {
                  _titleTimer?.cancel();
                  _titleTimer = Timer(_debounce, _saveTitle);
                  setState(() {}); // direction may follow the first letter
                },
                onSubmitted: (_) => _flushTitle(),
              ),
            ),
            if (!trashed)
              Builder(
                builder: (context) => IconButton(
                  tooltip: l10n.actionMore,
                  onPressed: () => showTaskMenu(
                    context,
                    ref,
                    item: item,
                    position: menuAnchorOf(context),
                  ),
                  icon: const AppIcon(Ph.dotsThree),
                ),
              ),
            if (widget.onClose != null)
              IconButton(
                tooltip: l10n.actionClose,
                onPressed: widget.onClose,
                icon: const AppIcon(Ph.x),
              ),
          ],
        ),
        const SizedBox(height: Space.x2),
        Wrap(
          spacing: Space.x2,
          runSpacing: Space.x2,
          children: [
            FieldChip(
              key: const ValueKey('detail-date'),
              icon: Ph.calendarBlank,
              label: task.dueDate == null
                  ? l10n.fieldDate
                  : scheduleLabel(Schedule.of(task), fmt, today),
              active: task.dueDate != null,
              color: overdue ? colors.pomegranate : null,
              onTap: trashed
                  ? null
                  : () => scheduleWithPicker(context, ref, [task.id]),
            ),
            if (!trashed && !task.isNote) _RemindersChip(task: task),
            if (task.isRecurring)
              FieldChip(
                icon: Ph.repeat,
                label: describeRecurrence(
                  RecurrenceRule.parse(task.rrule) ??
                      const RecurrenceRule(frequency: Frequency.daily),
                  fmt: fmt,
                  calendar: task.repeatCalendar ?? CalendarKind.gregorian,
                  fromCompletion: task.repeatBase == RepeatBase.completion,
                ),
                active: true,
                onTap: trashed
                    ? null
                    : () => scheduleWithPicker(context, ref, [task.id]),
              ),
            Builder(
              builder: (context) => FieldChip(
                icon: task.priority.icon,
                iconColor: task.priority.color(colors),
                label: task.priority == Priority.none
                    ? l10n.priorityLabel
                    : task.priority.label(l10n),
                active: task.priority != Priority.none,
                onTap: trashed
                    ? null
                    : () async {
                        final priority = await pickPriority(context,
                            position: menuAnchorOf(context),
                            current: task.priority);
                        if (priority != null) {
                          await _actions.setPriority([task.id], priority);
                        }
                      },
              ),
            ),
            if (list != null)
              FieldChip(
                leading: ListBadge(list: list, size: 16),
                label: list.isInbox ? l10n.navInbox : list.name,
                active: true,
                onTap: trashed
                    ? null
                    : () => moveTasksWithPicker(context, ref, [task.id],
                        currentListId: task.listId),
              ),
            for (final tagId in item.tagIds)
              if (tags[tagId] != null)
                FieldChip(
                  icon: Ph.hash,
                  iconColor: tileColorOf(colors, tags[tagId]!.color),
                  label: tags[tagId]!.name,
                  active: true,
                  onTap: trashed
                      ? null
                      : () => editTagsWithPicker(context, ref, item),
                ),
            if (item.tagIds.isEmpty && !trashed)
              FieldChip(
                icon: Ph.hash,
                label: l10n.fieldTags,
                onTap: () => editTagsWithPicker(context, ref, item),
              ),
          ],
        ),
        const SizedBox(height: Space.x6),
        _SectionLabel(l10n.notesLabel),
        const SizedBox(height: Space.x1),
        _buildNotes(context, task, trashed),
        const SizedBox(height: Space.x6),
        _Subtasks(
          parent: item,
          controller: _subtaskField,
          focusNode: _subtaskFocus,
          readOnly: trashed,
        ),
        const SizedBox(height: Space.x6),
        Text(
          [
            l10n.createdOn(fmt.shortFullDate(_localDay(task.createdAt))),
            if (task.completedAt != null)
              l10n.completedOn(
                  fmt.shortFullDate(_localDay(task.completedAt!))),
            if (task.deletedAt != null)
              l10n.deletedOn(fmt.shortFullDate(_localDay(task.deletedAt!))),
          ].join('\n'),
          style: type.caption.copyWith(color: colors.inkFaint),
        ),
      ],
    );
  }

  Widget _buildNotes(BuildContext context, Task task, bool readOnly) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final type = context.type;
    final direction = Directionality.of(context);

    if (_editingNotes && !readOnly) {
      return TextField(
        controller: _notes,
        focusNode: _notesFocus,
        autofocus: true,
        maxLines: null,
        minLines: 3,
        style: type.body,
        textCapitalization: TextCapitalization.sentences,
        textDirection: contentDirection(_notes.text, direction),
        textAlign: interfaceStart(context),
        decoration: InputDecoration(hintText: l10n.notesHint),
        onChanged: (_) {
          _notesTimer?.cancel();
          _notesTimer = Timer(_debounce, _saveNotes);
        },
      );
    }

    final text = task.notes.trim();
    void edit() {
      if (readOnly) return;
      setState(() => _editingNotes = true);
    }

    if (text.isEmpty) {
      return Semantics(
        button: true,
        child: InkWell(
          onTap: readOnly ? null : edit,
          borderRadius: Radii.buttonAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.x3),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                l10n.notesHint,
                style: type.body.copyWith(color: colors.inkFaint),
              ),
            ),
          ),
        ),
      );
    }

    return InkWell(
      onTap: readOnly ? null : edit,
      borderRadius: Radii.buttonAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.x1),
        child: Directionality(
          // Notes take their direction from what was written.
          textDirection: contentDirection(text, direction),
          child: MarkdownBody(
            data: text,
            softLineBreak: true,
            styleSheet: _markdownStyle(context),
            // Notes never load anything from the network.
            imageBuilder: (uri, title, alt) =>
                Text(alt ?? uri.toString(), style: type.bodyS),
            onTapLink: (text, href, title) {
              final uri = href == null ? null : Uri.tryParse(href);
              if (uri != null) ref.read(linkOpenerProvider).open(uri);
            },
          ),
        ),
      ),
    );
  }

  MarkdownStyleSheet _markdownStyle(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
      p: type.body,
      a: type.body.copyWith(color: colors.primary),
      h1: type.titleL,
      h2: type.titleM,
      h3: type.titleM,
      code: type.bodyS.copyWith(
        backgroundColor: colors.surfaceAlt,
        fontFamily: type.bodyS.fontFamily,
      ),
      codeblockDecoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: Radii.buttonAll,
      ),
      blockquoteDecoration: BoxDecoration(
        border: BorderDirectional(
            start: BorderSide(color: colors.outline, width: 3)),
      ),
      // The style sheet only takes physical insets; symmetric padding reads
      // the same in both directions.
      blockquotePadding: const EdgeInsets.symmetric(horizontal: Space.x3),
      listBullet: type.body.copyWith(color: colors.inkMuted),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.outline)),
      ),
    );
  }

  /// The local calendar day of a UTC instant, for display only.
  static Day _localDay(DateTime instant) =>
      Day.fromDateTime(instant.toLocal());
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text, {this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      header: true,
      child: Row(
        children: [
          Text(text,
              style: context.type.label.copyWith(color: colors.inkMuted)),
          if (trailing != null) ...[
            const SizedBox(width: Space.x2),
            Text(trailing!,
                style: context.type.label.tabular
                    .copyWith(color: colors.inkFaint)),
          ],
        ],
      ),
    );
  }
}

class _ParentLink extends ConsumerWidget {
  const _ParentLink({required this.parentId});

  final String parentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parent = ref.watch(taskProvider(parentId)).value;
    if (parent == null) return const SizedBox.shrink();
    final colors = context.colors;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: colors.inkMuted,
          padding: const EdgeInsets.symmetric(horizontal: Space.x2),
          minimumSize: const Size(0, 32),
        ),
        onPressed: () => ref.read(openTaskProvider.notifier).open(parentId),
        icon: const AppIcon(Ph.arrowBendLeftUp, size: 14),
        label: Text(
          parent.task.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

class _Subtasks extends ConsumerWidget {
  const _Subtasks({
    required this.parent,
    required this.controller,
    required this.focusNode,
    required this.readOnly,
  });

  final TaskItem parent;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool readOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final type = context.type;
    final fmt = ref.watch(fmtProvider);
    final children = [
      ...ref.watch(tasksProvider(TaskQuery(parentId: parent.id))).value ??
          const <TaskItem>[]
    ]..sort((a, b) => a.task.position.compareTo(b.task.position));
    final direction = Directionality.of(context);

    Future<void> add() async {
      final text = controller.text;
      if (text.trim().isEmpty) return;
      controller.clear();
      focusNode.requestFocus();
      final created =
          await ref.read(taskActionsProvider).addSubtask(parent.task, text);
      if (created == null && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.maxDepthReached)));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionLabel(
          l10n.subtasksLabel,
          trailing: children.isEmpty
              ? null
              : fmt.fraction(parent.subtaskDone, parent.subtaskTotal),
        ),
        const SizedBox(height: Space.x1),
        for (final child in children)
          InkWell(
            borderRadius: Radii.buttonAll,
            onTap: () => ref.read(openTaskProvider.notifier).open(child.id),
            child: Row(
              children: [
                TileCheckbox(
                  state: child.task.tileState,
                  ringColor: child.task.priority.color(colors),
                  targetSize: 40,
                  semanticLabel: child.task.title,
                  onChanged: readOnly
                      ? null
                      : (_) => toggleTask(context, ref, child.task),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: Space.x2),
                    child: Text(
                      child.task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection:
                          contentDirection(child.task.title, direction),
                      textAlign: interfaceStart(context),
                      style: type.body.copyWith(
                        color: child.task.isClosed
                            ? colors.inkMuted
                            : colors.ink,
                        decoration: child.task.isDone
                            ? TextDecoration.lineThrough
                            : null,
                        decorationColor: colors.inkFaint,
                      ),
                    ),
                  ),
                ),
                if (child.hasSubtasks)
                  Padding(
                    padding:
                        const EdgeInsetsDirectional.only(start: Space.x2),
                    child: Text(
                      fmt.fraction(child.subtaskDone, child.subtaskTotal),
                      style: type.bodyS.tabular
                          .copyWith(color: colors.inkMuted),
                    ),
                  ),
                const SizedBox(width: Space.x1),
                AppIcon(Ph.caretRight, size: 14, color: colors.inkFaint),
                const SizedBox(width: Space.x1),
              ],
            ),
          ),
        if (!readOnly)
          Row(
            children: [
              SizedBox.square(
                dimension: 40,
                child: Center(
                  child: AppIcon(Ph.plus, size: 18, color: colors.inkFaint),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  style: type.body,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    hintText: l10n.addSubtaskHint,
                    filled: false,
                    isCollapsed: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: Space.x3),
                  ),
                  onSubmitted: (_) => add(),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// The task's reminders in words; opens the reminder editor.
class _RemindersChip extends ConsumerWidget {
  const _RemindersChip({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(fmtProvider);
    final today = ref.watch(todayProvider);
    final allDayMinutes =
        ref.watch(settingsProvider.select((s) => s.allDayReminderMinutes));
    final all = ref.watch(remindersProvider(task.id)).value ?? const [];
    final specs = [
      for (final r in all)
        if (r.kind != ReminderKind.snooze) r.spec,
    ];
    return FieldChip(
      key: const ValueKey('detail-reminders'),
      icon: specs.isEmpty ? Ph.bellSimple : Ph.bellSimpleRinging,
      label: specs.isEmpty
          ? l10n.fieldReminders
          : remindersSummary(specs,
              fmt: fmt,
              l10n: l10n,
              today: today,
              allDay: task.dueMinutes == null,
              allDayMinutes: allDayMinutes),
      active: specs.isNotEmpty,
      onTap: () async {
        final picked = await pickReminders(context,
            current: specs, schedule: Schedule.of(task));
        if (picked == null) return;
        await ref.read(taskActionsProvider).setReminders(task.id, picked);
        if (context.mounted) await askForNotificationsIfNeeded(context, ref);
      },
    );
  }
}
