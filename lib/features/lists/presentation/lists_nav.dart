import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/shell/destinations.dart';
import '../../../app/shell/sidebar.dart';
import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/app_icon.dart';
import '../../../core/design/widgets/dialogs.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/providers.dart';
import '../../settings/application/settings_controller.dart';
import '../../tags/domain/tag.dart';
import '../../tasks/application/task_providers.dart';
import '../../tasks/domain/task_repository.dart';
import '../../tasks/presentation/task_style.dart';
import '../domain/task_list.dart';
import 'list_badge.dart';
import 'list_dialogs.dart';

extension SmartListLook on SmartList {
  String label(AppLocalizations l10n) => switch (this) {
        SmartList.today => l10n.navToday,
        SmartList.tomorrow => l10n.dayTomorrow,
        SmartList.next7Days => l10n.groupNextDays,
        SmartList.all => l10n.smartAll,
        SmartList.completed => l10n.groupCompleted,
        SmartList.wontDo => l10n.smartWontDo,
        SmartList.trash => l10n.smartTrash,
      };

  IconData get icon => switch (this) {
        SmartList.today => Ph.sunHorizon,
        SmartList.tomorrow => Ph.sun,
        SmartList.next7Days => Ph.calendarDots,
        SmartList.all => Ph.stack,
        SmartList.completed => Ph.checkSquare,
        SmartList.wontDo => Ph.prohibit,
        SmartList.trash => Ph.trash,
      };

  IconData get selectedIcon => switch (this) {
        SmartList.today => PhFill.sunHorizon,
        SmartList.tomorrow => PhFill.sun,
        SmartList.next7Days => PhFill.calendarDots,
        SmartList.all => PhFill.stack,
        SmartList.completed => PhFill.checkSquare,
        SmartList.wontDo => PhFill.prohibit,
        SmartList.trash => PhFill.trash,
      };
}

/// How a navigation row is followed: `go` in the sidebar (it replaces what
/// the pane shows), `push` from the phone's Lists screen (so back returns).
typedef NavOpen = void Function(String location);

/// The smart lists a person has not hidden, as navigation rows.
class SmartNavRows extends ConsumerWidget {
  const SmartNavRows({
    super.key,
    required this.kinds,
    required this.location,
    required this.onOpen,
  });

  final List<SmartList> kinds;
  final String location;
  final NavOpen onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final hidden =
        ref.watch(settingsProvider.select((s) => s.hiddenSmartLists));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final kind in kinds)
          if (!hidden.contains(kind.name))
            SidebarItem(
              icon: kind.icon,
              selectedIcon: kind.selectedIcon,
              label: kind.label(l10n),
              selected: location == Routes.smart(kind.name),
              onTap: () => onOpen(Routes.smart(kind.name)),
            ),
      ],
    );
  }
}

/// A small header inside navigation with an optional add button.
class NavHeader extends StatelessWidget {
  const NavHeader({super.key, required this.title, this.onAdd, this.addTooltip});

  final String title;
  final void Function(Offset position)? onAdd;
  final String? addTooltip;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
          start: Space.x3, top: Space.x2, bottom: 2),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: context.type.caption.copyWith(color: colors.inkMuted),
              ),
            ),
          ),
          if (onAdd != null)
            Builder(
              builder: (context) => IconButton(
                tooltip: addTooltip,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
                onPressed: () => onAdd!(menuAnchorOf(context)),
                icon: const AppIcon(Ph.plus, size: 16),
              ),
            ),
        ],
      ),
    );
  }
}

enum _ListMenu { edit, duplicate, pin, archive, addSection, delete }

