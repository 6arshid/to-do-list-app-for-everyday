import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../app_colors.dart';
import '../metrics.dart';
import '../phosphor.dart';
import '../typography.dart';

/// Asks a yes/no question. The confirm button repeats the verb of the
/// action ("Delete"), never a bare "OK".
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  String? body,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      final colors = context.colors;
      return AlertDialog(
        title: Text(title),
        content: body == null ? null : Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            autofocus: true,
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: colors.pomegranate,
                    foregroundColor: colors.onPomegranate,
                  )
                : null,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

/// Asks for one line of text. Returns null when cancelled or left empty.
Future<String?> textDialog(
  BuildContext context, {
  required String title,
  required String hint,
  required String confirmLabel,
  String initial = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _TextDialog(
      title: title,
      hint: hint,
      confirmLabel: confirmLabel,
      initial: initial,
    ),
  );
}

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.hint,
    required this.confirmLabel,
    required this.initial,
  });

  final String title;
  final String hint;
  final String confirmLabel;
  final String initial;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _controller = TextEditingController(text: widget.initial)
    ..selection =
        TextSelection(baseOffset: 0, extentOffset: widget.initial.length);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    Navigator.of(context).pop(text.isEmpty ? null : text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 360,
        child: TextField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: widget.hint),
          onSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.confirmLabel)),
      ],
    );
  }
}

/// One entry of a context or overflow menu.
class MenuAction<T> {
  const MenuAction({
    required this.value,
    required this.label,
    this.icon,
    this.destructive = false,
    this.checked = false,
    this.dividerBefore = false,
    this.shortcut,
  });

  final T value;
  final String label;
  final IconData? icon;
  final bool destructive;
  final bool checked;
  final bool dividerBefore;

  /// A shortcut hint shown at the end edge on desktop.
  final String? shortcut;
}

/// Shows a menu at [position] (global coordinates): right-click on desktop,
/// long-press or the overflow button on touch.
Future<T?> showActionMenu<T>(
  BuildContext context, {
  required Offset position,
  required List<MenuAction<T>> actions,
}) {
  final overlay =
      Overlay.of(context).context.findRenderObject()! as RenderBox;
  final colors = context.colors;
  final type = context.type;
  return showMenu<T>(
    context: context,
    position: RelativeRect.fromRect(
      position & const Size(1, 1),
      Offset.zero & overlay.size,
    ),
    items: [
      for (final action in actions) ...[
        if (action.dividerBefore) const PopupMenuDivider(height: 9),
        PopupMenuItem<T>(
          value: action.value,
          height: 40,
          child: Row(
            children: [
              if (action.icon != null) ...[
                Icon(
                  action.icon,
                  size: 18,
                  color:
                      action.destructive ? colors.pomegranate : colors.inkMuted,
                ),
                const SizedBox(width: Space.x3),
              ],
              Expanded(
                child: Text(
                  action.label,
                  style: type.body.copyWith(
                    color: action.destructive ? colors.pomegranate : colors.ink,
                  ),
                ),
              ),
              if (action.checked)
                Icon(Ph.check, size: 16, color: colors.primary),
              if (action.shortcut != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: Space.x4),
                  child: Text(
                    action.shortcut!,
                    textDirection: TextDirection.ltr,
                    style: type.caption.copyWith(color: colors.inkFaint),
                  ),
                ),
            ],
          ),
        ),
      ],
    ],
  );
}

/// The global position of the centre-bottom of the widget [context] belongs
/// to, for anchoring a menu to a button.
Offset menuAnchorOf(BuildContext context) {
  final box = context.findRenderObject()! as RenderBox;
  return box.localToGlobal(Offset(box.size.width / 2, box.size.height));
}
