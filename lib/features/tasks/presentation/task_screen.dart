import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/widgets/app_page.dart';
import '../../../core/providers.dart';
import '../../quick_add/application/add_context.dart';
import '../../quick_add/presentation/composer.dart';
import '../../quick_add/presentation/inline_add_row.dart';
import '../application/task_ui_state.dart';
import '../domain/task_view.dart';
import 'selection_bar.dart';
import 'task_list_view.dart';

/// The frame every task list shares: title and actions, the list itself,
/// the way to add (a floating button on touch, an inline row with a
/// pointer), and the bulk bar while tasks are selected.
class TaskScreen extends ConsumerWidget {
  const TaskScreen({
    super.key,
    required this.title,
    required this.viewKey,
    required this.groups,
    this.titleWidget,
    this.actions = const [],
    this.addContext,
    this.emptyMessage,
    this.showList = false,
    this.showDate = true,
    this.reorderable = false,
    this.trashed = false,
    this.header = const [],
    this.groupOptions,
    this.showBack,
    this.belowHeader,
    this.addRowFocus,
  });

  final String title;
  final Widget? titleWidget;
  final String viewKey;
  final List<TaskGroupModel> groups;
  final List<Widget> actions;

  /// Null means tasks cannot be added from this view (Trash, Completed).
  final AddContext? addContext;
  final String? emptyMessage;
  final bool showList;
  final bool showDate;
  final bool reorderable;
  final bool trashed;

  /// Slivers above the add row and the tasks.
  final List<Widget> header;
  final GroupOptions Function(TaskGroupModel group)? groupOptions;
  final bool? showBack;
  final Widget? belowHeader;
  final FocusNode? addRowFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final idiom = ref.watch(inputIdiomProvider);
    final selecting = ref.watch(selectionProvider).isNotEmpty;
    final context_ = addContext;
    final allIds = [
      for (final group in groups)
        for (final row in group.rows) row.id
    ];

    return PopScope(
      canPop: !selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) ref.read(selectionProvider.notifier).clear();
      },
      child: CallbackShortcuts(
        bindings: {
          if (selecting)
            const SingleActivator(LogicalKeyboardKey.escape): () =>
                ref.read(selectionProvider.notifier).clear(),
        },
        child: AppPage(
          title: title,
          titleWidget: titleWidget,
          actions: actions,
          showBack: showBack,
          belowHeader: belowHeader,
          floatingActionButton:
              idiom == InputIdiom.touch && context_ != null && !selecting
                  ? AddTaskButton(addContext: context_)
                  : null,
          body: Stack(
            children: [
              TaskListView(
                viewKey: viewKey,
                groups: groups,
                showList: showList,
                showDate: showDate,
                reorderable: reorderable && !selecting,
                trashed: trashed,
                emptyMessage: emptyMessage,
                groupOptions: groupOptions,
                leading: [
                  ...header,
                  if (idiom == InputIdiom.pointer && context_ != null)
                    SliverToBoxAdapter(
                      child: InlineAddRow(
                        addContext: context_,
                        focusNode: addRowFocus,
                      ),
                    ),
                ],
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: SelectionBar(trashed: trashed, allIds: allIds),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
