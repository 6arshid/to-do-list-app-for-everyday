import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/phosphor.dart';
import '../../../core/design/widgets/dialogs.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/providers.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/domain/app_settings.dart';
import '../application/task_actions.dart';
import '../application/task_providers.dart';
import '../application/task_ui_state.dart';
import '../domain/task.dart';
import 'pickers.dart';
import 'schedule_menu.dart';

/// The rows around a task among its siblings, which is what "move up",
/// "move down" and "make subtask" need.
class RowNeighbours {
  const RowNeighbours({
    this.previous,
    this.next,
    this.beforePrevious,
    this.afterNext,
    this.canReorder = false,
  });

  final Task? previous;
  final Task? next;
  final Task? beforePrevious;
  final Task? afterNext;

  /// Manual order is only meaningful when the view is sorted by hand.
  final bool canReorder;
}

/// Completes or reopens a task from its tile. A task with open subtasks
/// asks once whether to complete them too and remembers the answer.
Future<void> toggleTask(BuildContext context, WidgetRef ref, Task task) async {
  final actions = ref.read(taskActionsProvider);
  if (task.isNote) return;
  if (task.isClosed) {
    await actions.reopen([task.id]);
    return;
  }
  await completeTasks(context, ref, [task.id]);
}

Future<void> completeTasks(
    BuildContext context, WidgetRef ref, List<String> ids) async {
  final actions = ref.read(taskActionsProvider);
  var openSubtasks = 0;
  for (final id in ids) {
    openSubtasks += await actions.openSubtaskCount(id);
  }
  var withSubtasks = false;
  if (openSubtasks > 0) {
    final remembered = ref.read(settingsProvider).completeSubtasksAnswer;
    if (remembered != null) {
      withSubtasks = remembered;
    } else {
      if (!context.mounted) return;
      final answer = await _askAboutSubtasks(context, ref, openSubtasks);
      if (answer == null) return;
      await ref
          .read(settingsProvider.notifier)
          .setBool(SettingKeys.completeSubtasksAnswer, answer);
      withSubtasks = answer;
    }
  }
  if (ref.read(inputIdiomProvider) == InputIdiom.touch) {
    await HapticFeedback.lightImpact();
  }
  await actions.complete(ids, withSubtasks: withSubtasks);
}

Future<bool?> _askAboutSubtasks(
    BuildContext context, WidgetRef ref, int count) {
  final l10n = AppLocalizations.of(context);
  final fmt = ref.read(fmtProvider);
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.completeSubtasksTitle),
      content: Text(fmt.digits(l10n.completeSubtasksBody(count))),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.completeSubtasksOnlyThis),
        ),
        FilledButton(
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.completeSubtasksAll),
        ),
      ],
    ),
  );
}

Future<void> moveTasksWithPicker(
    BuildContext context, WidgetRef ref, List<String> ids,
    {String? currentListId}) async {
  final list = await pickList(context, currentListId: currentListId);
  if (list == null) return;
  await ref.read(taskActionsProvider).moveToList(ids, list);
}

Future<void> editTagsWithPicker(
    BuildContext context, WidgetRef ref, TaskItem item) async {
  final chosen = await pickTags(context, current: item.tagIds.toSet());
  if (chosen == null) return;
  await ref.read(taskActionsProvider).setTags(item.id, chosen.toList());
}

/// Adds one tag to several tasks, or removes it when they all have it.
Future<void> tagTasksWithPicker(
    BuildContext context, WidgetRef ref, List<String> ids) async {
  final chosen = await pickTags(context, current: const {});
  if (chosen == null || chosen.isEmpty) return;
  final actions = ref.read(taskActionsProvider);
  for (final tagId in chosen) {
    await actions.addTag(ids, tagId);
  }
}

Future<void> deleteForeverWithConfirm(
    BuildContext context, WidgetRef ref, List<String> ids) async {
  final l10n = AppLocalizations.of(context);
  final ok = await confirmDialog(
    context,
    title: l10n.actionDeleteForever,
    body: l10n.deleteForeverBody,
    confirmLabel: l10n.actionDeleteForever,
    destructive: true,
  );
  if (ok) await ref.read(taskActionsProvider).deleteForever(ids);
}

enum _TaskMenu {
  open,
  complete,
  reopen,
  wontDo,
  skip,
  schedule,
  priority,
  tags,
  move,
  pin,
  indent,
  outdent,
  moveUp,
  moveDown,
  toNote,
  toTask,
  select,
  delete,
  restore,
  deleteForever,
}

