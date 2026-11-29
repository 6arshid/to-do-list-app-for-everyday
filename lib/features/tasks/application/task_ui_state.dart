import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tasks that were just completed and stay where they are for a moment
/// (struck through) before moving to the Completed group.
class LingeringTasks extends Notifier<Set<String>> {
  /// How long a completed row waits before it moves.
  static const delay = Duration(milliseconds: 600);

  final _timers = <Timer>[];

  @override
  Set<String> build() {
    ref.onDispose(() {
      for (final timer in _timers) {
        timer.cancel();
      }
    });
    return const {};
  }

  /// Keeps [ids] in place for [delay]. [standIns] maps the completed copy of
  /// a recurring task to the task it was copied from (see [RowStandIns]).
  void hold(Iterable<String> ids, {Map<String, String> standIns = const {}}) {
    final held = ids.toList();
    if (held.isEmpty) return;
    if (standIns.isNotEmpty) {
      ref.read(rowStandInsProvider.notifier).add(standIns);
    }
    state = {...state, ...held};
    late final Timer timer;
    timer = Timer(delay, () {
      _timers.remove(timer);
      release(held);
    });
    _timers.add(timer);
  }

  void release(Iterable<String> ids) {
    ref.read(rowStandInsProvider.notifier).remove(ids);
    final next = {...state}..removeAll(ids);
    if (next.length != state.length) state = next;
  }
}

final lingeringProvider =
    NotifierProvider<LingeringTasks, Set<String>>(LingeringTasks.new);

/// Completing a recurring task writes a completed copy and moves the task
/// itself to its next date. While the copy lingers it stands in for the
/// task: it takes over the task's row, so the tile animates in place
/// instead of one row leaving and another arriving. Maps copy id to the id
/// of the task it was copied from.
class RowStandIns extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() => const {};

  void add(Map<String, String> standIns) => state = {...state, ...standIns};

  void remove(Iterable<String> copyIds) {
    if (!copyIds.any(state.containsKey)) return;
    state = {...state}..removeWhere((copy, _) => copyIds.contains(copy));
  }
}

final rowStandInsProvider =
    NotifierProvider<RowStandIns, Map<String, String>>(RowStandIns.new);

/// The task shown in the detail pane or sheet, if any.
class OpenTask extends Notifier<String?> {
  @override
  String? build() => null;

  void open(String id) => state = id;

  void close() => state = null;
}

final openTaskProvider = NotifierProvider<OpenTask, String?>(OpenTask.new);

/// The tasks picked for a bulk action. Empty when not selecting.
class TaskSelection extends Notifier<Set<String>> {
  /// The last task toggled, the anchor for Shift-click ranges.
  String? anchor;

  @override
  Set<String> build() => const {};

  bool get isActive => state.isNotEmpty;

  void toggle(String id) {
    final next = {...state};
    if (!next.remove(id)) next.add(id);
    anchor = id;
    state = next;
  }

  void selectOnly(String id) {
    anchor = id;
    state = {id};
  }

  /// Selects everything from the anchor to [id] within [orderedIds], the
  /// rows as they are shown.
  void selectRange(String id, List<String> orderedIds) {
    final from = anchor == null ? -1 : orderedIds.indexOf(anchor!);
    final to = orderedIds.indexOf(id);
    if (from < 0 || to < 0) {
      toggle(id);
      return;
    }
    final lo = from < to ? from : to;
    final hi = from < to ? to : from;
    state = {...state, ...orderedIds.sublist(lo, hi + 1)};
  }

  void selectAll(Iterable<String> ids) => state = ids.toSet();

  void clear() {
    anchor = null;
    if (state.isNotEmpty) state = const {};
  }
}

final selectionProvider =
    NotifierProvider<TaskSelection, Set<String>>(TaskSelection.new);

/// Parent tasks whose subtasks are folded away. Kept for the session.
class CollapsedTasks extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void toggle(String id) {
    final next = {...state};
    if (!next.remove(id)) next.add(id);
    state = next;
  }
}

final collapsedTasksProvider =
    NotifierProvider<CollapsedTasks, Set<String>>(CollapsedTasks.new);

/// Group headers folded away, by view and group key. The Completed group
/// starts collapsed; everything else starts open.
class CollapsedGroups extends Notifier<Map<String, bool>> {
  @override
  Map<String, bool> build() => const {};

  bool isCollapsed(String viewKey, String groupKey) =>
      state['$viewKey|$groupKey'] ?? groupKey == 'completed';

  void toggle(String viewKey, String groupKey) {
    final key = '$viewKey|$groupKey';
    state = {...state, key: !isCollapsed(viewKey, groupKey)};
  }
}

final collapsedGroupsProvider =
    NotifierProvider<CollapsedGroups, Map<String, bool>>(CollapsedGroups.new);

/// The row that keyboard navigation is on, by task id.
class FocusedTask extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? id) => state = id;
}

final focusedTaskProvider =
    NotifierProvider<FocusedTask, String?>(FocusedTask.new);
