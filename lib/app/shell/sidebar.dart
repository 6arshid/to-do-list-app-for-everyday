import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/metrics.dart';
import '../../core/design/typography.dart';
import '../../core/design/widgets/app_icon.dart';
import '../../core/l10n/gen/app_localizations.dart';
import 'destinations.dart';

/// The navigation pane of wide layouts.
class Sidebar extends ConsumerWidget {
  const Sidebar({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;

    Widget item(Destination destination) => SidebarItem(
          icon: destination.icon,
          selectedIcon: destination.selectedIcon,
          label: destination.label(l10n),
          selected: _isSelected(destination),
          onTap: () => context.go(destination.location),
        );

    return ColoredBox(
      color: colors.surface,
      child: FocusTraversalGroup(
        child: ListView(
          padding: const EdgeInsetsDirectional.symmetric(
              horizontal: Space.x3, vertical: Space.x4),
          children: [
            item(Destination.today),
            item(Destination.upcoming),
            item(Destination.inbox),
            item(Destination.calendar),
            item(Destination.matrix),
            const _Rule(),
            item(Destination.lists),
            const _Rule(),
            item(Destination.habits),
            item(Destination.focus),
            item(Destination.countdowns),
            item(Destination.statistics),
            const _Rule(),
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

/// One row of the sidebar: icon, label and an optional count at the end edge.
class SidebarItem extends StatelessWidget {
  const SidebarItem({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.selectedIcon,
    this.leading,
    this.count,
    this.indent = 0,
    this.onSecondaryTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final IconData? selectedIcon;

  /// Replaces the icon, for list emoji and colour tiles.
  final Widget? leading;

  /// Already formatted in the user's digits.
  final String? count;
  final double indent;
  final void Function(Offset globalPosition)? onSecondaryTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = selected ? colors.onPrimaryContainer : colors.ink;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 1),
      child: Material(
        color: selected ? colors.primaryContainer : Colors.transparent,
        borderRadius: Radii.buttonAll,
        child: GestureDetector(
          onSecondaryTapUp: onSecondaryTap == null
              ? null
              : (details) => onSecondaryTap!(details.globalPosition),
          child: InkWell(
            onTap: onTap,
            borderRadius: Radii.buttonAll,
            focusColor: colors.surfaceAlt,
            hoverColor: selected ? Colors.transparent : colors.surfaceAlt,
            child: Semantics(
              selected: selected,
              button: true,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 36),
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
                          style: context.type.label.copyWith(color: foreground),
                        ),
                      ),
                      if (count != null)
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
