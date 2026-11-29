import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/phosphor.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/app_icon.dart';
import '../../../core/design/widgets/app_page.dart';
import '../../../core/design/widgets/dialogs.dart';
import '../../../core/design/widgets/empty_state.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/providers.dart';
import '../../quick_add/application/add_context.dart';
import '../../quick_add/presentation/composer.dart';
import '../../tags/domain/tag.dart';
import '../../tasks/application/task_providers.dart';
import '../../tasks/application/task_ui_state.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/domain/task_repository.dart';
import '../../tasks/domain/task_view.dart';
import '../../tasks/presentation/task_list_view.dart';
import '../../tasks/presentation/task_screen.dart';
import '../../tasks/presentation/task_style.dart';
import '../domain/task_list.dart';
import 'list_badge.dart';
import 'list_dialogs.dart';
import 'lists_nav.dart';

extension SortModeLabel on SortMode {
  String label(AppLocalizations l10n) => switch (this) {
        SortMode.manual => l10n.sortManual,
        SortMode.dueDate => l10n.sortDueDate,
        SortMode.priority => l10n.sortPriority,
        SortMode.title => l10n.sortTitle,
        SortMode.created => l10n.sortCreated,
      };
}

extension GroupModeLabel on GroupMode {
  String label(AppLocalizations l10n) => switch (this) {
        GroupMode.none => l10n.groupNone,
        GroupMode.section => l10n.groupSection,
        GroupMode.dueDate => l10n.sortDueDate,
        GroupMode.priority => l10n.sortPriority,
        GroupMode.tag => l10n.groupTag,
        GroupMode.list => l10n.groupList,
      };
}

/// One list: its sections, tasks, the completed group, and the sort, group
/// and show-completed controls.
class ListScreen extends ConsumerWidget {
  const ListScreen({super.key, required this.listId});

  final String listId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final list = ref.watch(listProvider(listId));
    final listsLoaded = ref.watch(listsProvider).hasValue;

    if (list == null) {
      return AppPage(
        title: '',
        body: listsLoaded
            ? EmptyState(message: l10n.listNotFound)
            : const SizedBox.shrink(),
      );
    }

    final sections =
        ref.watch(sectionsProvider(listId)).value ?? const <Section>[];
    final items = ref.watch(tasksProvider(TaskQuery(listId: listId))).value ??
        const <TaskItem>[];
    final tags = ref.watch(tagsProvider).value ?? const <Tag>[];
    final name = list.isInbox ? l10n.navInbox : list.name;
    final idiom = ref.watch(inputIdiomProvider);

    final groups = TaskViewBuilder(
      items: items,
      today: ref.watch(todayProvider),
      sort: list.sortMode,
      group: list.groupMode,
      sections: sections,
      showCompleted: list.showCompleted,
      lingering: ref.watch(lingeringProvider),
      collapsedTasks: ref.watch(collapsedTasksProvider),
      tagOrder: [for (final tag in tags) tag.id],
    ).build();

    final sectional =
        list.groupMode == GroupMode.section || list.groupMode == GroupMode.none;

