import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/app_icon.dart';
import '../../../core/design/widgets/empty_state.dart';
import '../../../core/l10n/fmt.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/providers.dart';
import '../application/task_actions.dart';
import '../application/task_providers.dart';
import '../application/task_ui_state.dart';
import '../domain/task.dart';
import '../domain/task_view.dart';
import 'task_commands.dart';
import 'task_row.dart';
import 'task_style.dart';

/// The localised title of a group header.
String groupTitle(TaskGroupModel group, WidgetRef ref) {
  final l10n = ref.read(l10nProvider);
  final fmt = ref.read(fmtProvider);
  return switch (group.kind) {
    GroupKind.plain => '',
    GroupKind.section => group.section?.name ?? '',
    GroupKind.overdue => l10n.overdue,
    GroupKind.today => l10n.dayToday,
    GroupKind.tomorrow => l10n.dayTomorrow,
    GroupKind.nextDays => l10n.groupNextDays,
    GroupKind.later => l10n.groupLater,
    GroupKind.day => group.day == null
        ? ''
        : fmt.capitalise(fmt.weekdayDate(group.day!)),
    GroupKind.noDate => l10n.noDate,
    GroupKind.priority =>
      '${l10n.priorityLabel}: ${(group.priority ?? Priority.none).label(l10n)}',
    GroupKind.tag => ref.read(tagsByIdProvider)[group.tagId]?.name ?? '',
    GroupKind.noTag => l10n.noTags,
    GroupKind.list => () {
        final list = ref.read(listsByIdProvider)[group.listId];
        if (list == null) return '';
        return list.isInbox ? l10n.navInbox : list.name;
      }(),
    GroupKind.timed || GroupKind.allDay => '',
    GroupKind.completed => l10n.groupCompleted,
  };
}

/// What a group's header shows at its end edge, and how its rows behave.
class GroupOptions {
  const GroupOptions({
    this.trailing,
    this.showDate,
    this.timePlacement = TimePlacement.meta,
    this.titleColor,
    this.title,
    this.subtitle,
    this.dense = false,
    this.collapsible = true,
    this.showCount = true,
  });

  final Widget? trailing;

  /// Replaces the group's own title.
  final String? title;
  final bool showCount;

  /// Overrides the view's default for this group (a dated group implies
  /// the date).
  final bool? showDate;
  final TimePlacement timePlacement;
  final Color? titleColor;

  /// Muted text after the title ("Today", "Nothing planned").
  final String? subtitle;

  /// A thin header, for an empty day in the agenda.
  final bool dense;
  final bool collapsible;
}

/// A scrolling, grouped list of tasks: the body of list pages, smart lists,
/// tag pages, Today and search results.
class TaskListView extends ConsumerStatefulWidget {
  const TaskListView({
    super.key,
    required this.viewKey,
    required this.groups,
    this.leading = const [],
    this.showList = false,
    this.showDate = true,
    this.reorderable = false,
    this.trashed = false,
    this.emptyMessage,
    this.groupOptions,
    this.bottomPadding = 96,
    this.controller,
  });

  /// Identifies the view for remembered collapse state.
  final String viewKey;
  final List<TaskGroupModel> groups;

  /// Slivers shown above the tasks: a page header, the inline add row.
  final List<Widget> leading;
  final bool showList;
  final bool showDate;

  /// Rows can be dragged to reorder, re-section and re-nest. Only when the
  /// view is sorted by hand.
  final bool reorderable;
  final bool trashed;

  /// Shown when there are no rows at all.
  final String? emptyMessage;
  final GroupOptions Function(TaskGroupModel group)? groupOptions;
  final double bottomPadding;
  final ScrollController? controller;

  @override
  ConsumerState<TaskListView> createState() => TaskListViewState();
}

/// One line of the flattened list: a group header or a task row.
class _Entry {
  _Entry.header(this.group)
      : row = null,
        identity = '',
        key = 'h:${group.key}';

  /// [identity] is the id the row is keyed by: its own, or the id of the
  /// task it stands in for (see [RowStandIns]).
  _Entry.row(this.group, TaskRowModel this.row, {String? identity})
      : identity = identity ?? row.id,
        key = 'r:${group.key}:${identity ?? row.id}';