/// The context menu of a list: right-click or the overflow button.
Future<void> showListMenu(BuildContext context, WidgetRef ref, TaskList list,
    Offset position) async {
  final l10n = AppLocalizations.of(context);
  final repository = ref.read(listRepositoryProvider);
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);
  final choice = await showActionMenu<_ListMenu>(
    context,
    position: position,
    actions: [
      if (!list.isInbox)
        MenuAction(
            value: _ListMenu.edit, label: l10n.actionEdit, icon: Ph.pencilSimple),
      MenuAction(
          value: _ListMenu.addSection, label: l10n.newSection, icon: Ph.rows),
      MenuAction(
          value: _ListMenu.duplicate,
          label: l10n.actionDuplicate,
          icon: Ph.copySimple),
      if (!list.isInbox) ...[
        MenuAction(
            value: _ListMenu.pin,
            label: list.pinned ? l10n.actionUnpin : l10n.actionPin,
            icon: Ph.pushPin),
        MenuAction(
            value: _ListMenu.archive,
            label: list.archived ? l10n.actionUnarchive : l10n.actionArchive,
            icon: Ph.archive),
        MenuAction(
            value: _ListMenu.delete,
            label: l10n.actionDelete,
            icon: Ph.trash,
            destructive: true,
            dividerBefore: true),
      ],
    ],
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case _ListMenu.edit:
      await showListEditor(context, existing: list);
    case _ListMenu.addSection:
      await createSectionDialog(context, ref, list.id);
    case _ListMenu.duplicate:
      final name = list.isInbox ? l10n.navInbox : list.name;
      final copy = await repository.duplicateList(list.id, l10n.copyOfName(name));
      router.go(Routes.list(copy.id));
    case _ListMenu.pin:
      await repository.saveList(list.copyWith(pinned: !list.pinned));
    case _ListMenu.archive:
      await repository.saveList(list.copyWith(archived: !list.archived));
    case _ListMenu.delete:
      final ok = await confirmDialog(
        context,
        title: l10n.deleteListTitle(list.name),
        body: l10n.deleteListBody,
        confirmLabel: l10n.actionDelete,
        destructive: true,
      );
      if (!ok) return;
      await repository.deleteList(list.id);
      final location =
          router.routerDelegate.currentConfiguration.uri.path;
      if (location == Routes.list(list.id)) router.go(Routes.inbox);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(l10n.listDeleted),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => repository.restoreList(list.id),
          ),
        ));
  }
}

enum _FolderMenu { newList, rename, delete }

Future<void> showFolderMenu(BuildContext context, WidgetRef ref, Folder folder,
    Offset position) async {
  final l10n = AppLocalizations.of(context);
  final choice = await showActionMenu<_FolderMenu>(
    context,
    position: position,
    actions: [
      MenuAction(value: _FolderMenu.newList, label: l10n.newList, icon: Ph.plus),
      MenuAction(
          value: _FolderMenu.rename,
          label: l10n.actionRename,
          icon: Ph.pencilSimple),
      MenuAction(
          value: _FolderMenu.delete,
          label: l10n.actionDelete,
          icon: Ph.trash,
          destructive: true,
          dividerBefore: true),
    ],
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case _FolderMenu.newList:
      await showListEditor(context, folderId: folder.id);
    case _FolderMenu.rename:
      await renameFolderDialog(context, ref, folder);
    case _FolderMenu.delete:
      final ok = await confirmDialog(
        context,
        title: l10n.deleteListTitle(folder.name),
        body: l10n.deleteFolderBody,
        confirmLabel: l10n.actionDelete,
        destructive: true,
      );
      if (ok) await ref.read(listRepositoryProvider).deleteFolder(folder.id);
  }
}

enum _TagMenu { edit, delete }

Future<void> showTagMenu(
    BuildContext context, WidgetRef ref, Tag tag, Offset position) async {
  final l10n = AppLocalizations.of(context);
  final router = GoRouter.of(context);
  final choice = await showActionMenu<_TagMenu>(
    context,
    position: position,
    actions: [
      MenuAction(
          value: _TagMenu.edit, label: l10n.actionEdit, icon: Ph.pencilSimple),
      MenuAction(
          value: _TagMenu.delete,
          label: l10n.actionDelete,
          icon: Ph.trash,
          destructive: true,
          dividerBefore: true),
    ],
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case _TagMenu.edit:
      await showTagEditor(context, existing: tag);
    case _TagMenu.delete:
      final ok = await confirmDialog(
        context,
        title: l10n.deleteListTitle('#${tag.name}'),
        body: l10n.deleteTagBody,
        confirmLabel: l10n.actionDelete,
        destructive: true,
      );
      if (!ok) return;
      await ref.read(tagRepositoryProvider).deleteTag(tag.id);
      final location = router.routerDelegate.currentConfiguration.uri.path;
      if (location == Routes.tag(tag.id)) router.go(Routes.lists);
  }
}

/// Inbox excluded: the user's lists, pinned first, then loose lists, then
/// folders with their lists. Archived lists gather at the end, collapsed.
class ListsNavSection extends ConsumerWidget {
  const ListsNavSection({
    super.key,
    required this.location,
    required this.onOpen,
    this.showEmptyHint = false,
  });