    return TaskScreen(
      title: name,
      titleWidget: Row(
        children: [
          if (!list.isInbox) ...[
            ListBadge(list: list, size: 24),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection:
                  contentDirection(name, Directionality.of(context)),
              style: context.type.titleL,
            ),
          ),
        ],
      ),
      viewKey: 'list:$listId',
      groups: groups,
      addContext: AddContext(listId: listId),
      emptyMessage: list.isInbox ? l10n.emptyInbox : l10n.emptyList,
      reorderable: list.sortMode == SortMode.manual && sectional,
      // With no sections, an "add section" prompt would be noise; the menu
      // has it.
      groupOptions: (group) {
        final section = group.section;
        if (section == null) return const GroupOptions();
        return GroupOptions(
          trailing: Builder(
            builder: (context) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (idiom == InputIdiom.touch)
                  IconButton(
                    tooltip: l10n.addTaskHint,
                    onPressed: () => showComposer(context,
                        AddContext(listId: listId, sectionId: section.id)),
                    icon: const AppIcon(Ph.plus, size: 18),
                  ),
                IconButton(
                  tooltip: l10n.actionMore,
                  onPressed: () => _sectionMenu(
                      context, ref, section, menuAnchorOf(context)),
                  icon: const AppIcon(Ph.dotsThree, size: 18),
                ),
              ],
            ),
          ),
        );
      },
      actions: [
        Builder(
          builder: (context) => IconButton(
            tooltip: l10n.viewOptions,
            onPressed: () =>
                _viewMenu(context, ref, list, menuAnchorOf(context)),
            icon: const AppIcon(Ph.slidersHorizontal),
          ),
        ),
        Builder(
          builder: (context) => IconButton(
            tooltip: l10n.actionMore,
            onPressed: () =>
                showListMenu(context, ref, list, menuAnchorOf(context)),
            icon: const AppIcon(Ph.dotsThree),
          ),
        ),
      ],
    );
  }

  Future<void> _sectionMenu(BuildContext context, WidgetRef ref,
      Section section, Offset position) async {
    final l10n = AppLocalizations.of(context);
    final repository = ref.read(listRepositoryProvider);
    final sections = ref.read(sectionsProvider(listId)).value ?? const [];
    final index = sections.indexWhere((s) => s.id == section.id);
    final choice = await showActionMenu<int>(
      context,
      position: position,
      actions: [
        MenuAction(value: 0, label: l10n.actionRename, icon: Ph.pencilSimple),
        if (index > 0)
          MenuAction(value: 2, label: l10n.actionMoveUp, icon: Ph.arrowUp),
        if (index >= 0 && index < sections.length - 1)
          MenuAction(value: 3, label: l10n.actionMoveDown, icon: Ph.arrowDown),
        MenuAction(
            value: 1,
            label: l10n.actionDelete,
            icon: Ph.trash,
            destructive: true,
            dividerBefore: true),
      ],
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case 0:
        await renameSectionDialog(context, ref, section);
      case 1:
        final ok = await confirmDialog(
          context,
          title: l10n.deleteListTitle(section.name),
          body: l10n.deleteSectionBody,
          confirmLabel: l10n.actionDelete,
          destructive: true,
        );
        if (ok) await repository.deleteSection(section.id);
      case 2:
        // Swap places with the section above.
        final other = sections[index - 1];
        await repository.saveSection(section.copyWith(position: other.position));
        await repository.saveSection(other.copyWith(position: section.position));
      case 3:
        final other = sections[index + 1];
        await repository.saveSection(section.copyWith(position: other.position));
        await repository.saveSection(other.copyWith(position: section.position));
    }
  }

  Future<void> _viewMenu(BuildContext context, WidgetRef ref, TaskList list,
      Offset position) async {
    final l10n = AppLocalizations.of(context);
    final repository = ref.read(listRepositoryProvider);
    final choice = await showActionMenu<String>(
      context,
      position: position,
      actions: [
        MenuAction(
          value: 'sort',
          label: l10n.sortBy,
          icon: Ph.sortAscending,
          shortcut: list.sortMode.label(l10n),
        ),
        MenuAction(
          value: 'group',
          label: l10n.groupBy,
          icon: Ph.rows,
          shortcut: list.groupMode.label(l10n),
        ),
        MenuAction(
          value: 'completed',
          label: l10n.showCompleted,
          icon: Ph.checkSquare,
          checked: list.showCompleted,
        ),
      ],
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case 'sort':
        final mode = await showActionMenu<SortMode>(
          context,
          position: position,
          actions: [
            for (final mode in SortMode.values)
              MenuAction(
                value: mode,
                label: mode.label(l10n),
                checked: mode == list.sortMode,
              ),
          ],
        );
        if (mode != null) await repository.saveList(list.copyWith(sortMode: mode));
      case 'group':
        final mode = await showActionMenu<GroupMode>(
          context,
          position: position,
          actions: [
            for (final mode in const [
              GroupMode.none,
              GroupMode.section,
              GroupMode.dueDate,
              GroupMode.priority,
              GroupMode.tag,
            ])
              MenuAction(
                value: mode,
                label: mode.label(l10n),
                checked: mode == list.groupMode,
              ),
          ],
        );
        if (mode != null) {
          await repository.saveList(list.copyWith(groupMode: mode));
        }
      case 'completed':
        await repository
            .saveList(list.copyWith(showCompleted: !list.showCompleted));
    }
  }
}
