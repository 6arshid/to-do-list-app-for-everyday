import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/shell/destinations.dart';
import '../../../app/shell/sidebar.dart';
import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/widgets/app_icon.dart';
import '../../../core/design/widgets/app_page.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/providers.dart';
import '../../tasks/application/task_providers.dart';
import '../../tasks/domain/task_repository.dart';
import '../domain/task_list.dart';
import 'lists_nav.dart';

/// The Lists tab on phones: the Inbox, smart lists, the user's lists and
/// tags, and the way to Calendar, Matrix, Countdowns, Statistics and
/// Settings, which have no room in the bottom bar.
class ListsHubScreen extends ConsumerWidget {
  const ListsHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(fmtProvider);
    final counts = ref.watch(taskCountsProvider).value ?? const TaskCounts();
    final size = LayoutSize.of(context);
    const location = Routes.lists;

    void open(String target) => context.go(target);

    Widget item(Destination destination, {int count = 0, String? to}) =>
        SidebarItem(
          icon: destination.icon,
          selectedIcon: destination.selectedIcon,
          label: destination.label(l10n),
          selected: false,
          count: count == 0 ? null : fmt.number(count),
          onTap: () => to == null ? open(destination.location) : context.push(to),
        );

    Widget rule() => Padding(
          padding: const EdgeInsetsDirectional.symmetric(
              vertical: Space.x2, horizontal: Space.x2),
          child: Divider(color: context.colors.outline),
        );

    return AppPage(
      title: l10n.navLists,
      actions: [
        if (!size.isWide)
          IconButton(
            tooltip: l10n.settings,
            onPressed: () => context.push(Routes.settings),
            icon: AppIcon(Destination.settings.icon),
          ),
      ],
      body: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(size.gutter - Space.x3,
            Space.x1, size.gutter - Space.x3, Space.x12),
        children: [
          item(Destination.inbox, count: counts.byList[inboxListId] ?? 0),
          SmartNavRows(
            kinds: const [
              SmartList.tomorrow,
              SmartList.next7Days,
              SmartList.all,
            ],
            location: location,
            onOpen: open,
          ),
          rule(),
          ListsNavSection(location: location, onOpen: open, showEmptyHint: true),
          TagsNavSection(location: location, onOpen: open, showEmptyHint: true),
          rule(),
          item(Destination.calendar),
          item(Destination.matrix),
          item(Destination.countdowns),
          item(Destination.statistics),
          rule(),
          SmartNavRows(
            kinds: const [
              SmartList.completed,
              SmartList.wontDo,
              SmartList.trash,
            ],
            location: location,
            onOpen: open,
          ),
        ],
      ),
    );
  }
}
