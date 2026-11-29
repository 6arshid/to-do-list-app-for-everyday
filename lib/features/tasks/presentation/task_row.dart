import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/app_icon.dart';
import '../../../core/design/widgets/tile_checkbox.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/providers.dart';
import '../../lists/presentation/list_badge.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/domain/app_settings.dart';
import '../application/task_actions.dart';
import '../application/task_providers.dart';
import '../application/task_ui_state.dart';
import '../domain/task.dart';
import '../domain/task_view.dart';
import 'schedule_menu.dart';
import 'task_commands.dart';
import 'task_style.dart';

/// Where a row shows the task's time of day.
enum TimePlacement {
  /// In the metadata line under the title.
  meta,

  /// Before the title, for groups ordered by time.
  leading,
}

/// One task in a list: tile, title (two lines at most), a metadata line,
/// and the date at the end edge when the surrounding group does not already
/// imply it. Rows are flat, separated by space and an inset hairline.
class TaskRow extends ConsumerWidget {
  const TaskRow({
    super.key,
    required this.row,
    this.identity,
    this.showList = false,
    this.showDate = true,
    this.timePlacement = TimePlacement.meta,
    this.trashed = false,
    this.neighbours = const RowNeighbours(),
    this.onRangeSelect,
    this.showDivider = true,
    this.longPressSelects = true,
  });

  final TaskRowModel row;

  /// The id the row keeps its state under: the task's own, or the task a
  /// lingering completed copy stands in for. Defaults to the task's id.
  final String? identity;

  /// Smart views name the list each task lives in.
  final bool showList;
  final bool showDate;
  final TimePlacement timePlacement;

  /// The row is in the Trash: read-only, offers restore.
  final bool trashed;
  final RowNeighbours neighbours;

  /// Shift-click: select from the anchor to this row.
  final ValueChanged<String>? onRangeSelect;
  final bool showDivider;

  /// Whether a long press on touch selects the row. False where the list
  /// uses the same press to pick the row up for reordering; there, a press
  /// that ends without moving selects instead.
  final bool longPressSelects;

  static const double indentStep = 24;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final type = context.type;
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(fmtProvider);
    final today = ref.watch(todayProvider);
    final minutesNow = ref.watch(minutesNowProvider);
    final metrics = ref.watch(rowMetricsProvider);
    final idiom = ref.watch(inputIdiomProvider);
    final selection = ref.watch(selectionProvider);
    final isOpen = ref.watch(openTaskProvider) == row.id;
    final lists = ref.watch(listsByIdProvider);
    final tags = ref.watch(tagsByIdProvider);
    final size = LayoutSize.of(context);

    final item = row.item;
    final task = item.task;
    final selected = selection.contains(task.id);
    final selecting = selection.isNotEmpty;
    final closed = task.isClosed;
    final overdue = task.isOverdue(today, minutesNow);
    final list = lists[task.listId];
    final interfaceDirection = Directionality.of(context);

    void toggleSelection() =>
        ref.read(selectionProvider.notifier).toggle(task.id);

    void menuAt(Offset position) => showTaskMenu(
          context,
          ref,
          item: item,
          position: position,
          neighbours: neighbours,
          trashed: trashed,
        );

    void onTap() {
      final keyboard = HardwareKeyboard.instance;
      if (idiom == InputIdiom.pointer && keyboard.isControlPressed) {
        toggleSelection();
      } else if (idiom == InputIdiom.pointer &&
          keyboard.isShiftPressed &&
          onRangeSelect != null) {
        onRangeSelect!(task.id);
      } else if (selecting) {
        toggleSelection();
      } else if (trashed) {
        menuAt(_centerOf(context));
      } else {
        ref.read(openTaskProvider.notifier).open(task.id);
      }
    }

    // ---- title
    final titleStyle = type.taskTitle.copyWith(
      color: closed || row.projected ? colors.inkMuted : colors.ink,
      decoration: task.isDone ? TextDecoration.lineThrough : null,
      decorationColor: colors.inkFaint,
    );
    final title = Text(
      task.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textDirection: contentDirection(task.title, interfaceDirection),
      textAlign: interfaceStart(context),
      style: titleStyle,
    );