  final String location;
  final NavOpen onOpen;
  final bool showEmptyHint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final fmt = ref.watch(fmtProvider);
    final lists = (ref.watch(listsProvider).value ?? const <TaskList>[])
        .where((list) => !list.isInbox)
        .toList();
    final folders = ref.watch(foldersProvider).value ?? const <Folder>[];
    final counts =
        ref.watch(taskCountsProvider).value ?? const TaskCounts();
    final folderIds = {for (final folder in folders) folder.id};
    final repository = ref.read(listRepositoryProvider);

    final active = lists.where((l) => !l.archived).toList();
    final archived = lists.where((l) => l.archived).toList();
    final pinned = active.where((l) => l.pinned).toList();
    final loose = active
        .where((l) => !l.pinned && !folderIds.contains(l.folderId))
        .toList();

    Widget row(TaskList list, {double indent = 0}) {
      final count = counts.byList[list.id] ?? 0;
      return SidebarItem(
        key: ValueKey('list-${list.id}'),
        leading: ListBadge(list: list, size: 18),
        label: list.name,
        selected: location == Routes.list(list.id),
        count: count == 0 ? null : fmt.number(count),
        indent: indent,
        dimmed: list.archived,
        onTap: () => onOpen(Routes.list(list.id)),
        onSecondaryTap: (position) =>
            showListMenu(context, ref, list, position),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NavHeader(
          title: l10n.navLists,
          addTooltip: l10n.newList,
          onAdd: (position) async {
            final choice = await showActionMenu<int>(
              context,
              position: position,
              actions: [
                MenuAction(value: 0, label: l10n.newList, icon: Ph.listChecks),
                MenuAction(
                    value: 1, label: l10n.newFolder, icon: Ph.folderSimple),
              ],
            );
            if (!context.mounted) return;
            if (choice == 0) {
              final created = await showListEditor(context);
              if (created != null) onOpen(Routes.list(created.id));
            } else if (choice == 1) {
              await createFolderDialog(context, ref);
            }
          },
        ),
        if (lists.isEmpty && folders.isEmpty && showEmptyHint)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
                Space.x3, Space.x1, Space.x3, Space.x2),
            child: Text(
              l10n.emptyNoLists,
              style: context.type.bodyS.copyWith(color: colors.inkMuted),
            ),
          ),
        for (final list in pinned) row(list),
        for (final list in loose) row(list),
        for (final folder in folders) ...[
          SidebarItem(
            key: ValueKey('folder-${folder.id}'),
            icon: folder.collapsed ? Ph.folderSimple : Ph.folderOpen,
            label: folder.name,
            selected: false,
            trailing: AppIcon(
              folder.collapsed ? Ph.caretRight : Ph.caretDown,
              size: 12,
              color: colors.inkFaint,
            ),
            onTap: () => repository
                .saveFolder(folder.copyWith(collapsed: !folder.collapsed)),
            onSecondaryTap: (position) =>
                showFolderMenu(context, ref, folder, position),
          ),
          if (!folder.collapsed)
            for (final list in active.where(
                (l) => !l.pinned && l.folderId == folder.id))
              row(list, indent: Space.x4),
        ],
        if (archived.isNotEmpty) ...[
          NavHeader(title: l10n.archivedLists),
          for (final list in archived) row(list),
        ],
      ],
    );
  }
}

class TagsNavSection extends ConsumerWidget {
  const TagsNavSection({
    super.key,
    required this.location,
    required this.onOpen,
    this.showEmptyHint = false,
  });

  final String location;
  final NavOpen onOpen;
  final bool showEmptyHint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final fmt = ref.watch(fmtProvider);
    final tags = ref.watch(tagsProvider).value ?? const <Tag>[];
    final counts =
        ref.watch(taskCountsProvider).value ?? const TaskCounts();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NavHeader(
          title: l10n.navTags,
          addTooltip: l10n.newTag,
          onAdd: (_) => showTagEditor(context),
        ),
        if (tags.isEmpty && showEmptyHint)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
                Space.x3, Space.x1, Space.x3, Space.x2),
            child: Text(
              l10n.emptyNoTags,
              style: context.type.bodyS.copyWith(color: colors.inkMuted),
            ),
          ),
        for (final tag in tags)
          SidebarItem(
            key: ValueKey('tag-${tag.id}'),
            leading: AppIcon(Ph.hash,
                size: 18, color: tileColorOf(colors, tag.color)),
            label: tag.name,
            selected: location == Routes.tag(tag.id),
            count: (counts.byTag[tag.id] ?? 0) == 0
                ? null
                : fmt.number(counts.byTag[tag.id]!),
            onTap: () => onOpen(Routes.tag(tag.id)),
            onSecondaryTap: (position) =>
                showTagMenu(context, ref, tag, position),
          ),
      ],
    );
  }
}