  final TaskGroupModel group;
  final TaskRowModel? row;
  final String key;
  final String identity;

  bool get isHeader => row == null;
}

class TaskListViewState extends ConsumerState<TaskListView> {
  List<_Entry> _previous = const [];
  bool _first = true;

  /// Entries that just left, kept for a moment so they can collapse, mapped
  /// to the key of the entry they follow (empty string: the top).
  final _ghosts = <String, _Entry>{};
  final _ghostAnchor = <String, String>{};

  /// Keys that appeared since the last build and should expand in.
  final _entering = <String>{};

  /// The index a drag started at, to tell a move from a press in place.
  int? _pickedUp;

  List<_Entry> _flatten() {
    final collapsed = ref.watch(collapsedGroupsProvider.notifier);
    ref.watch(collapsedGroupsProvider);
    final standIns = ref.watch(rowStandInsProvider);
    final entries = <_Entry>[];
    for (final group in widget.groups) {
      if (group.hasHeader) entries.add(_Entry.header(group));
      if (group.hasHeader && collapsed.isCollapsed(widget.viewKey, group.key)) {
        continue;
      }
      // A lingering copy takes over its task's row, unless the task itself
      // is still shown in this group (a list that does not group by date).
      final ids = standIns.isEmpty
          ? const <String>{}
          : {for (final row in group.rows) row.id};
      for (final row in group.rows) {
        final original = standIns[row.id];
        entries.add(_Entry.row(group, row,
            identity: original != null && !ids.contains(original)
                ? original
                : null));
      }
    }
    return entries;
  }

  /// Works out what entered and what left since the last build.
  void _diff(List<_Entry> current) {
    if (_first) {
      _first = false;
      _previous = current;
      return;
    }
    final currentKeys = {for (final e in current) e.key};
    final previousKeys = {for (final e in _previous) e.key};

    for (final key in currentKeys) {
      if (!previousKeys.contains(key) && _ghosts.remove(key) == null) {
        _entering.add(key);
      }
      _ghostAnchor.remove(key);
    }
    var anchor = '';
    for (final entry in _previous) {
      if (currentKeys.contains(entry.key)) {
        anchor = entry.key;
      } else if (!entry.isHeader && !_ghosts.containsKey(entry.key)) {
        _ghosts[entry.key] = entry;
        _ghostAnchor[entry.key] = anchor;
      }
    }
    _previous = current;
  }

  List<_Entry> _withGhosts(List<_Entry> current) {
    if (_ghosts.isEmpty) return current;
    final after = <String, List<_Entry>>{};
    for (final ghost in _ghosts.values) {
      after.putIfAbsent(_ghostAnchor[ghost.key] ?? '', () => []).add(ghost);
    }
    final currentKeys = {for (final e in current) e.key};
    final merged = <_Entry>[...?after['']];
    for (final entry in current) {
      merged.add(entry);
      merged.addAll(after[entry.key] ?? const []);
    }
    // A ghost whose anchor has itself gone goes to the end.
    for (final MapEntry(key: anchor, value: ghosts) in after.entries) {
      if (anchor.isNotEmpty && !currentKeys.contains(anchor)) {
        merged.addAll(ghosts);
      }
    }
    return merged;
  }