    // ---- metadata line
    // Built from separate widgets, not one rich text: a paragraph that mixes
    // several inline widgets with right-to-left text places them in the
    // wrong slots. A row lays each piece out in reading order by itself.
    final metaStyle = type.bodyS.copyWith(color: colors.inkMuted);
    final meta = <Widget>[];
    void gap([double width = Space.x2]) {
      if (meta.isNotEmpty) meta.add(SizedBox(width: width));
    }

    void icon(IconData data, {Color? color, double size = 14}) {
      gap();
      meta.add(AppIcon(data, size: size, color: color ?? colors.inkMuted));
    }

    void text(String value, {Color? color}) {
      meta.add(Text(
        value,
        maxLines: 1,
        softWrap: false,
        style: color == null ? metaStyle : metaStyle.copyWith(color: color),
      ));
    }

    if (task.dueMinutes != null &&
        task.dueDate != null &&
        timePlacement == TimePlacement.meta) {
      gap();
      text(fmt.time(task.dueMinutes!),
          color: overdue ? colors.pomegranate : null);
    }
    if (showList && list != null) {
      gap();
      meta.add(list.isInbox
          ? AppIcon(Ph.tray, size: 13, color: colors.inkMuted)
          : ColorDot(color: tileColorOf(colors, list.color), size: 8));
      meta.add(const SizedBox(width: 5));
      text(list.isInbox ? l10n.navInbox : list.name);
    }
    for (final tagId in item.tagIds) {
      final tag = tags[tagId];
      if (tag == null) continue;
      icon(Ph.hash, color: tileColorOf(colors, tag.color), size: 13);
      text(tag.name);
    }
    if (task.isRecurring) icon(Ph.repeat);
    if (item.reminderCount > 0) icon(Ph.bell);
    if (task.notes.trim().isNotEmpty) icon(Ph.textAlignLeft);
    if (item.attachmentCount > 0) icon(Ph.paperclip);
    if (item.hasSubtasks) {
      icon(Ph.treeStructure);
      meta.add(const SizedBox(width: 3));
      text(fmt.fraction(item.subtaskDone, item.subtaskTotal));
    }

    // ---- end edge
    final trailing = <Widget>[
      if (task.pinned)
        Padding(
          padding: const EdgeInsetsDirectional.only(start: Space.x2),
          child: AppIcon(Ph.pushPin, size: 14, color: colors.inkFaint),
        ),
      if (showDate && task.dueDate != null)
        Padding(
          padding: const EdgeInsetsDirectional.only(start: Space.x2),
          child: _RowDate(
            text: fmt.rowDate(task.dueDate!, today: today),
            color: overdue ? colors.pomegranate : colors.inkMuted,
          ),
        ),
      if (row.hasChildren)
        Padding(
          padding: const EdgeInsetsDirectional.only(start: Space.x1),
          child: _CollapseButton(
            collapsed: row.collapsed,
            onPressed: () =>
                ref.read(collapsedTasksProvider.notifier).toggle(task.id),
          ),
        ),
    ];

    final leadingTime = timePlacement == TimePlacement.leading &&
            task.dueMinutes != null
        ? Padding(
            padding: const EdgeInsetsDirectional.only(end: Space.x3),
            child: Text(
              fmt.time(task.dueMinutes!),
              style: type.body.tabular.copyWith(
                color: overdue ? colors.pomegranate : colors.inkMuted,
              ),
            ),
          )
        : null;

    final startPad = size.gutter - Space.x2 - metrics.tileInset;
    final textStart = Space.x3 - metrics.tileInset;

