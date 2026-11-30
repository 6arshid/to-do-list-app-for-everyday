import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/metrics.dart';
import '../../core/design/widgets/adaptive_sheet.dart';
import '../../core/design/widgets/app_icon.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/platform/window_service.dart';
import '../../core/providers.dart';
import '../../core/undo/undo_stack.dart';
import '../../features/quick_add/presentation/add_row_registry.dart';
import '../../features/reminders/application/reminder_responses.dart';
import '../../features/reminders/presentation/snooze_sheet.dart';
import '../../features/settings/application/settings_controller.dart';
import '../../features/settings/domain/app_settings.dart';
import '../../features/tasks/application/task_providers.dart';
import '../../features/tasks/application/task_ui_state.dart';
import '../../features/tasks/presentation/task_detail.dart';
import 'destinations.dart';
import 'sidebar.dart';

/// The frame around every main screen. Width picks the navigation: a bottom
/// bar under 600, a rail up to 1023, and a resizable sidebar from 1024. It
/// also hosts the task detail (sheet, slide-over or third pane) and
/// announces undoable changes.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({
    super.key,
    required this.navigationShell,
    required this.location,
  });

  final StatefulNavigationShell navigationShell;
  final String location;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  bool _sheetShowing = false;
  final _focus = FocusNode(debugLabel: 'shell');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _goBranch(int index) {
    ref.read(selectionProvider.notifier).clear();
    widget.navigationShell.goBranch(
      index,
      // Tapping the current destination returns to its first screen.
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  Future<void> _showDetailSheet() async {
    if (_sheetShowing) return;
    _sheetShowing = true;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      builder: (context) => const _DetailSheet(),
    );
    _sheetShowing = false;
    if (mounted) ref.read(openTaskProvider.notifier).close();
  }

  /// A reminder was opened: bring the window forward, offer the snooze
  /// choices, then show the task.
  Future<void> _openReminder(String taskId) async {
    ref.read(openedReminderProvider.notifier).clear();
    ref.read(windowServiceProvider)
      ..show()
      ..focus();
    final task = await ref.read(taskRepositoryProvider).get(taskId);
    if (task == null || task.isDeleted || !mounted) return;
    if (task.isOpen) await showSnoozeChoices(context, ref, taskId);
    if (mounted) ref.read(openTaskProvider.notifier).open(taskId);
  }

  void _announce(UndoEntry entry) {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final size = LayoutSize.of(context);
    final touch = ref.read(inputIdiomProvider) == InputIdiom.touch;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(entry.message),
        duration: const Duration(seconds: 5),
        width: size.isCompact ? null : 440,
        // Keep clear of the floating add button on touch layouts.
        margin: size.isCompact
            ? EdgeInsets.fromLTRB(16, 0, 16, touch ? 84 : 16)
            : null,
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => ref.read(undoStackProvider.notifier).undoEntry(entry),
        ),
      ));
  }

  Future<void> _undo() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final compact = LayoutSize.of(context).isCompact;
    messenger.hideCurrentSnackBar();
    final done = await ref.read(undoStackProvider.notifier).undo();
    if (!done) {
      messenger.showSnackBar(SnackBar(
        content: Text(l10n.nothingToUndo),
        duration: const Duration(seconds: 2),
        width: compact ? null : 440,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = LayoutSize.of(context);
    final l10n = AppLocalizations.of(context);
    final openTask = ref.watch(openTaskProvider);
    final navigationShell = widget.navigationShell;

    ref.listen(undoStackProvider, (previous, next) {
      if (next != null && !next.silent) _announce(next);
    });
    ref.listen(openedReminderProvider, (previous, next) {
      if (next != null) _openReminder(next);
    });

    if (size.isCompact && openTask != null && !_sheetShowing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ref.read(openTaskProvider) != null) _showDetailSheet();
      });
    }

    void closeDetail() => ref.read(openTaskProvider.notifier).close();

    final Widget body;
    switch (size) {
      case LayoutSize.compact:
        body = Scaffold(
          body: navigationShell,
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: context.colors.outline)),
            ),
            child: NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _goBranch,
              destinations: [
                for (final destination in Destination.primary)
                  NavigationDestination(
                    icon: AppIcon(destination.icon),
                    selectedIcon: AppIcon(destination.selectedIcon),
                    label: destination.label(l10n),
                  ),
              ],
            ),
          ),
        );

      case LayoutSize.medium:
        body = Scaffold(
          body: SafeArea(
            child: Stack(
              children: [
                Row(
                  children: [
                    _Rail(
                      currentIndex: navigationShell.currentIndex,
                      onSelected: _goBranch,
                    ),
                    VerticalDivider(color: context.colors.outline),
                    Expanded(child: navigationShell),
                  ],
                ),
                // The detail slides over the end edge; a tap outside closes it.
                if (openTask != null)
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: closeDetail,
                      child: const ColoredBox(color: Color(0x33000000)),
                    ),
                  ),
                PositionedDirectional(
                  top: 0,
                  bottom: 0,
                  end: 0,
                  width: 420,
                  child: AnimatedSwitcher(
                    duration: Motion.of(context, Motion.pane),
                    switchInCurve: Motion.enterCurve,
                    switchOutCurve: Motion.exitCurve,
                    transitionBuilder: (child, animation) {
                      final rtl =
                          Directionality.of(context) == TextDirection.rtl;
                      return SlideTransition(
                        position: Tween(
                          begin: Offset(rtl ? -1 : 1, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      );
                    },
                    child: openTask == null
                        ? const SizedBox.shrink(key: ValueKey('none'))
                        : _DetailPanel(
                            key: const ValueKey('panel'),
                            taskId: openTask,
                            onClose: closeDetail,
                            floating: true,
                          ),
                  ),
                ),
              ],
            ),
          ),
        );

      case LayoutSize.wide:
        final settings = ref.watch(settingsProvider);
        final controller = ref.read(settingsProvider.notifier);
        body = Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                SizedBox(
                  width: settings.sidebarWidth,
                  child: Sidebar(location: widget.location),
                ),
                _PaneDivider(
                  startColor: context.colors.surface,
                  endColor: context.colors.bg,
                  onDrag: (delta) => controller.setDouble(
                      SettingKeys.sidebarWidth,
                      (settings.sidebarWidth + delta).clamp(200, 420)),
                ),
                Expanded(child: navigationShell),
                if (openTask != null) ...[
                  _PaneDivider(
                    startColor: context.colors.bg,
                    endColor: context.colors.surface,
                    onDrag: (delta) => controller.setDouble(
                        SettingKeys.detailWidth,
                        (settings.detailWidth - delta).clamp(320, 640)),
                  ),
                  SizedBox(
                    width: settings.detailWidth,
                    child: _DetailPanel(taskId: openTask, onClose: closeDetail),
                  ),
                ],
              ],
            ),
          ),
        );
    }

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true): _undo,
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): () =>
            ref.read(addRowRegistryProvider).focusVisible(),
        if (openTask != null && !size.isCompact)
          const SingleActivator(LogicalKeyboardKey.escape): closeDetail,
      },
      child: Focus(focusNode: _focus, autofocus: true, child: body),
    );
  }
}

