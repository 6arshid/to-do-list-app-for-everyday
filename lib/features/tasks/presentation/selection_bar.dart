import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/app_icon.dart';
import '../../../core/design/widgets/dialogs.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/providers.dart';
import '../application/task_actions.dart';
import '../application/task_ui_state.dart';
import 'pickers.dart';
import 'schedule_menu.dart';
import 'task_commands.dart';

/// One bulk action: shown as a button when there is room, otherwise in the
/// overflow menu.
class _BulkAction {
  const _BulkAction(this.icon, this.label, this.run, {this.destructive = false});

  final IconData icon;
  final String label;

  /// Receives the context of the control that triggered it, to anchor menus.
  final Future<void> Function(BuildContext anchor) run;
  final bool destructive;
}

/// The bar that appears while tasks are selected: complete, date, priority,
/// tags, move and delete for all of them at once. In the Trash it offers
/// restore and delete forever instead.
class SelectionBar extends ConsumerWidget {
  const SelectionBar({super.key, this.trashed = false, this.allIds = const []});

  final bool trashed;

  /// Every task the view shows, for "Select all".
  final List<String> allIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(selectionProvider);
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(fmtProvider);
    final ids = selection.toList();
    final actions = ref.read(taskActionsProvider);

    void clear() => ref.read(selectionProvider.notifier).clear();

    // Most used first: what does not fit moves into the overflow menu.
    final bulk = <_BulkAction>[
      if (trashed) ...[
        _BulkAction(Ph.arrowCounterClockwise, l10n.actionRestore,
            (_) => actions.restore(ids)),
        _BulkAction(
          Ph.trash,
          l10n.actionDeleteForever,
          (anchor) => deleteForeverWithConfirm(anchor, ref, ids),
          destructive: true,
        ),
      ] else ...[
        _BulkAction(Ph.checkSquare, l10n.actionComplete, (anchor) async {
          await completeTasks(anchor, ref, ids);
          clear();
        }),
        _BulkAction(
          Ph.calendarBlank,
          l10n.fieldDate,
          (anchor) => showScheduleMenu(anchor, ref, ids, menuAnchorOf(anchor)),
        ),
        _BulkAction(Ph.trash, l10n.actionDelete, (_) => actions.delete(ids),
            destructive: true),
        _BulkAction(Ph.folderSimple, l10n.actionMove, (anchor) async {
          await moveTasksWithPicker(anchor, ref, ids);
          clear();
        }),
        _BulkAction(Ph.flag, l10n.priorityLabel, (anchor) async {
          final priority =
              await pickPriority(anchor, position: menuAnchorOf(anchor));
          if (priority != null) await actions.setPriority(ids, priority);
        }),
        _BulkAction(Ph.hash, l10n.fieldTags,
            (anchor) => tagTasksWithPicker(anchor, ref, ids)),
      ],
      if (allIds.length > ids.length)
        _BulkAction(Ph.checks, l10n.actionSelectAll, (_) async {
          ref.read(selectionProvider.notifier).selectAll(allIds);
        }),
    ];

    Widget button(_BulkAction action) => Builder(
          builder: (context) => IconButton(
            tooltip: action.label,
            onPressed: () => action.run(context),
            icon: AppIcon(action.icon,
                color: action.destructive ? colors.pomegranate : colors.ink),
          ),
        );

    final bar = Container(
      constraints: const BoxConstraints(maxWidth: 560),
      margin: const EdgeInsets.all(Space.x3),
      padding: const EdgeInsetsDirectional.only(start: Space.x1, end: Space.x1),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: Radii.cardAll,
        border: Border.all(color: colors.outline),
        boxShadow: colors.floatingShadow,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Close button, a count at least 96 wide, and 48 per action.
          const slot = 48.0;
          final room = ((constraints.maxWidth - slot - 96) / slot).floor();
          final fits = bulk.length <= room;
          final shown = fits
              ? bulk
              : bulk.take((room - 1).clamp(0, bulk.length)).toList();
          final hidden = fits ? const <_BulkAction>[] : bulk.sublist(shown.length);

          return Row(
            children: [
              IconButton(
                tooltip: l10n.actionClose,
                onPressed: clear,
                icon: const AppIcon(Ph.x),
              ),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    fmt.digits(l10n.selectedCount(ids.length)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.label,
                  ),
                ),
              ),
              for (final action in shown) button(action),
              if (hidden.isNotEmpty)
                Builder(
                  builder: (context) => IconButton(
                    tooltip: l10n.actionMore,
                    onPressed: () async {
                      final choice = await showActionMenu<_BulkAction>(
                        context,
                        position: menuAnchorOf(context),
                        actions: [
                          for (final action in hidden)
                            MenuAction(
                              value: action,
                              label: action.label,
                              icon: action.icon,
                              destructive: action.destructive,
                            ),
                        ],
                      );
                      if (choice != null && context.mounted) {
                        await choice.run(context);
                      }
                    },
                    icon: const AppIcon(Ph.dotsThree),
                  ),
                ),
            ],
          );
        },
      ),
    );

    return AnimatedSwitcher(
      duration: Motion.of(context, Motion.enter),
      switchInCurve: Motion.enterCurve,
      switchOutCurve: Motion.exitCurve,
      transitionBuilder: (child, animation) => SlideTransition(
        position: Tween(begin: const Offset(0, 0.4), end: Offset.zero)
            .animate(animation),
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: ids.isEmpty
          ? const SizedBox.shrink(key: ValueKey('none'))
          : SafeArea(key: const ValueKey('bar'), child: bar),
    );
  }
}