    Widget content = Padding(
      padding: EdgeInsetsDirectional.only(
        start: (startPad < 0 ? 0 : startPad) + row.depth * indentStep,
        end: size.gutter - Space.x2,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: metrics.minHeight,
            child: Center(
              child: TileCheckbox(
                state: task.tileState,
                ringColor: task.priority.color(colors),
                targetSize: metrics.tileTarget,
                onChanged: trashed || row.projected
                    ? null
                    : (_) => toggleTask(context, ref, task),
              ),
            ),
          ),
          SizedBox(width: textStart < 0 ? 0 : textStart),
          if (leadingTime != null)
            SizedBox(
              height: metrics.minHeight,
              child: Center(child: leadingTime),
            ),
          Expanded(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: metrics.minHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    title,
                    if (meta.isNotEmpty)
                      // One line; what does not fit is clipped at the end
                      // edge rather than wrapped.
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const NeverScrollableScrollPhysics(),
                        child: Row(children: meta),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (trailing.isNotEmpty)
            SizedBox(
              height: metrics.minHeight,
              child: Row(mainAxisSize: MainAxisSize.min, children: trailing),
            ),
        ],
      ),
    );

    content = Material(
      color: selected
          ? colors.primaryContainer
          : (isOpen ? colors.surfaceAlt : Colors.transparent),
      borderRadius: Radii.buttonAll,
      child: InkWell(
        borderRadius: Radii.buttonAll,
        hoverColor: selected ? Colors.transparent : colors.surfaceAlt,
        onTap: onTap,
        onLongPress: idiom == InputIdiom.touch && !trashed && longPressSelects
            ? () {
                HapticFeedback.selectionClick();
                toggleSelection();
              }
            : null,
        onSecondaryTapUp: (details) => menuAt(details.globalPosition),
        child: content,
      ),
    );

    content = Semantics(
      container: true,
      label: taskSemanticLabel(
        item: item,
        fmt: fmt,
        today: today,
        minutesNow: minutesNow,
        listName: showList ? list?.name : null,
      ),
      selected: selected,
      button: true,
      excludeSemantics: true,
      onTap: onTap,
      customSemanticsActions: trashed
          ? {
              CustomSemanticsAction(label: l10n.actionRestore): () =>
                  ref.read(taskActionsProvider).restore([task.id]),
            }
          : {
              if (!task.isNote)
                CustomSemanticsAction(
                        label: closed ? l10n.actionReopen : l10n.actionComplete):
                    () => toggleTask(context, ref, task),
              CustomSemanticsAction(label: l10n.fieldDate): () =>
                  showScheduleMenu(context, ref, [task.id], _centerOf(context)),
              CustomSemanticsAction(label: l10n.actionDelete): () =>
                  ref.read(taskActionsProvider).delete([task.id]),
            },
      child: content,
    );

    final swipeable = idiom == InputIdiom.touch &&
        !selecting &&
        !trashed &&
        !row.projected;
    if (swipeable) {
      content = _Swipe(
          task: task, identity: identity ?? task.id, child: content);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.x2),
          child: content,
        ),
        if (showDivider)
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: size.gutter +
                  TileCheckbox.size +
                  Space.x3 +
                  row.depth * indentStep,
              end: size.gutter,
            ),
            child: Divider(color: colors.outline),
          ),
      ],
    );
  }

  static Offset _centerOf(BuildContext context) {
    final box = context.findRenderObject()! as RenderBox;
    return box.localToGlobal(box.size.center(Offset.zero));
  }
}

/// The date at a row's end edge. Proportional, not tabular: it mixes words
/// and numbers ("Tors.", "28. nov."), and the font widens a tabular full
/// stop to the width of a digit.
class _RowDate extends StatelessWidget {
  const _RowDate({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: context.type.bodyS.copyWith(color: color));
}

class _CollapseButton extends StatelessWidget {
  const _CollapseButton({required this.collapsed, required this.onPressed});

  final bool collapsed;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      tooltip: collapsed ? l10n.actionExpand : l10n.actionCollapse,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      padding: EdgeInsets.zero,
      iconSize: 16,
      onPressed: onPressed,
      icon: AppIcon(collapsed ? Ph.caretRight : Ph.caretDown, size: 16),
    );
  }
}

