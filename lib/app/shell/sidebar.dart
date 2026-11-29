import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/metrics.dart';
import '../../core/design/typography.dart';
import '../../core/design/widgets/app_icon.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/providers.dart';
import '../../features/lists/domain/task_list.dart';
import '../../features/lists/presentation/lists_nav.dart';
import '../../features/tasks/application/task_providers.dart';
import '../../features/tasks/domain/task_repository.dart';
import '../../features/tasks/presentation/task_style.dart';
import 'destinations.dart';

/// The navigation pane of wide layouts.
class Sidebar extends ConsumerWidget {
  const Sidebar({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final fmt = ref.watch(fmtProvider);
    final counts = ref.watch(taskCountsProvider).value ?? const TaskCounts();

    void open(String target) => context.go(target);

    Widget item(Destination destination, {int count = 0}) => SidebarItem(
          icon: destination.icon,
          selectedIcon: destination.selectedIcon,
          label: destination.label(l10n),
          selected: _isSelected(destination),
          count: count == 0 ? null : fmt.number(count),
          onTap: () => open(destination.location),
        );

    return ColoredBox(
      color: colors.surface,
      child: FocusTraversalGroup(
        child: ListView(
          padding: const EdgeInsetsDirectional.symmetric(
              horizontal: Space.x3, vertical: Space.x4),
          children: [
            item(Destination.today, count: counts.today),
            item(Destination.upcoming),
            item(Destination.inbox, count: counts.byList[inboxListId] ?? 0),
            item(Destination.calendar),
            SmartNavRows(
              kinds: const [
                SmartList.tomorrow,
                SmartList.next7Days,
                SmartList.all,
              ],
              location: location,
              onOpen: open,
            ),
            const _Rule(),
            ListsNavSection(location: location, onOpen: open),
            TagsNavSection(location: location, onOpen: open),
            const _Rule(),
            item(Destination.habits),
            item(Destination.focus),
            item(Destination.matrix),
            item(Destination.countdowns),
            item(Destination.statistics),
            const _Rule(),
            SmartNavRows(
              kinds: const [
                SmartList.completed,
                SmartList.wontDo,
                SmartList.trash,
              ],
              location: location,
              onOpen: open,
            ),
            item(Destination.settings),
          ],
        ),
      ),
    );
  }

  bool _isSelected(Destination destination) {
    if (destination == Destination.lists) return location == Routes.lists;
    return locationIsUnder(location, destination.location);
  }
}

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.symmetric(
            vertical: Space.x2, horizontal: Space.x2),
        child: Divider(color: context.colors.outline),
      );
}

/// One row of navigation: an icon or badge, a label, and an optional count
/// or control at the end edge. Used by the sidebar and by the Lists screen.
class SidebarItem extends ConsumerWidget {
  const SidebarItem({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.selectedIcon,
    this.leading,
    this.count,
    this.trailing,
    this.indent = 0,
    this.dimmed = false,
    this.onSecondaryTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final IconData? selectedIcon;

  /// Replaces the icon, for list badges and tag marks.
  final Widget? leading;

  /// Already formatted in the user's digits.
  final String? count;

  /// Replaces the count (a folder's caret).
  final Widget? trailing;
  final double indent;

  /// Archived lists read fainter.
  final bool dimmed;

  /// Opens the context menu: right-click, or a long press on touch.
  final void Function(Offset globalPosition)? onSecondaryTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final touch = ref.watch(inputIdiomProvider) == InputIdiom.touch;
    final foreground = selected
        ? colors.onPrimaryContainer
        : (dimmed ? colors.inkMuted : colors.ink);
    final direction = Directionality.of(context);

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 1),
      child: Material(
        color: selected ? colors.primaryContainer : Colors.transparent,
        borderRadius: Radii.buttonAll,
        child: Builder(
          builder: (context) => InkWell(
            onTap: onTap,
            onSecondaryTapUp: onSecondaryTap == null
                ? null
                : (details) => onSecondaryTap!(details.globalPosition),
            onLongPress: onSecondaryTap == null || !touch
                ? null
                : () {
                    final box = context.findRenderObject()! as RenderBox;
                    onSecondaryTap!(
                        box.localToGlobal(box.size.center(Offset.zero)));
                  },
            borderRadius: Radii.buttonAll,
            hoverColor: selected ? Colors.transparent : colors.surfaceAlt,
            child: Semantics(
              selected: selected,
              button: true,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: touch ? 48 : 36),
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                      start: Space.x3 + indent, end: Space.x3),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 22,
                        child: Center(
                          child: leading ??
                              AppIcon(
                                selected ? (selectedIcon ?? icon!) : icon!,
                                size: 20,
                                color: selected
                                    ? colors.onPrimaryContainer
                                    : colors.inkMuted,
                              ),
                        ),
                      ),
                      const SizedBox(width: Space.x3),
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textDirection: contentDirection(label, direction),
                          textAlign: interfaceStart(context),
                          style: context.type.label.copyWith(color: foreground),
                        ),
                      ),
                      if (trailing != null)
                        Padding(
                          padding:
                              const EdgeInsetsDirectional.only(start: Space.x2),
                          child: trailing,
                        )
                      else if (count != null)
                        Padding(
                          padding:
                              const EdgeInsetsDirectional.only(start: Space.x2),
                          child: Text(
                            count!,
                            style: context.type.caption.tabular.copyWith(
                              color: selected
                                  ? colors.onPrimaryContainer
                                  : colors.inkMuted,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
