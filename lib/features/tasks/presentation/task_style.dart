import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/tile_checkbox.dart';
import '../../../core/l10n/bidi.dart';
import '../../../core/l10n/fmt.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/task.dart';

/// Row sizes for the current idiom and density (§6.4): 56 on touch, 44 on
/// desktop comfortable, 36 on desktop compact.
class RowMetrics {
  const RowMetrics({required this.minHeight, required this.tileTarget});

  final double minHeight;

  /// The checkbox's tap target: 48 on touch, 32 with a pointer.
  final double tileTarget;

  /// Space between the tap target's edge and the drawn 22 px tile.
  double get tileInset => (tileTarget - TileCheckbox.size) / 2;
}

final rowMetricsProvider = Provider<RowMetrics>((ref) {
  if (ref.watch(inputIdiomProvider) == InputIdiom.touch) {
    return const RowMetrics(minHeight: 56, tileTarget: 48);
  }
  final density = ref.watch(settingsProvider.select((s) => s.density));
  return density == DensitySetting.compact
      ? const RowMetrics(minHeight: 36, tileTarget: 32)
      : const RowMetrics(minHeight: 44, tileTarget: 32);
});

extension PriorityStyle on Priority {
  /// High is pomegranate, medium strong saffron, low lapis, none faint ink.
  Color color(AppColors colors) => switch (this) {
        Priority.high => colors.pomegranate,
        Priority.medium => colors.saffronStrong,
        Priority.low => colors.lapis,
        Priority.none => colors.inkFaint,
      };

  String label(AppLocalizations l10n) => switch (this) {
        Priority.high => l10n.priorityHigh,
        Priority.medium => l10n.priorityMedium,
        Priority.low => l10n.priorityLow,
        Priority.none => l10n.priorityNone,
      };

  /// Priority is never colour alone: it always carries a flag.
  IconData get icon => this == Priority.none ? Ph.flag : PhFill.flag;
}

extension TaskTileState on Task {
  TileState get tileState {
    if (isNote) return TileState.note;
    return switch (status) {
      TaskStatus.open => TileState.open,
      TaskStatus.done => TileState.done,
      TaskStatus.wontDo => TileState.wontDo,
    };
  }
}

Color tileColorOf(AppColors colors, String? name) =>
    colors.tile(TileColor.parse(name));

/// The direction of text the user typed: from its first strong character,
/// falling back to the interface direction.
TextDirection contentDirection(String text, TextDirection fallback) =>
    switch (firstStrongDirection(text)) {
      TextFlow.rtl => TextDirection.rtl,
      TextFlow.ltr => TextDirection.ltr,
      null => fallback,
    };

/// Start alignment of the interface as a physical alignment, so user text
/// keeps lining up with its neighbours whatever its own direction is.
TextAlign interfaceStart(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
        ? TextAlign.right
        : TextAlign.left;

/// The planned date and time as one phrase: "Today 14:30", "Fri".
String dueLabel(Task task, Fmt fmt, Day today, {bool long = false}) {
  final due = task.dueDate;
  if (due == null) return '';
  final date = long
      ? fmt.relativeDay(due, today: today)
      : fmt.rowDate(due, today: today);
  final minutes = task.dueMinutes;
  return minutes == null ? date : '$date ${fmt.time(minutes)}';
}

/// What a screen reader says for a task row: "Pick up parcel, today 14:30,
/// high priority, not completed".
String taskSemanticLabel({
  required TaskItem item,
  required Fmt fmt,
  required Day today,
  required int minutesNow,
  String? listName,
}) {
  final l10n = fmt.l10n;
  final task = item.task;
  final parts = <String>[task.title];
  if (task.isNote) parts.add(l10n.a11yNote);
  if (task.dueDate != null) {
    parts.add(dueLabel(task, fmt, today, long: true));
  }
  if (task.isOverdue(today, minutesNow)) parts.add(l10n.a11yOverdue);
  if (task.priority != Priority.none) {
    parts.add(l10n.a11yPriority(task.priority.name));
  }
  if (listName != null) parts.add(listName);
  if (item.hasSubtasks) {
    parts.add(fmt.digits(l10n.a11ySubtasks(item.subtaskDone, item.subtaskTotal)));
  }
  if (task.pinned) parts.add(l10n.a11yPinned);
  if (task.isRecurring) parts.add(l10n.a11yRepeats);
  if (item.reminderCount > 0) parts.add(l10n.a11yHasReminder);
  if (task.notes.trim().isNotEmpty) parts.add(l10n.a11yHasNotes);
  if (!task.isNote) parts.add(l10n.a11yStatus(task.status.name));
  return parts.where((part) => part.isNotEmpty).join(', ');
}