  @override
  Widget build(BuildContext context) {
    final current = _flatten();
    _diff(current);
    final entries = _withGhosts(current);
    final reduced = Motion.reduced(context);
    if (reduced) {
      _ghosts.clear();
      _ghostAnchor.clear();
      _entering.clear();
    }

    final hasRows = widget.groups.any((group) => group.rows.isNotEmpty);
    final orderedIds = [
      for (final entry in current)
        if (!entry.isHeader) entry.row!.id
    ];

    final touch = ref.watch(inputIdiomProvider) == InputIdiom.touch;

    Widget itemAt(BuildContext context, int index) {
      final entry = entries[index];
      final isGhost = _ghosts.containsKey(entry.key);
      // On touch, a long press picks a row up for reordering, so it cannot
      // also select; the list turns a press that never moved into a
      // selection (see onReorderEnd below).
      final draggable = widget.reorderable &&
          !isGhost &&
          !entry.isHeader &&
          entry.group.kind != GroupKind.completed;
      Widget child;
      if (entry.isHeader) {
        child = _GroupHeader(
          key: _headerKeys.putIfAbsent(entry.group.key, GlobalKey.new),
          viewKey: widget.viewKey,
          group: entry.group,
          options: widget.groupOptions?.call(entry.group),
        );
      } else {
        final options = widget.groupOptions?.call(entry.group);
        child = TaskRow(
          row: entry.row!,
          identity: entry.identity,
          showList: widget.showList,
          showDate: options?.showDate ?? widget.showDate,
          timePlacement: options?.timePlacement ?? TimePlacement.meta,
          trashed: widget.trashed,
          longPressSelects: !draggable,
          neighbours: isGhost
              ? const RowNeighbours()
              : _neighbours(current, entry),
          onRangeSelect: (id) => ref
              .read(selectionProvider.notifier)
              .selectRange(id, orderedIds),
        );
        if (widget.reorderable) {
          child = _DragStart(index: index, enabled: draggable, child: child);
        }
      }
      // The wrappers around a row never change shape, whatever it is doing.
      // Swapping a wrapper in or out would rebuild the row from scratch and
      // drop a gesture or animation in flight.
      return _RowMotion(
        key: ValueKey(entry.key),
        phase: isGhost
            ? _Phase.leaving
            : (_entering.remove(entry.key) ? _Phase.entering : _Phase.steady),
        onGone: () {
          if (!mounted) return;
          setState(() {
            _ghosts.remove(entry.key);
            _ghostAnchor.remove(entry.key);
          });
        },
        child: IgnorePointer(ignoring: isGhost, child: child),
      );
    }

    final Widget list = widget.reorderable
        ? SliverReorderableList(
            itemCount: entries.length,
            itemBuilder: itemAt,
            onReorderItem: (from, to) => _onReorder(entries, from, to),
            onReorderStart: (index) {
              _pickedUp = index;
              HapticFeedback.selectionClick();
            },
            onReorderEnd: (index) {
              // Put down where it was picked up: on touch that long press
              // was a request to select.
              final row = index == _pickedUp && index < entries.length
                  ? entries[index].row
                  : null;
              _pickedUp = null;
              if (touch && row != null) {
                ref.read(selectionProvider.notifier).toggle(row.id);
              }
            },
            proxyDecorator: (child, index, animation) => _DragProxy(
              animation: animation,
              child: child,
            ),
          )
        : SliverList.builder(itemCount: entries.length, itemBuilder: itemAt);

    return SlidableAutoCloseBehavior(
      child: CustomScrollView(
        controller: widget.controller,
        slivers: [
          ...widget.leading,
          if (!hasRows && widget.emptyMessage != null && _ghosts.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(message: widget.emptyMessage!),
            )
          else
            list,
          SliverPadding(
              padding: EdgeInsets.only(bottom: widget.bottomPadding)),
        ],
      ),
    );
  }

  /// The siblings around [entry]: rows of the same group with the same
  /// parent, in the order shown.
  RowNeighbours _neighbours(List<_Entry> current, _Entry entry) {
    final row = entry.row!;
    final siblings = [
      for (final other in current)
        if (!other.isHeader &&
            other.group.key == entry.group.key &&
            other.row!.task.parentId == row.task.parentId)
          other.row!.task
    ];
    final index = siblings.indexWhere((task) => task.id == row.id);
    Task? at(int i) => i >= 0 && i < siblings.length ? siblings[i] : null;
    return RowNeighbours(
      previous: at(index - 1),
      next: at(index + 1),
      beforePrevious: at(index - 2),
      afterNext: at(index + 2),
      // Rows grouped by day keep time order; dragging them reschedules.
      canReorder: widget.reorderable &&
          entry.group.kind != GroupKind.completed &&
          entry.group.kind != GroupKind.day,
    );
  }