/// The context menu of a task row: right-click on desktop, the overflow
/// button or a long press elsewhere. It also carries the menu alternatives
/// to every drag (move up, move down, make subtask, move to).
Future<void> showTaskMenu(
  BuildContext context,
  WidgetRef ref, {
  required TaskItem item,
  required Offset position,
  RowNeighbours neighbours = const RowNeighbours(),
  bool trashed = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final task = item.task;
  final actions = ref.read(taskActionsProvider);
  final messenger = ScaffoldMessenger.of(context);

  final entries = <MenuAction<_TaskMenu>>[
    if (trashed) ...[
      MenuAction(
          value: _TaskMenu.restore,
          label: l10n.actionRestore,
          icon: Ph.arrowCounterClockwise),
      MenuAction(
          value: _TaskMenu.deleteForever,
          label: l10n.actionDeleteForever,
          icon: Ph.trash,
          destructive: true),
    ] else ...[
      MenuAction(
          value: _TaskMenu.open, label: l10n.actionOpen, icon: Ph.arrowSquareOut),
      if (!task.isNote && task.isOpen)
        MenuAction(
            value: _TaskMenu.complete,
            label: l10n.actionComplete,
            icon: Ph.checkSquare),
      if (!task.isNote && task.isOpen)
        MenuAction(
            value: _TaskMenu.wontDo, label: l10n.actionWontDo, icon: Ph.prohibit),
      if (!task.isNote && task.isOpen && task.isRecurring)
        MenuAction(
            value: _TaskMenu.skip,
            label: l10n.actionSkipOccurrence,
            icon: Ph.skipForward),
      if (task.isClosed)
        MenuAction(
            value: _TaskMenu.reopen,
            label: l10n.actionReopen,
            icon: Ph.arrowCounterClockwise),
      MenuAction(
          value: _TaskMenu.schedule,
          label: l10n.fieldDate,
          icon: Ph.calendarBlank,
          dividerBefore: true),
      MenuAction(
          value: _TaskMenu.priority, label: l10n.priorityLabel, icon: Ph.flag),
      MenuAction(value: _TaskMenu.tags, label: l10n.fieldTags, icon: Ph.hash),
      MenuAction(
          value: _TaskMenu.move, label: l10n.actionMoveTo, icon: Ph.folderSimple),
      MenuAction(
          value: _TaskMenu.pin,
          label: task.pinned ? l10n.actionUnpin : l10n.actionPin,
          icon: Ph.pushPin),
      if (neighbours.canReorder && neighbours.previous != null)
        MenuAction(
            value: _TaskMenu.moveUp,
            label: l10n.actionMoveUp,
            icon: Ph.arrowUp,
            dividerBefore: true),
      if (neighbours.canReorder && neighbours.next != null)
        MenuAction(
            value: _TaskMenu.moveDown,
            label: l10n.actionMoveDown,
            icon: Ph.arrowDown,
            dividerBefore: neighbours.previous == null),
      if (neighbours.previous != null)
        MenuAction(
            value: _TaskMenu.indent,
            label: l10n.actionIndent,
            icon: Ph.textIndent,
            dividerBefore: !neighbours.canReorder),
      if (task.parentId != null)
        MenuAction(
            value: _TaskMenu.outdent,
            label: l10n.actionOutdent,
            icon: Ph.textOutdent),
      MenuAction(
          value: task.isNote ? _TaskMenu.toTask : _TaskMenu.toNote,
          label: task.isNote ? l10n.convertToTask : l10n.convertToNote,
          icon: task.isNote ? Ph.checkSquare : Ph.note,
          dividerBefore: true),
      MenuAction(
          value: _TaskMenu.select, label: l10n.actionSelect, icon: Ph.selection),
      MenuAction(
          value: _TaskMenu.delete,
          label: l10n.actionDelete,
          icon: Ph.trash,
          destructive: true,
          dividerBefore: true),
    ],
  ];

  final choice =
      await showActionMenu<_TaskMenu>(context, position: position, actions: entries);
  if (choice == null || !context.mounted) return;

  switch (choice) {
    case _TaskMenu.open:
      ref.read(openTaskProvider.notifier).open(task.id);
    case _TaskMenu.complete:
      await completeTasks(context, ref, [task.id]);
    case _TaskMenu.reopen:
      await actions.reopen([task.id]);
    case _TaskMenu.wontDo:
      await actions.markWontDo([task.id]);
    case _TaskMenu.skip:
      await actions.skipOccurrence(task.id);
    case _TaskMenu.schedule:
      await showScheduleMenu(context, ref, [task.id], position);
    case _TaskMenu.priority:
      final priority =
          await pickPriority(context, position: position, current: task.priority);
      if (priority != null) await actions.setPriority([task.id], priority);
    case _TaskMenu.tags:
      await editTagsWithPicker(context, ref, item);
    case _TaskMenu.move:
      await moveTasksWithPicker(context, ref, [task.id],
          currentListId: task.listId);
    case _TaskMenu.pin:
      await actions.setPinned(task.id, !task.pinned);
    case _TaskMenu.moveUp:
      await actions.reorder(
        taskId: task.id,
        parentId: task.parentId,
        sectionId: task.sectionId,
        before: neighbours.beforePrevious,
        after: neighbours.previous,
      );
    case _TaskMenu.moveDown:
      await actions.reorder(
        taskId: task.id,
        parentId: task.parentId,
        sectionId: task.sectionId,
        before: neighbours.next,
        after: neighbours.afterNext,
      );
    case _TaskMenu.indent:
      final ok = await actions.indent(task.id, neighbours.previous!.id);
      if (!ok) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.maxDepthReached)));
      }
    case _TaskMenu.outdent:
      await actions.outdent(task.id);
    case _TaskMenu.toNote:
      await actions.setKind(task.id, TaskKind.note);
    case _TaskMenu.toTask:
      await actions.setKind(task.id, TaskKind.task);
    case _TaskMenu.select:
      ref.read(selectionProvider.notifier).toggle(task.id);
    case _TaskMenu.delete:
      await actions.delete([task.id]);
    case _TaskMenu.restore:
      await actions.restore([task.id]);
    case _TaskMenu.deleteForever:
      await deleteForeverWithConfirm(context, ref, [task.id]);
  }
}

/// Keeps repository access out of widgets that only need a one-off read.
extension TaskLookup on WidgetRef {
  Future<Task?> taskById(String id) => read(taskRepositoryProvider).get(id);
}
