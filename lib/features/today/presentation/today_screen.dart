import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/providers.dart';
import '../../lists/domain/task_list.dart';
import '../../quick_add/application/add_context.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/domain/app_settings.dart';
import '../../tasks/application/task_actions.dart';
import '../../tasks/application/task_ui_state.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/domain/task_view.dart';
import '../../tasks/presentation/task_list_view.dart';
import '../../tasks/presentation/task_row.dart';
import '../../tasks/presentation/task_screen.dart';
import '../application/today_providers.dart';
import '../domain/day_progress.dart';
import 'day_arc.dart';

/// Today, the home screen (§3.6): the date with the Day Arc, then what is
/// overdue, today's tasks in time order, and what was completed today.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(fmtProvider);
    final today = ref.watch(todayProvider);
    final minutesNow = ref.watch(minutesNowProvider);
    final lingering = ref.watch(lingeringProvider);
    final async = ref.watch(todayItemsProvider);
    final items = async.value ?? const <TaskItem>[];
    final wide = LayoutSize.of(context).isWide;

    final groups = TaskViewBuilder(
      items: items,
      today: today,
      sort: SortMode.dueDate,
      group: GroupMode.dueDate,
      lingering: lingering,
      minutesNow: minutesNow,
      nest: false,
    ).build();

    final overdueIds = [
      for (final group in groups)
        if (group.kind == GroupKind.overdue)
          for (final row in group.rows) row.id
    ];
    final anyLeft = groups.any(
        (group) => group.kind != GroupKind.completed && group.rows.isNotEmpty);
    final anyDone = groups.any((group) => group.kind == GroupKind.completed);

    final weekday = fmt.capitalise(fmt.weekday(today.weekday));
    return TaskScreen(
      title: l10n.navToday,
      titleWidget: wide
          ? _WideTitle(loaded: async.hasValue)
          : Text(weekday,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.type.titleL),
      viewKey: 'today',
      groups: groups,
      showList: true,
      addContext: AddContext(dueDate: today),
      emptyMessage: l10n.emptyToday,
      header: [
        if (!wide)
          SliverToBoxAdapter(child: _TodayHeader(loaded: async.hasValue)),
        if (!anyLeft && anyDone)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                  LayoutSize.of(context).gutter,
                  Space.x6,
                  LayoutSize.of(context).gutter,
                  Space.x2),
              child: Text(
                l10n.emptyToday,
                style: context.type.body
                    .copyWith(color: context.colors.inkMuted),
              ),
            ),
          ),
      ],
      groupOptions: (group) => switch (group.kind) {
        GroupKind.overdue => GroupOptions(
            trailing: TextButton(
              key: const ValueKey('reschedule-all'),
              onPressed: () =>
                  ref.read(taskActionsProvider).rescheduleToToday(overdueIds),
              child: Text(l10n.rescheduleAll),
            ),
          ),
        GroupKind.today => const GroupOptions(
            showDate: false, timePlacement: TimePlacement.leading),
        _ => const GroupOptions(),
      },
    );
  }
}

/// The phone header under the weekday: the large date, the date in the
/// other calendar, and the Day Arc.
class _TodayHeader extends ConsumerWidget {
  const _TodayHeader({required this.loaded});

  final bool loaded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final type = context.type;
    final fmt = ref.watch(fmtProvider);
    final profile = ref.watch(localeProfileProvider);
    final today = ref.watch(todayProvider);
    final gutter = LayoutSize.of(context).gutter;
    final parts = fmt.dateParts(today);

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(gutter, 0, gutter, Space.x2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            label: fmt.fullDate(today),
            excludeSemantics: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(parts.number, style: type.display.tabular),
                const SizedBox(width: Space.x2),
                Flexible(
                  child: Text(
                    parts.month,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.titleL.copyWith(color: colors.inkMuted),
                  ),
                ),
              ],
            ),
          ),
          if (profile.hasSecondaryCalendar)
            Text(
              fmt.secondaryDate(today),
              style: type.bodyS.copyWith(color: colors.inkMuted),
            ),
          const SizedBox(height: Space.x3),
          _ArcRow(loaded: loaded, height: 40),
        ],
      ),
    );
  }
}

/// The desktop title row: "Saturday 28 November", the other calendar's
/// date, and the Day Arc at the end edge.
class _WideTitle extends ConsumerWidget {
  const _WideTitle({required this.loaded});

  final bool loaded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final type = context.type;
    final fmt = ref.watch(fmtProvider);
    final profile = ref.watch(localeProfileProvider);
    final today = ref.watch(todayProvider);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  fmt.capitalise(fmt.weekdayDate(today)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.titleL,
                ),
              ),
              if (profile.hasSecondaryCalendar) ...[
                const SizedBox(width: Space.x3),
                Text(
                  fmt.secondaryDate(today),
                  maxLines: 1,
                  style: type.bodyS.copyWith(color: colors.inkMuted),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: Space.x6),
        SizedBox(width: 240, child: _ArcRow(loaded: loaded, height: 30)),
      ],
    );
  }
}

/// The Day Arc with its counter ("3 of 7", or "Day done."). Tapping it
/// shows today's summary.
class _ArcRow extends ConsumerWidget {
  const _ArcRow({required this.loaded, required this.height});

  final bool loaded;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final type = context.type;
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(fmtProvider);
    final today = ref.watch(todayProvider);
    final progress = ref.watch(dayProgressProvider);
    final celebrated =
        ref.watch(settingsProvider.select((s) => s.dayDoneCelebrated));

    // Until the first answer from the database the arc waits, so it never
    // mistakes loading for a day just finished.
    if (!loaded) return SizedBox(height: height);

    final String? label;
    if (progress.isComplete) {
      label = l10n.dayDone;
    } else if (progress.isEmpty) {
      label = null;
    } else {
      label = fmt.digits(l10n.dayArcCount(progress.done, progress.total));
    }

    return Semantics(
      button: true,
      label: progress.isComplete
          ? l10n.dayDone
          : fmt.digits(l10n.dayArcSemantics(progress.done, progress.total)),
      excludeSemantics: true,
      onTap: () => _showSummary(context, ref, progress),
      child: InkWell(
        key: const ValueKey('day-arc'),
        borderRadius: Radii.buttonAll,
        onTap: () => _showSummary(context, ref, progress),
        child: Row(
          children: [
            Expanded(
              child: DayArc(
                progress: progress,
                height: height,
                celebrate: celebrated != today.toIso(),
                onCelebrated: () => ref
                    .read(settingsProvider.notifier)
                    .set(SettingKeys.dayDoneCelebrated, today.toIso()),
              ),
            ),
            if (label != null) ...[
              const SizedBox(width: Space.x3),
              Text(
                label,
                style: type.label.tabular.copyWith(
                  color: progress.isComplete
                      ? colors.saffronText
                      : colors.inkMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static Future<void> _showSummary(
      BuildContext context, WidgetRef ref, DayProgress progress) {
    final l10n = AppLocalizations.of(context);
    final fmt = ref.read(fmtProvider);
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.todaySummaryTitle),
        content: Text(
            fmt.digits(l10n.todaySummaryBody(progress.done, progress.left))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.actionClose),
          ),
        ],
      ),
    );
  }
}