  /// Scrolls until the header of the group [groupKey] is at the top. Needs
  /// [TaskListView.controller]. Headers far away are not built yet, so this
  /// steps a screen at a time towards it first.
  Future<void> revealGroup(String groupKey) async {
    final controller = widget.controller;
    if (controller == null || !controller.hasClients) return;
    final entries = _previous;
    final target =
        entries.indexWhere((e) => e.isHeader && e.group.key == groupKey);
    if (target < 0) return;
    final duration = Motion.of(context, Motion.pane);
    for (var step = 0; step < 80; step++) {
      final header = _headerKeys[groupKey]?.currentContext;
      if (header != null && header.mounted) {
        await Scrollable.ensureVisible(
          header,
          duration: duration,
          curve: Motion.enterCurve,
        );
        return;
      }
      final built = [
        for (final (index, entry) in entries.indexed)
          if (entry.isHeader &&
              _headerKeys[entry.group.key]?.currentContext != null)
            index
      ];
      final down = built.isEmpty || built.last < target;
      final position = controller.position;
      final next = (position.pixels +
              position.viewportDimension * 0.9 * (down ? 1 : -1))
          .clamp(position.minScrollExtent, position.maxScrollExtent);
      if (next == position.pixels) return;
      controller.jumpTo(next);
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
    }
  }

  /// The group whose header is at or just above the top of the viewport:
  /// the day the agenda is showing.
  String? topGroupKey() {
    final controller = widget.controller;
    if (controller == null || !controller.hasClients) return null;
    final scrollable =
        controller.position.context.notificationContext?.findRenderObject();
    if (scrollable == null) return null;
    String? current;
    String? firstBelow;
    for (final entry in _previous) {
      if (!entry.isHeader) continue;
      final box = _headerKeys[entry.group.key]
          ?.currentContext
          ?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached || !box.hasSize) continue;
      final dy = box.localToGlobal(Offset.zero, ancestor: scrollable).dy;
      if (dy <= box.size.height / 2) {
        current = entry.group.key;
      } else {
        firstBelow ??= entry.group.key;
      }
    }
    return current ?? firstBelow;
  }

  final _headerKeys = <String, GlobalKey>{};

  Future<void> _onReorder(List<_Entry> entries, int from, int to) async {
    final moved = entries[from];
    final movedRow = moved.row;
    if (movedRow == null || _ghosts.containsKey(moved.key)) return;

    // The list as it reads after the drop, without ghosts. [to] is already
    // the index in the list with the dragged row taken out.
    final order = [...entries]..removeAt(from);
    order.insert(to.clamp(0, order.length), moved);
    order.removeWhere((e) => _ghosts.containsKey(e.key));
    final at = order.indexOf(moved);

    _Entry? above = at > 0 ? order[at - 1] : null;
    final below = at + 1 < order.length ? order[at + 1] : null;

    // Which group the slot belongs to.
    final target = above?.group ?? widget.groups.first;
    if (target.kind == GroupKind.completed) return;
    if (target.kind == GroupKind.day) {
      // Dropping a row on another day reschedules it, keeping its time;
      // within a day the rows keep time order.
      final day = target.day;
      if (day == null || day == movedRow.task.dueDate) return;
      await ref.read(taskActionsProvider).setDue([movedRow.id], day);
      if (ref.read(inputIdiomProvider) == InputIdiom.touch) {
        await HapticFeedback.lightImpact();
      }
      return;
    }
    final sameGroup = target.key == moved.group.key;
    final sectional = target.kind == GroupKind.section ||
        (target.kind == GroupKind.plain && target.key.startsWith('section:'));
    if (!sameGroup && !sectional) return; // only sections accept drops

    // Rows above the slot within the target group, nearest first.
    final rowsAbove = <TaskRowModel>[];
    for (var i = at - 1; i >= 0; i--) {
      final e = order[i];
      if (e.isHeader || e.group.key != target.key) break;
      rowsAbove.add(e.row!);
    }
    above = rowsAbove.isEmpty ? null : above;
    final belowRow =
        below != null && !below.isHeader && below.group.key == target.key
            ? below.row
            : null;

    // Dropping between a parent and its first child nests under the parent;
    // otherwise the task keeps its depth where the surroundings allow it.
    final descendants = _descendantIds(entries, movedRow);
    int depth;
    if (rowsAbove.isEmpty) {
      depth = 0;
    } else if (belowRow != null && belowRow.depth > rowsAbove.first.depth) {
      depth = belowRow.depth;
    } else {
      depth = movedRow.depth.clamp(0, rowsAbove.first.depth);
    }
    final height = _subtreeHeight(entries, movedRow);
    if (depth + height > maxSubtaskDepth) depth = maxSubtaskDepth - height;
    if (depth < 0) depth = 0;

    Task? parent;
    Task? before;
    for (final row in rowsAbove) {
      if (row.depth == depth && before == null && parent == null) {
        before = row.task;
      }
      if (row.depth == depth - 1) {
        parent = row.task;
        break;
      }
      if (row.depth < depth - 1) break;
    }
    if (depth > 0 && parent == null) return;
    if (parent != null &&
        (parent.id == movedRow.id || descendants.contains(parent.id))) {
      return;
    }
    if (before != null && before.parentId != parent?.id) before = null;

    Task? after;
    for (var i = at + 1; i < order.length; i++) {
      final e = order[i];
      if (e.isHeader || e.group.key != target.key) break;
      final row = e.row!;
      if (descendants.contains(row.id)) continue;
      if (row.depth < depth) break;
      if (row.depth == depth) {
        after = row.task;
        break;
      }
    }
    if (after != null && after.parentId != parent?.id) after = null;

    final sectionId = sectional
        ? target.section?.id
        : (parent?.sectionId ?? movedRow.task.sectionId);

    await ref.read(taskActionsProvider).reorder(
          taskId: movedRow.id,
          parentId: parent?.id,
          sectionId: parent == null ? sectionId : parent.sectionId,
          before: before,
          after: after,
        );
    if (ref.read(inputIdiomProvider) == InputIdiom.touch) {
      await HapticFeedback.lightImpact();
    }
  }

  /// Ids of the rows shown under [root].
  Set<String> _descendantIds(List<_Entry> entries, TaskRowModel root) {
    final ids = <String>{};
    var inside = false;
    for (final entry in entries) {
      final row = entry.row;
      if (row == null) {
        if (inside) break;
        continue;
      }
      if (row.id == root.id) {
        inside = true;
        continue;
      }
      if (!inside) continue;
      if (row.depth <= root.depth) break;
      ids.add(row.id);
    }
    return ids;
  }

  int _subtreeHeight(List<_Entry> entries, TaskRowModel root) {
    var deepest = root.depth;
    var inside = false;
    for (final entry in entries) {
      final row = entry.row;
      if (row == null) {
        if (inside) break;
        continue;
      }
      if (row.id == root.id) {
        inside = true;
        continue;
      }
      if (!inside) continue;
      if (row.depth <= root.depth) break;
      if (row.depth > deepest) deepest = row.depth;
    }
    return deepest - root.depth;
  }
}

