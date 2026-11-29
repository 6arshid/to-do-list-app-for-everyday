import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/adaptive_sheet.dart';
import '../../../core/design/widgets/dialogs.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../settings/presentation/settings_widgets.dart';
import '../../tags/domain/tag.dart';
import '../../tasks/application/task_providers.dart';
import '../../tasks/domain/task.dart' show Opt;
import '../domain/task_list.dart';

/// The localised name of a palette colour.
String tileColorName(AppLocalizations l10n, TileColor color) => switch (color) {
      TileColor.firoozeh => l10n.colorFiroozeh,
      TileColor.lapis => l10n.colorLapis,
      TileColor.pomegranate => l10n.colorPomegranate,
      TileColor.saffron => l10n.colorSaffron,
      TileColor.pistachio => l10n.colorPistachio,
      TileColor.plum => l10n.colorPlum,
      TileColor.rose => l10n.colorRose,
      TileColor.sumac => l10n.colorSumac,
      TileColor.sky => l10n.colorSky,
      TileColor.olive => l10n.colorOlive,
      TileColor.slate => l10n.colorSlate,
      TileColor.ink => l10n.colorInk,
    };

/// The twelve palette colours as tappable tiles.
class TileColorPicker extends StatelessWidget {
  const TileColorPicker({super.key, required this.value, required this.onChanged});

  final TileColor value;
  final ValueChanged<TileColor> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Wrap(
      children: [
        for (final color in TileColor.values)
          ColorSwatchTile(
            color: colors.tile(color),
            checkColor: colors.surface,
            label: tileColorName(l10n, color),
            selected: color == value,
            onTap: () => onChanged(color),
          ),
      ],
    );
  }
}

/// A short, fixed set of emoji for list icons. Picking from a grid keeps the
/// dialog fast on both platforms; anything else can be typed in the name.
const listEmoji = [
  '🏠', '💼', '🛒', '📚', '🎯', '💡', '🧹', '🍽️', '✈️', '🎁',
  '💪', '🧘', '🎵', '🎬', '🌱', '🐾', '💰', '🧾', '🔧', '🚗',
  '👶', '❤️', '⭐', '☕', '🎓', '🏥', '📞', '🗓️', '🎨', '🧳',
];

class _EmojiPicker extends StatelessWidget {
  const _EmojiPicker({required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);

    Widget cell({required String? emoji}) {
      final selected = emoji == value;
      return Semantics(
        button: true,
        selected: selected,
        label: emoji ?? l10n.noIcon,
        excludeSemantics: true,
        child: InkWell(
          onTap: () => onChanged(emoji),
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? colors.primaryContainer : null,
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            ),
            child: emoji == null
                ? Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      border: Border.all(color: colors.inkFaint, width: 2),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  )
                : Text(emoji,
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(fontSize: 20, height: 1)),
          ),
        ),
      );
    }

    return Wrap(
      children: [
        cell(emoji: null),
        for (final emoji in listEmoji) cell(emoji: emoji),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(top: Space.x4, bottom: Space.x1),
        child: Text(text,
            style: context.type.label
                .copyWith(color: context.colors.inkMuted)),
      );
}

/// Creates a list, or edits [existing]. Returns the saved list.
Future<TaskList?> showListEditor(BuildContext context,
    {TaskList? existing, String? folderId}) {
  return showAdaptiveSheet<TaskList>(
    context,
    builder: (context) =>
        _ListEditor(existing: existing, initialFolderId: folderId),
  );
}

class _ListEditor extends ConsumerStatefulWidget {
  const _ListEditor({this.existing, this.initialFolderId});

  final TaskList? existing;
  final String? initialFolderId;

  @override
  ConsumerState<_ListEditor> createState() => _ListEditorState();
}

