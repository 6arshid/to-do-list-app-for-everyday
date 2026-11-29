import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/app_icon.dart';
import '../../../core/l10n/fmt.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/locale_profile.dart';
import '../../../core/providers.dart';
import '../../../core/time/date_shortcuts.dart';
import '../../../core/time/day.dart';
import '../../quick_add/application/add_context.dart';
import '../../quick_add/presentation/composer.dart';
import '../../tasks/application/task_providers.dart';
import '../../tasks/application/task_ui_state.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/domain/task_repository.dart';
import '../../tasks/domain/task_view.dart';
import '../../tasks/presentation/task_list_view.dart';
import '../../tasks/presentation/task_row.dart';
import '../../tasks/presentation/task_screen.dart';

/// Upcoming (§3.6): one continuous agenda by day from today, loading more
/// days as it scrolls, with a week strip at the top for jumping. Dragging a
/// task to another day reschedules it; empty days are thin rows that take
/// a drop and offer to add.
class UpcomingScreen extends ConsumerStatefulWidget {
  const UpcomingScreen({super.key});

  /// Days loaded at first and added each time the end comes near.
  static const pageDays = 35;

  @override
  ConsumerState<UpcomingScreen> createState() => _UpcomingScreenState();
}

class _UpcomingScreenState extends ConsumerState<UpcomingScreen> {
  final _scroll = ScrollController();
  final _listKey = GlobalKey<TaskListViewState>();
  int _days = UpcomingScreen.pageDays;

  /// The day at the top of the agenda, which the strip follows.
  Day? _topDay;

  /// The week the strip shows when the user has moved it by hand.
  Day? _stripWeek;

  /// What the agenda showed last. A longer range is a new query, and while
  /// it loads the agenda keeps showing this instead of going blank.
  List<TaskItem> _lastItems = const [];

  /// Set while more days are being added, so one frame adds them once.
  bool _growing = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  static String _keyOf(Day day) => 'day:${day.toIso()}';

  static Day? _dayOf(String? key) => key == null || !key.startsWith('day:')
      ? null
      : Day.tryParse(key.substring(4));

  void _onScroll() {
    final position = _scroll.position;
    if (position.extentAfter < 900 && !_growing) {
      _growing = true;
      setState(() => _days += UpcomingScreen.pageDays);
      WidgetsBinding.instance.addPostFrameCallback((_) => _growing = false);
    }
    final top = _dayOf(_listKey.currentState?.topGroupKey());
    if (top != null && top != _topDay) {
      setState(() {
        _topDay = top;
        _stripWeek = null;
      });
    }
  }

  Future<void> _jumpTo(Day day) async {
    final today = ref.read(todayProvider);
    if (day < today) return;
    final needed = day.differenceInDays(today) + 1;
    setState(() {
      if (needed > _days) _days = needed + UpcomingScreen.pageDays;
      _topDay = day;
    });
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    await _listKey.currentState?.revealGroup(_keyOf(day));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(fmtProvider);
    final today = ref.watch(todayProvider);
    final profile = ref.watch(localeProfileProvider);
    final lingering = ref.watch(lingeringProvider);
    final end = today.addDays(_days - 1);
    final items = ref
            .watch(tasksProvider(TaskQuery(dueFrom: today, dueTo: end)))
            .value ??
        _lastItems;
    _lastItems = items;
    final groups = groupByDay(
      items,
      from: today,
      to: end,
      lingering: lingering,
      keepEmpty: true,
    );

    final busyDays = {
      for (final item in items)
        if (item.task.isOpen && item.task.dueDate != null) item.task.dueDate!,
    };
    final top = _topDay ?? today;
    final week =
        _stripWeek ??
        DateShortcuts.startOfWeek(
          top < today ? today : top,
          profile.firstDayOfWeek,
        );

    return TaskScreen(
      title: l10n.navUpcoming,
      viewKey: 'upcoming',
      groups: groups,
      showList: true,
      reorderable: true,
      addContext: AddContext(dueDate: today),
      listKey: _listKey,
      scrollController: _scroll,
      belowHeader: _WeekStrip(
        weekStart: week,
        today: today,
        selected: top,
        busyDays: busyDays,
        onSelect: _jumpTo,
        onShift: (weeks) =>
            setState(() => _stripWeek = week.addDays(7 * weeks)),
      ),
      groupOptions: (group) {
        final day = group.day!;
        final empty = group.rows.isEmpty;
        // "Today · 28 November", "Monday · 30 November"; an empty day is
        // thinner and shorter: "Wed 2 Dec · Nothing planned".
        final relative = day == today
            ? l10n.dayToday
            : (day == today.addDays(1) ? l10n.dayTomorrow : null);
        final String title;
        final List<String> notes;
        if (!empty) {
          title = relative ?? fmt.capitalise(fmt.weekday(day.weekday));
          notes = [fmt.dayMonth(day)];
        } else if (relative != null) {
          title = relative;
          notes = [fmt.dayMonthShort(day), l10n.emptyUpcomingDay];
        } else {
          title = fmt.capitalise(fmt.shortDate(day));
          notes = [l10n.emptyUpcomingDay];
        }
        return GroupOptions(
          title: title,
          showCount: false,
          showDate: false,
          timePlacement: TimePlacement.leading,
          dense: empty,
          collapsible: !empty,
          subtitle: notes.join(' · '),
          trailing: empty
              ? IconButton(
                  tooltip: l10n.addToDay,
                  visualDensity: VisualDensity.compact,
                  onPressed: () =>
                      showComposer(context, AddContext(dueDate: day)),
                  icon: const AppIcon(Ph.plus, size: 18),
                )
              : null,
        );
      },
      actions: [
        if (_topDay != null && _topDay != today)
          IconButton(
            tooltip: l10n.goToToday,
            onPressed: () => _jumpTo(today),
            icon: const AppIcon(Ph.sunHorizon),
          ),
      ],
    );
  }
}

