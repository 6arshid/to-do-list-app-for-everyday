import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/app_icon.dart';
import '../../../core/design/widgets/dialogs.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/providers.dart';
import '../../quick_add/application/add_context.dart';
import '../../tasks/application/task_actions.dart';
import '../../tasks/application/task_providers.dart';
import '../../tasks/application/task_ui_state.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/domain/task_repository.dart';
import '../../tasks/domain/task_view.dart';
import '../../tasks/presentation/task_list_view.dart';
import '../../tasks/presentation/task_screen.dart';
import '../domain/task_list.dart';
import 'lists_nav.dart';

/// The built-in views that gather tasks across lists: Tomorrow, Next 7 days,
/// All, Completed, Won't do and Trash. (Today has its own screen.)
class SmartListScreen extends ConsumerWidget {
  const SmartListScreen({super.key, required this.kind});

  final SmartList kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);
    final lingering = ref.watch(lingeringProvider);
    final collapsed = ref.watch(collapsedTasksProvider);
    final lists = ref.watch(listsProvider).value ?? const <TaskList>[];

    final query = switch (kind) {
      SmartList.today =>
        TaskQuery(dueTo: today, statuses: const {TaskStatus.open}),
      SmartList.tomorrow => TaskQuery(
          dueFrom: today.addDays(1), dueTo: today.addDays(1)),
      SmartList.next7Days =>
        TaskQuery(dueFrom: today, dueTo: today.addDays(7)),
      SmartList.all => const TaskQuery(),
      SmartList.completed =>
        const TaskQuery(statuses: {TaskStatus.done}, limit: 500),
      SmartList.wontDo =>
        const TaskQuery(statuses: {TaskStatus.wontDo}, limit: 500),
      SmartList.trash => const TaskQuery(trashed: true),
    };
    final items = ref.watch(tasksProvider(query)).value ?? const <TaskItem>[];

    final List<TaskGroupModel> groups;
    switch (kind) {
      case SmartList.next7Days:
        groups = groupByDay(items,
            from: today, to: today.addDays(7), lingering: lingering);
      case SmartList.all:
        groups = TaskViewBuilder(
          items: items,
          today: today,
          sort: SortMode.manual,
          group: GroupMode.list,
          showCompleted: false,
          lingering: lingering,
          collapsedTasks: collapsed,
          listOrder: [for (final list in lists) list.id],
        ).build();
      case SmartList.completed || SmartList.wontDo:
        final sorted = [...items]..sort((a, b) =>
            (b.task.completedAt ?? b.task.updatedAt)
                .compareTo(a.task.completedAt ?? a.task.updatedAt));
        groups = [
          TaskGroupModel(
            key: 'all',
            kind: GroupKind.plain,
            rows: [for (final item in sorted) TaskRowModel(item: item)],
          ),
        ];
      case SmartList.trash:
        final sorted = [...items]..sort((a, b) =>
            (b.task.deletedAt ?? b.task.updatedAt)
                .compareTo(a.task.deletedAt ?? a.task.updatedAt));
        groups = [
          TaskGroupModel(
            key: 'all',
            kind: GroupKind.plain,
            rows: [for (final item in sorted) TaskRowModel(item: item)],
          ),
        ];
      case SmartList.today || SmartList.tomorrow:
        groups = TaskViewBuilder(
          items: items,
          today: today,
          sort: SortMode.dueDate,
          group: GroupMode.none,
          lingering: lingering,
          nest: false,
        ).build();
    }

    final trash = kind == SmartList.trash;
    final count = items.length;

    return TaskScreen(
      title: kind.label(l10n),
      viewKey: 'smart:${kind.name}',
      groups: groups,
      showList: kind != SmartList.all,
      showDate: kind != SmartList.tomorrow && kind != SmartList.next7Days,
      trashed: trash,
      addContext: switch (kind) {
        SmartList.tomorrow => AddContext(dueDate: today.addDays(1)),
        SmartList.next7Days => AddContext(dueDate: today),
        SmartList.all => const AddContext(),
        _ => null,
      },
      emptyMessage: switch (kind) {
        SmartList.trash => l10n.emptyTrash,
        SmartList.completed => l10n.emptyCompleted,
        SmartList.wontDo => l10n.emptyWontDo,
        SmartList.all => l10n.emptyAll,
        _ => l10n.emptyList,
      },
      groupOptions: kind == SmartList.next7Days
          ? (group) => const GroupOptions(showDate: false)
          : null,
      header: [
        if (trash && count > 0)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                  LayoutSize.of(context).gutter,
                  0,
                  LayoutSize.of(context).gutter,
                  Space.x2),
              child: Text(
                l10n.trashInfo,
                style: context.type.bodyS
                    .copyWith(color: context.colors.inkMuted),
              ),
            ),
          ),
      ],
      actions: [
        if (trash && count > 0)
          TextButton.icon(
            onPressed: () async {
              final ok = await confirmDialog(
                context,
                title: l10n.emptyTrashTitle,
                body: ref.read(fmtProvider).digits(l10n.emptyTrashBody(count)),
                confirmLabel: l10n.actionEmptyTrash,
                destructive: true,
              );
              if (ok) await ref.read(taskActionsProvider).emptyTrash();
            },
            icon: const AppIcon(Ph.trash, size: 18),
            label: Text(l10n.actionEmptyTrash),
          ),
      ],
    );
  }
}
