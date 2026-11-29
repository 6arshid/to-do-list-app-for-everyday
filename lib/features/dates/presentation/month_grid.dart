import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/app_icon.dart';
import '../../../core/l10n/calendar/month_layout.dart';
import '../../../core/providers.dart';
import '../../../core/time/day.dart';

/// The one calendar grid in the app, used by the date picker and the
/// calendar views. It draws a month of either calendar with the user's week
/// start, tints weekend days, marks today, and can show the other
/// calendar's day number and ISO week numbers.
class MonthGrid extends ConsumerWidget {
  const MonthGrid({
    super.key,
    required this.layout,
    this.selected,
    this.onSelected,
    this.cellHeight = 44,
    this.cellBuilder,
    this.showWeekdayHeader = true,
    this.showWeekNumbers,
  });

  final MonthLayout layout;
  final Day? selected;
  final ValueChanged<Day>? onSelected;
  final double cellHeight;

  /// Extra content under the day number (task chips in the calendar view).
  final Widget Function(BuildContext context, Day day, bool inMonth)?
      cellBuilder;
  final bool showWeekdayHeader;

  /// Overrides the profile (on in Danish, off elsewhere by default).
  final bool? showWeekNumbers;

  static const double weekNumberWidth = 28;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final type = context.type;
    final fmt = ref.watch(fmtProvider);
    final profile = ref.watch(localeProfileProvider);
    final today = ref.watch(todayProvider);
    final weekNumbers = showWeekNumbers ?? profile.showWeekNumbers;
    final kind = layout.calendar.kind;
    final secondary = profile.hasSecondaryCalendar;

    Widget weekNumberCell(Day firstOfRow) {
      // The ISO week of a row is the week its Thursday falls in.
      final thursday = firstOfRow.nextOrSame(DateTime.thursday);
      return SizedBox(
        width: weekNumberWidth,
        height: cellHeight,
        child: Center(
          child: Text(
            fmt.number(isoWeekOf(thursday).week),
            style: type.caption.tabular.copyWith(color: colors.inkFaint),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showWeekdayHeader)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.x1),
            child: Row(
              children: [
                if (weekNumbers) const SizedBox(width: weekNumberWidth),
                for (final weekday in profile.weekdayOrder)
                  Expanded(
                    child: Center(
                      child: Text(
                        fmt.weekdayNarrow(weekday),
                        semanticsLabel: fmt.weekday(weekday),
                        style: type.caption.copyWith(
                          color: profile.weekendDays.contains(weekday)
                              ? colors.inkFaint
                              : colors.inkMuted,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        for (var week = 0; week < layout.weekCount; week++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (weekNumbers) weekNumberCell(layout.days[week * 7]),
              for (final day in layout.week(week))
                Expanded(
                  child: _DayCell(
                    day: day,
                    label: fmt.dayOfMonth(day, calendar: kind),
                    secondaryLabel: secondary
                        ? fmt.dayOfMonth(day, calendar: kind.other)
                        : null,
                    semanticLabel: fmt.weekdayDate(day, calendar: kind),
                    inMonth: layout.contains(day),
                    isToday: day == today,
                    isSelected: day == selected,
                    isWeekend: profile.weekendDays.contains(day.weekday),
                    height: cellHeight,
                    onTap: onSelected == null ? null : () => onSelected!(day),
                    extra: cellBuilder?.call(
                        context, day, layout.contains(day)),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.label,
    required this.semanticLabel,
    required this.inMonth,
    required this.isToday,
    required this.isSelected,
    required this.isWeekend,
    required this.height,
    this.secondaryLabel,
    this.onTap,
    this.extra,
  });

  final Day day;
  final String label;
  final String? secondaryLabel;
  final String semanticLabel;
  final bool inMonth;
  final bool isToday;
  final bool isSelected;
  final bool isWeekend;
  final double height;
  final VoidCallback? onTap;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;

    final Color foreground;
    if (isSelected) {
      foreground = colors.onPrimary;
    } else if (!inMonth) {
      foreground = colors.inkFaint;
    } else if (isToday) {
      foreground = colors.primary;
    } else {
      foreground = colors.ink;
    }

    // A rounded tile, never a circle: filled when selected, ringed for
    // today, softly tinted on weekend days.
    final marker = Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: isSelected
            ? colors.primary
            : (isWeekend && inMonth ? colors.surfaceAlt : null),
        borderRadius: Radii.chipAll,
        border: isToday && !isSelected
            ? Border.all(color: colors.primary, width: 2)
            : null,
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
            style: type.caption.tabular.copyWith(
              height: 1.15,
              fontWeight:
                  isToday || isSelected ? FontWeight.w700 : FontWeight.w500,
              color: foreground,
            ),
          ),
          if (secondaryLabel != null)
            Text(
              secondaryLabel!,
              textScaler: TextScaler.noScaling,
              // The other calendar's day, in the small type the brief asks
              // for: the one size below the scale, used only here.
              style: type.caption.tabular.copyWith(
                fontSize: 9,
                height: 1.1,
                color: isSelected
                    ? colors.onPrimary
                    : (inMonth ? colors.inkMuted : colors.inkFaint),
              ),
            ),
        ],
      ),
    );

    final content = SizedBox(
      height: extra == null ? height : null,
      child: extra == null
          ? Center(child: marker)
          : ConstrainedBox(
              constraints: BoxConstraints(minHeight: height),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: Space.x1),
                  marker,
                  extra!,
                ],
              ),
            ),
    );

    return Semantics(
      label: semanticLabel,
      selected: isSelected,
      button: onTap != null,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: Radii.chipAll,
        child: content,
      ),
    );
  }
}

/// The month title with previous, next and today buttons.
class MonthHeader extends ConsumerWidget {
  const MonthHeader({
    super.key,
    required this.layout,
    required this.onShift,
    this.onToday,
    this.trailing = const [],
    this.titleStyle,
  });

  final MonthLayout layout;

  /// Called with -1 or 1.
  final ValueChanged<int> onShift;
  final VoidCallback? onToday;
  final List<Widget> trailing;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fmt = ref.watch(fmtProvider);
    final l10n = ref.watch(l10nProvider);
    final type = context.type;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              fmt.monthYear(layout.year, layout.month,
                  calendar: layout.calendar.kind),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: titleStyle ?? type.titleM,
            ),
          ),
        ),
        if (onToday != null)
          IconButton(
            tooltip: l10n.goToToday,
            onPressed: onToday,
            icon: const AppIcon(Ph.sunHorizon, size: 20),
          ),
        IconButton(
          tooltip: l10n.previousMonth,
          onPressed: () => onShift(-1),
          // The caret mirrors with the text direction, so "previous" always
          // points towards the start edge.
          icon: const AppIcon(Ph.caretLeft, size: 20),
        ),
        IconButton(
          tooltip: l10n.nextMonth,
          onPressed: () => onShift(1),
          icon: const AppIcon(Ph.caretRight, size: 20),
        ),
        ...trailing,
      ],
    );
  }
}
