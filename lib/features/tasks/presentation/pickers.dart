import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/adaptive_sheet.dart';
import '../../../core/design/widgets/app_icon.dart';
import '../../../core/design/widgets/dialogs.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/text/normalise.dart';
import '../../lists/domain/task_list.dart';
import '../../lists/presentation/list_badge.dart';
import '../application/task_providers.dart';
import '../domain/task.dart';
import 'task_style.dart';

/// Offers the four priority levels in a menu at [position].
Future<Priority?> pickPriority(
  BuildContext context, {
  required Offset position,
  Priority? current,
}) {
  final l10n = AppLocalizations.of(context);
  return showActionMenu<Priority>(
    context,
    position: position,
    actions: [
      for (final priority in Priority.values.reversed)
        MenuAction(
          value: priority,
          label: priority.label(l10n),
          icon: priority.icon,
          checked: priority == current,
        ),
    ],
  );
}

/// Lets the user pick a list. Returns null when dismissed.
Future<TaskList?> pickList(BuildContext context, {String? currentListId}) {
  return showAdaptiveSheet<TaskList>(
    context,
    builder: (context) => _ListPicker(currentListId: currentListId),
  );
}

class _ListPicker extends ConsumerWidget {
  const _ListPicker({this.currentListId});

  final String? currentListId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lists = (ref.watch(listsProvider).value ?? const <TaskList>[])
        .where((list) => !list.archived)
        .toList();
    final folders = ref.watch(foldersProvider).value ?? const <Folder>[];
    final folderNames = {for (final folder in folders) folder.id: folder.name};

    // Inbox first, then loose lists, then lists by folder.
    final ordered = <TaskList>[
      ...lists.where((l) => l.isInbox),
      ...lists.where((l) => !l.isInbox && !folderNames.containsKey(l.folderId)),
      for (final folder in folders)
        ...lists.where((l) => l.folderId == folder.id),
    ];

    return SheetScaffold(
      title: l10n.actionMoveTo,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final list in ordered)
            ListTile(
              leading: ListBadge(list: list),
              title: Text(list.isInbox ? l10n.navInbox : list.name),
              subtitle: folderNames[list.folderId] == null
                  ? null
                  : Text(folderNames[list.folderId]!),
              trailing: list.id == currentListId
                  ? AppIcon(Ph.check, color: context.colors.primary)
                  : null,
              onTap: () => Navigator.of(context).pop(list),
            ),
        ],
      ),
    );
  }
}

/// Lets the user tick tags, and create one by typing a new name. Returns the
/// chosen tag ids, or null when dismissed.
Future<Set<String>?> pickTags(BuildContext context,
    {required Set<String> current}) {
  return showAdaptiveSheet<Set<String>>(
    context,
    builder: (context) => _TagPicker(initial: current),
  );
}

class _TagPicker extends ConsumerStatefulWidget {
  const _TagPicker({required this.initial});

  final Set<String> initial;

  @override
  ConsumerState<_TagPicker> createState() => _TagPickerState();
}

class _TagPickerState extends ConsumerState<_TagPicker> {
  late final Set<String> _selected = {...widget.initial};
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    final tag = await ref.read(tagRepositoryProvider).findOrCreate(name);
    if (!mounted) return;
    setState(() {
      _selected.add(tag.id);
      _controller.clear();
      _query = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final tags = ref.watch(tagsProvider).value ?? const [];
    final wanted = normaliseForSearch(_query);
    final shown = wanted.isEmpty
        ? tags
        : tags
            .where((tag) => normaliseForSearch(tag.name).contains(wanted))
            .toList();
    final exact =
        tags.any((tag) => normaliseForSearch(tag.name) == wanted);

    return SheetScaffold(
      title: l10n.fieldTags,
      scrollable: false,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_selected),
          child: Text(l10n.actionDone),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
                horizontal: Space.x6, vertical: Space.x2),
            child: TextField(
              controller: _controller,
              autofocus: !LayoutSize.of(context).isCompact,
              decoration: InputDecoration(
                hintText: l10n.tagNameHint,
                prefixIcon: const AppIcon(Ph.hash, size: 18),
              ),
              onChanged: (value) => setState(() => _query = value),
              onSubmitted: (_) => _create(),
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                if (wanted.isNotEmpty && !exact)
                  ListTile(
                    leading: const AppIcon(Ph.plus),
                    title: Text(l10n.createTagNamed(_controller.text.trim())),
                    onTap: _create,
                  ),
                for (final tag in shown)
                  CheckboxListTile(
                    value: _selected.contains(tag.id),
                    controlAffinity: ListTileControlAffinity.trailing,
                    secondary: AppIcon(Ph.hash,
                        color: tileColorOf(colors, tag.color)),
                    title: Text(tag.name),
                    onChanged: (checked) => setState(() {
                      if (checked ?? false) {
                        _selected.add(tag.id);
                      } else {
                        _selected.remove(tag.id);
                      }
                    }),
                  ),
                if (tags.isEmpty && wanted.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(Space.x6),
                    child: Text(
                      l10n.emptyNoTags,
                      textAlign: TextAlign.center,
                      style:
                          context.type.body.copyWith(color: colors.inkMuted),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