/// Touch swipes. Start-to-end runs one action (complete by default);
/// end-to-start reveals Schedule, Move and Delete, or runs the one action
/// chosen in settings. Directions follow the text direction.
class _Swipe extends ConsumerWidget {
  const _Swipe(
      {required this.task, required this.identity, required this.child});

  final Task task;
  final String identity;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final startAction = settings.swipeStartToEnd;
    final endAction = settings.swipeEndToStart;

    Future<void> run(SwipeAction action) async {
      final actions = ref.read(taskActionsProvider);
      switch (action) {
        case SwipeAction.complete:
          await toggleTask(context, ref, task);
        case SwipeAction.schedule:
          final box = context.findRenderObject()! as RenderBox;
          await showScheduleMenu(context, ref, [task.id],
              box.localToGlobal(box.size.center(Offset.zero)));
        case SwipeAction.move:
          await moveTasksWithPicker(context, ref, [task.id],
              currentListId: task.listId);
        case SwipeAction.delete:
          await actions.delete([task.id]);
        case SwipeAction.none:
        case SwipeAction.menu:
          break;
      }
    }

    (IconData, String, Color, Color) look(SwipeAction action) =>
        switch (action) {
          SwipeAction.complete => (
              task.isClosed ? Ph.arrowCounterClockwise : Ph.check,
              task.isClosed ? l10n.actionReopen : l10n.actionComplete,
              colors.primary,
              colors.onPrimary
            ),
          SwipeAction.schedule => (
              Ph.calendarBlank,
              l10n.fieldDate,
              colors.lapisContainer,
              colors.ink
            ),
          SwipeAction.move => (
              Ph.folderSimple,
              l10n.actionMove,
              colors.surfaceAlt,
              colors.ink
            ),
          SwipeAction.delete => (
              Ph.trash,
              l10n.actionDelete,
              colors.pomegranate,
              colors.onPomegranate
            ),
          _ => (Ph.dotsThree, l10n.actionMore, colors.surfaceAlt, colors.ink),
        };

    Widget button(SwipeAction action, {bool wide = false}) {
      final (icon, label, background, foreground) = look(action);
      return CustomSlidableAction(
        onPressed: (_) => run(action),
        backgroundColor: background,
        foregroundColor: foreground,
        padding: EdgeInsets.zero,
        child: Semantics(
          button: true,
          label: label,
          excludeSemantics: true,
          child: wide
              ? Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: Space.x6),
                    child: AppIcon(icon, color: foreground),
                  ),
                )
              : AppIcon(icon, color: foreground),
        ),
      );
    }

    /// A pane that runs [action] on a full swipe and then springs back, so
    /// the row can stay in place while it finishes (a completed task
    /// lingers before it moves).
    ActionPane single(SwipeAction action) => ActionPane(
          motion: const BehindMotion(),
          extentRatio: 0.24,
          dismissible: DismissiblePane(
            dismissThreshold: 0.35,
            closeOnCancel: true,
            confirmDismiss: () async {
              await run(action);
              return false;
            },
            onDismissed: () {},
          ),
          children: [button(action, wide: true)],
        );

    return ClipRRect(
      borderRadius: Radii.buttonAll,
      child: Slidable(
        key: ValueKey('swipe-$identity'),
        groupTag: 'tasks',
        startActionPane:
            startAction == SwipeAction.none || startAction == SwipeAction.menu
                ? null
                : single(startAction),
        endActionPane: switch (endAction) {
          SwipeAction.none => null,
          SwipeAction.menu => ActionPane(
              motion: const BehindMotion(),
              extentRatio: 0.54,
              children: [
                button(SwipeAction.schedule),
                button(SwipeAction.move),
                button(SwipeAction.delete),
              ],
            ),
          _ => single(endAction),
        },
        // Opaque, so the actions stay hidden behind the row until it slides.
        child: ColoredBox(color: colors.bg, child: child),
      ),
    );
  }
}