/// Starts a drag immediately with a mouse and after a long press on touch.
/// A long press that does not move becomes a selection instead (the row
/// handles that), so both gestures share the same press.
class _DragStart extends ConsumerWidget {
  const _DragStart({
    required this.index,
    required this.enabled,
    required this.child,
  });

  final int index;
  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(inputIdiomProvider) == InputIdiom.touch) {
      return ReorderableDelayedDragStartListener(
          index: index, enabled: enabled, child: child);
    }
    return ReorderableDragStartListener(
        index: index, enabled: enabled, child: child);
  }
}

/// A row being dragged is one of the few floating layers that casts a shadow.
class _DragProxy extends StatelessWidget {
  const _DragProxy({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) => DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: Radii.cardAll,
          boxShadow: [
            for (final shadow in colors.floatingShadow)
              BoxShadow(
                color: shadow.color.withValues(
                    alpha: shadow.color.a * animation.value),
                offset: shadow.offset,
                blurRadius: shadow.blurRadius,
              ),
          ],
        ),
        child: Material(type: MaterialType.transparency, child: child),
      ),
    );
  }
}

class _GroupHeader extends ConsumerWidget {
  const _GroupHeader({
    super.key,
    required this.viewKey,
    required this.group,
    this.options,
  });

  final String viewKey;
  final TaskGroupModel group;
  final GroupOptions? options;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final Fmt fmt = ref.watch(fmtProvider);
    ref.watch(collapsedGroupsProvider);
    final collapsible = options?.collapsible ?? true;
    final collapsed = collapsible &&
        ref
            .read(collapsedGroupsProvider.notifier)
            .isCollapsed(viewKey, group.key);
    final dense = options?.dense ?? false;
    final gutter = LayoutSize.of(context).gutter;
    final title = options?.title ?? groupTitle(group, ref);
    final count = (options?.showCount ?? true) ? group.rootCount : 0;
    final subtitle = options?.subtitle;