class _ListEditorState extends ConsumerState<_ListEditor> {
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late TileColor _color = TileColor.parse(widget.existing?.color);
  late String? _emoji = widget.existing?.emoji;
  late String? _folderId = widget.existing?.folderId ?? widget.initialFolderId;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final repository = ref.read(listRepositoryProvider);
    final navigator = Navigator.of(context);
    final existing = widget.existing;
    if (existing == null) {
      final created = await repository.createList(
        name: name,
        color: _color.name,
        emoji: _emoji,
        folderId: _folderId,
      );
      navigator.pop(created);
    } else {
      final updated = existing.copyWith(
        name: name,
        color: _color.name,
        emoji: Opt(_emoji),
        folderId: Opt(_folderId),
      );
      await repository.saveList(updated);
      navigator.pop(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final folders = ref.watch(foldersProvider).value ?? const <Folder>[];
    final editing = widget.existing != null;

    return SheetScaffold(
      title: editing ? l10n.editList : l10n.newList,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        ListenableBuilder(
          listenable: _name,
          builder: (context, _) => FilledButton(
            onPressed: _name.text.trim().isEmpty ? null : _save,
            child: Text(editing ? l10n.actionSave : l10n.actionAdd),
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: Space.x6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: l10n.listNameHint),
              onSubmitted: (_) => _save(),
            ),
            _FieldLabel(l10n.fieldColor),
            TileColorPicker(
              value: _color,
              onChanged: (color) => setState(() => _color = color),
            ),
            _FieldLabel(l10n.fieldIcon),
            _EmojiPicker(
              value: _emoji,
              onChanged: (emoji) => setState(() => _emoji = emoji),
            ),
            if (folders.isNotEmpty) ...[
              _FieldLabel(l10n.fieldFolder),
              Wrap(
                spacing: Space.x2,
                runSpacing: Space.x2,
                children: [
                  ChoiceChip(
                    label: Text(l10n.noFolder),
                    selected: _folderId == null,
                    onSelected: (_) => setState(() => _folderId = null),
                  ),
                  for (final folder in folders)
                    ChoiceChip(
                      label: Text(folder.name),
                      selected: _folderId == folder.id,
                      onSelected: (_) => setState(() => _folderId = folder.id),
                    ),
                ],
              ),
            ],
            const SizedBox(height: Space.x2),
          ],
        ),
      ),
    );
  }
}

/// Creates a tag, or edits [existing].
Future<Tag?> showTagEditor(BuildContext context, {Tag? existing}) {
  return showAdaptiveSheet<Tag>(
    context,
    builder: (context) => _TagEditor(existing: existing),
  );
}

class _TagEditor extends ConsumerStatefulWidget {
  const _TagEditor({this.existing});

  final Tag? existing;

  @override
  ConsumerState<_TagEditor> createState() => _TagEditorState();
}

class _TagEditorState extends ConsumerState<_TagEditor> {
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late TileColor _color =
      TileColor.parse(widget.existing?.color ?? TileColor.lapis.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim().replaceFirst(RegExp(r'^#+'), '');
    if (name.isEmpty) return;
    final repository = ref.read(tagRepositoryProvider);
    final navigator = Navigator.of(context);
    final existing = widget.existing;
    if (existing == null) {
      final tag = await repository.findOrCreate(name, color: _color.name);
      navigator.pop(tag);
    } else {
      final updated = existing.copyWith(name: name, color: _color.name);
      await repository.saveTag(updated);
      navigator.pop(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final editing = widget.existing != null;
    return SheetScaffold(
      title: editing ? l10n.editTag : l10n.newTag,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        ListenableBuilder(
          listenable: _name,
          builder: (context, _) => FilledButton(
            onPressed: _name.text.trim().isEmpty ? null : _save,
            child: Text(editing ? l10n.actionSave : l10n.actionAdd),
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: Space.x6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              autofocus: true,
              decoration: InputDecoration(hintText: l10n.tagNameHint),
              onSubmitted: (_) => _save(),
            ),
            _FieldLabel(l10n.fieldColor),
            TileColorPicker(
              value: _color,
              onChanged: (color) => setState(() => _color = color),
            ),
            const SizedBox(height: Space.x2),
          ],
        ),
      ),
    );
  }
}

Future<void> createFolderDialog(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final name = await textDialog(
    context,
    title: l10n.newFolder,
    hint: l10n.folderNameHint,
    confirmLabel: l10n.actionAdd,
  );
  if (name != null) await ref.read(listRepositoryProvider).createFolder(name);
}

Future<void> renameFolderDialog(
    BuildContext context, WidgetRef ref, Folder folder) async {
  final l10n = AppLocalizations.of(context);
  final name = await textDialog(
    context,
    title: l10n.actionRename,
    hint: l10n.folderNameHint,
    confirmLabel: l10n.actionSave,
    initial: folder.name,
  );
  if (name != null) {
    await ref.read(listRepositoryProvider).saveFolder(folder.copyWith(name: name));
  }
}

Future<void> createSectionDialog(
    BuildContext context, WidgetRef ref, String listId) async {
  final l10n = AppLocalizations.of(context);
  final name = await textDialog(
    context,
    title: l10n.newSection,
    hint: l10n.sectionNameHint,
    confirmLabel: l10n.actionAdd,
  );
  if (name != null) {
    await ref.read(listRepositoryProvider).createSection(listId, name);
  }
}

Future<void> renameSectionDialog(
    BuildContext context, WidgetRef ref, Section section) async {
  final l10n = AppLocalizations.of(context);
  final name = await textDialog(
    context,
    title: l10n.actionRename,
    hint: l10n.sectionNameHint,
    confirmLabel: l10n.actionSave,
    initial: section.name,
  );
  if (name != null) {
    await ref
        .read(listRepositoryProvider)
        .saveSection(section.copyWith(name: name));
  }
}