/// Seven days of the week the agenda is in. Tapping a day jumps to it; the
/// arrows move a week. Today is ringed, the day at the top of the agenda is
/// filled, and a dot marks days with tasks.
class _WeekStrip extends ConsumerWidget {
  const _WeekStrip({
    required this.weekStart,
    required this.today,
    required this.selected,
    required this.busyDays,
    required this.onSelect,
    required this.onShift,
  });

  final Day weekStart;
  final Day today;
  final Day selected;
  final Set<Day> busyDays;
  final ValueChanged<Day> onSelect;
  final ValueChanged<int> onShift;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final type = context.type;
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(fmtProvider);
    final profile = ref.watch(localeProfileProvider);
    final gutter = LayoutSize.of(context).gutter;
    final canGoBack = weekStart.addDays(-1) >= today;

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        gutter - Space.x3,
        0,
        gutter - Space.x3,
        Space.x2,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          // Day cells stay tile-sized on wide windows.
          constraints: const BoxConstraints(maxWidth: 520),
          child: _row(context, l10n, fmt, profile, colors, type, canGoBack),
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    AppLocalizations l10n,
    Fmt fmt,
    LocaleProfile profile,
    AppColors colors,
    AppType type,
    bool canGoBack,
  ) {
    return Row(
      children: [
        IconButton(
          tooltip: l10n.previousWeek,
          onPressed: canGoBack ? () => onShift(-1) : null,
          icon: const AppIcon(Ph.caretLeft, size: 18),
        ),
        for (var i = 0; i < 7; i++)
          Expanded(
            child: _StripDay(
              day: weekStart.addDays(i),
              weekday: fmt.weekdayNarrow(weekStart.addDays(i).weekday),
              number: fmt.dayOfMonth(weekStart.addDays(i)),
              label: fmt.weekdayDate(weekStart.addDays(i)),
              isToday: weekStart.addDays(i) == today,
              isSelected: weekStart.addDays(i) == selected,
              isPast: weekStart.addDays(i) < today,
              isWeekend: profile.weekendDays.contains(
                weekStart.addDays(i).weekday,
              ),
              busy: busyDays.contains(weekStart.addDays(i)),
              onTap: () => onSelect(weekStart.addDays(i)),
              colors: colors,
              type: type,
            ),
          ),
        IconButton(
          tooltip: l10n.nextWeek,
          onPressed: () => onShift(1),
          icon: const AppIcon(Ph.caretRight, size: 18),
        ),
      ],
    );
  }
}

class _StripDay extends StatelessWidget {
  const _StripDay({
    required this.day,
    required this.weekday,
    required this.number,
    required this.label,
    required this.isToday,
    required this.isSelected,
    required this.isPast,
    required this.isWeekend,
    required this.busy,
    required this.onTap,
    required this.colors,
    required this.type,
  });

  final Day day;
  final String weekday;
  final String number;
  final String label;
  final bool isToday;
  final bool isSelected;
  final bool isPast;
  final bool isWeekend;
  final bool busy;
  final VoidCallback onTap;
  final AppColors colors;
  final AppType type;

  @override
  Widget build(BuildContext context) {
    final foreground = isPast
        ? colors.inkFaint
        : (isSelected
              ? colors.onPrimaryContainer
              : (isToday ? colors.primary : colors.ink));
    return Semantics(
      button: !isPast,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Material(
          color: isSelected && !isPast
              ? colors.primaryContainer
              : (isWeekend && !isPast ? colors.surfaceAlt : Colors.transparent),
          shape: RoundedRectangleBorder(
            borderRadius: Radii.chipAll,
            side: isToday && !isSelected
                ? BorderSide(color: colors.primary, width: 2)
                : BorderSide.none,
          ),
          child: InkWell(
            onTap: isPast ? null : onTap,
            borderRadius: Radii.chipAll,
            child: SizedBox(
              height: 56,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    weekday,
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.3),
                    style: type.caption.copyWith(
                      color: isPast ? colors.inkFaint : colors.inkMuted,
                    ),
                  ),
                  Text(
                    number,
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.3),
                    style: type.label.tabular.copyWith(
                      color: foreground,
                      fontWeight: isToday || isSelected
                          ? FontWeight.w700
                          : FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: busy && !isPast
                          ? colors.primary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