    void toggle() =>
        ref.read(collapsedGroupsProvider.notifier).toggle(viewKey, group.key);

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(gutter - Space.x2,
          dense ? Space.x1 : Space.x4, gutter - Space.x2, dense ? 0 : Space.x1),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              button: collapsible,
              expanded: collapsible ? !collapsed : null,
              child: InkWell(
                onTap: collapsible ? toggle : null,
                borderRadius: Radii.buttonAll,
                child: Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                      horizontal: Space.x2, vertical: dense ? 6 : Space.x2),
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textDirection: group.kind == GroupKind.section ||
                                  group.kind == GroupKind.tag ||
                                  group.kind == GroupKind.list
                              ? contentDirection(
                                  title, Directionality.of(context))
                              : null,
                          style: (dense ? context.type.body : context.type.titleM)
                              .copyWith(
                                  color: options?.titleColor ??
                                      (dense ? colors.inkMuted : colors.ink)),
                        ),
                      ),
                      if (count > 0) ...[
                        const SizedBox(width: Space.x2),
                        Text(
                          fmt.number(count),
                          style: context.type.titleM.tabular.copyWith(
                            color: colors.inkMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      if (subtitle != null) ...[
                        const SizedBox(width: Space.x2),
                        Flexible(
                          child: Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.type.bodyS
                                .copyWith(color: colors.inkMuted),
                          ),
                        ),
                      ],
                      if (collapsible) ...[
                        const SizedBox(width: Space.x1),
                        AppIcon(
                          collapsed ? Ph.caretRight : Ph.caretDown,
                          size: 14,
                          color: colors.inkFaint,
                          semanticLabel: collapsed
                              ? l10n.actionExpand
                              : l10n.actionCollapse,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (options?.trailing != null) options!.trailing!,
        ],
      ),
    );
  }
}

/// What a row is doing in the list.
enum _Phase { steady, entering, leaving }

/// Grows a row in when it appears and shrinks it away when it leaves, over
/// 200 ms. It is always present with the same shape, so a row keeps its
/// state (and any gesture in flight) while its phase changes.
class _RowMotion extends StatefulWidget {
  const _RowMotion({
    super.key,
    required this.phase,
    required this.child,
    required this.onGone,
  });

  final _Phase phase;
  final Widget child;

  /// Called once a leaving row has finished collapsing.
  final VoidCallback onGone;

  @override
  State<_RowMotion> createState() => _RowMotionState();
}

class _RowMotionState extends State<_RowMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Motion.enter,
    value: widget.phase == _Phase.entering ? 0 : 1,
  );
  late final Animation<double> _size =
      CurvedAnimation(parent: _controller, curve: Motion.enterCurve);

  @override
  void initState() {
    super.initState();
    if (widget.phase == _Phase.entering) {
      _controller.forward();
    } else if (widget.phase == _Phase.leaving) {
      _leave();
    }
  }

  @override
  void didUpdateWidget(_RowMotion old) {
    super.didUpdateWidget(old);
    if (widget.phase == old.phase) return;
    if (widget.phase == _Phase.leaving) {
      _leave();
    } else if (old.phase == _Phase.leaving) {
      // The row came back before it had finished leaving.
      _controller.forward();
    }
  }

  void _leave() {
    _controller.reverse().whenCompleteOrCancel(() {
      if (mounted && widget.phase == _Phase.leaving) widget.onGone();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizeTransition(
        sizeFactor: _size,
        alignment: Alignment.topCenter,
        child: FadeTransition(opacity: _controller, child: widget.child),
      );
}