/// The detail as a pane (wide) or a slide-over panel (medium).
class _DetailPanel extends StatelessWidget {
  const _DetailPanel({
    super.key,
    required this.taskId,
    required this.onClose,
    this.floating = false,
  });

  final String taskId;
  final VoidCallback onClose;
  final bool floating;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: floating
            ? BorderDirectional(start: BorderSide(color: colors.outline))
            : null,
        boxShadow: floating ? colors.floatingShadow : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: TaskDetail(
          key: ValueKey(taskId),
          taskId: taskId,
          onClose: onClose,
        ),
      ),
    );
  }
}

/// The detail as a bottom sheet on phones: drag up for full height.
class _DetailSheet extends ConsumerWidget {
  const _DetailSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskId = ref.watch(openTaskProvider);
    final compact = LayoutSize.of(context).isCompact;
    if (taskId == null || !compact) {
      // The task was closed or deleted, or the window grew: leave.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) Navigator.of(context).maybePop();
      });
      return const SizedBox.shrink();
    }
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.62,
      minChildSize: 0.4,
      maxChildSize: 1,
      snap: true,
      snapSizes: const [0.62, 1],
      builder: (context, scrollController) => Column(
        children: [
          const SheetGrabber(),
          Expanded(
            child: TaskDetail(
              key: ValueKey(taskId),
              taskId: taskId,
              scrollController: scrollController,
            ),
          ),
        ],
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({required this.currentIndex, required this.onSelected});

  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: NavigationRail(
              selectedIndex: currentIndex,
              onDestinationSelected: onSelected,
              labelType: NavigationRailLabelType.all,
              minWidth: 84,
              groupAlignment: -1,
              trailing: Expanded(
                child: Align(
                  alignment: AlignmentDirectional.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: Space.x3),
                    child: IconButton(
                      tooltip: l10n.settings,
                      onPressed: () => context.push(Routes.settings),
                      icon: AppIcon(Destination.settings.icon),
                    ),
                  ),
                ),
              ),
              destinations: [
                for (final destination in Destination.primary)
                  NavigationRailDestination(
                    icon: AppIcon(destination.icon),
                    selectedIcon: AppIcon(destination.selectedIcon),
                    label: Text(destination.label(l10n)),
                    padding:
                        const EdgeInsetsDirectional.symmetric(vertical: 4),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A hairline between panes that drags to resize them. [onDrag] receives the
/// movement towards the end edge, so it reads the same in both directions.
class _PaneDivider extends StatefulWidget {
  const _PaneDivider({
    required this.onDrag,
    required this.startColor,
    required this.endColor,
  });

  final ValueChanged<double> onDrag;

  /// The colours of the panes on either side, so the grab area is invisible.
  final Color startColor;
  final Color endColor;

  @override
  State<_PaneDivider> createState() => _PaneDividerState();
}

class _PaneDividerState extends State<_PaneDivider> {
  bool _hot = false;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final colors = context.colors;
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      onEnter: (_) => setState(() => _hot = true),
      onExit: (_) => setState(() => _hot = false),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragUpdate: (details) =>
            widget.onDrag(rtl ? -details.delta.dx : details.delta.dx),
        child: SizedBox(
          width: 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Row(
                children: [
                  Expanded(child: ColoredBox(color: widget.startColor)),
                  Expanded(child: ColoredBox(color: widget.endColor)),
                ],
              ),
              Center(
                child: AnimatedContainer(
                  duration: Motion.of(context, Motion.fast),
                  width: _hot ? 3 : 1,
                  color: _hot ? colors.primary : colors.outline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
