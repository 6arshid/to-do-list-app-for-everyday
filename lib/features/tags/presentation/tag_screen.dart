import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/app_icon.dart';
import '../../../core/design/widgets/app_page.dart';
import '../../../core/design/widgets/dialogs.dart';
import '../../../core/design/widgets/empty_state.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/providers.dart';
import '../../lists/domain/task_list.dart';
import '../../lists/presentation/lists_nav.dart';
import '../../quick_add/application/add_context.dart';
import '../../tasks/application/task_providers.dart';
import '../../tasks/application/task_ui_state.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/domain/task_repository.dart';
import '../../tasks/domain/task_view.dart';
import '../../tasks/presentation/task_screen.dart';
import '../../tasks/presentation/task_style.dart';

/// Every task carrying one tag, across all lists.
class TagScreen extends ConsumerWidget {
  const TagScreen({super.key, required this.tagId});

  final String tagId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final tag = ref.watch(tagsByIdProvider)[tagId];
    if (tag == null) {
      return AppPage(
        title: '',
        body: ref.watch(tagsProvider).hasValue
            ? EmptyState(message: l10n.emptyTag)
            : const SizedBox.shrink(),
      );
    }

    final items = ref.watch(tasksProvider(TaskQuery(tagId: tagId))).value ??
        const <TaskItem>[];
    final groups = TaskViewBuilder(
      items: items,
      today: ref.watch(todayProvider),
      sort: SortMode.dueDate,
      group: GroupMode.none,
      lingering: ref.watch(lingeringProvider),
      nest: false,
    ).build();

    return TaskScreen(
      title: tag.name,
      titleWidget: Row(
        children: [
          AppIcon(Ph.hash, size: 24, color: tileColorOf(colors, tag.color)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              tag.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection:
                  contentDirection(tag.name, Directionality.of(context)),
              style: context.type.titleL,
            ),
          ),
        ],
      ),
      viewKey: 'tag:$tagId',
      groups: groups,
      showList: true,
      addContext: AddContext(tagIds: [tagId]),
      emptyMessage: l10n.emptyTag,
      actions: [
        Builder(
          builder: (context) => IconButton(
            tooltip: l10n.actionMore,
            onPressed: () =>
                showTagMenu(context, ref, tag, menuAnchorOf(context)),
            icon: const AppIcon(Ph.dotsThree),
          ),
        ),
      ],
    );
  }
}
