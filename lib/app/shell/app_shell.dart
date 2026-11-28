import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/metrics.dart';
import '../../core/design/widgets/app_icon.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../features/settings/application/settings_controller.dart';
import '../../features/settings/domain/app_settings.dart';
import 'destinations.dart';
import 'sidebar.dart';

/// The frame around every main screen. Width picks the navigation: a bottom
/// bar under 600, a rail up to 1023, and a resizable sidebar from 1024.
class AppShell extends ConsumerWidget {
  const AppShell({
    super.key,
    required this.navigationShell,
    required this.location,
    this.detailPane,
  });

  final StatefulNavigationShell navigationShell;
  final String location;

  /// Builds the trailing detail pane for wide layouts, when there is one.
  final Widget? detailPane;

  void _goBranch(int index) {
    navigationShell.goBranch(
      index,
      // Tapping the current destination returns to its first screen.
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = LayoutSize.of(context);
    final l10n = AppLocalizations.of(context);

    switch (size) {
      case LayoutSize.compact:
        return Scaffold(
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
        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                _Rail(
                  currentIndex: navigationShell.currentIndex,
                  onSelected: _goBranch,
                ),
                VerticalDivider(color: context.colors.outline),
                Expanded(child: navigationShell),
              ],
            ),
          ),
        );

      case LayoutSize.wide:
        final settings = ref.watch(settingsProvider);
        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                SizedBox(
                  width: settings.sidebarWidth,
                  child: Sidebar(location: location),
                ),
                _PaneDivider(
                  startColor: context.colors.surface,
                  endColor: context.colors.bg,
                  onDrag: (delta) => ref.read(settingsProvider.notifier).setDouble(
                      SettingKeys.sidebarWidth,
                      (settings.sidebarWidth + delta).clamp(200, 420)),
                ),
                Expanded(child: navigationShell),
                if (detailPane != null) ...[
                  _PaneDivider(
                    startColor: context.colors.bg,
                    endColor: context.colors.surface,
                    onDrag: (delta) => ref
                        .read(settingsProvider.notifier)
                        .setDouble(SettingKeys.detailWidth,
                            (settings.detailWidth - delta).clamp(320, 640)),
                  ),
                  SizedBox(width: settings.detailWidth, child: detailPane),
                ],
              ],
            ),
          ),
        );
    }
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
