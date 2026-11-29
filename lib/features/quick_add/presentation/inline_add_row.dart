import 'package:flutter/material.dart';

import '../application/add_context.dart';
import 'quick_add_editor.dart';

/// The desktop "Add a task" row at the top of every task list. Typing and
/// pressing Enter adds a task and leaves the field ready for the next one.
/// It recognises dates and the rest just like the composer, and shows its
/// chips while focused.
class InlineAddRow extends StatelessWidget {
  const InlineAddRow({
    super.key,
    required this.addContext,
    this.focusNode,
    this.hint,
    this.shortcutHint = 'Ctrl+N',
  });

  final AddContext addContext;
  final FocusNode? focusNode;
  final String? hint;

  /// The shortcut shown at the end edge, or null for none.
  final String? shortcutHint;

  @override
  Widget build(BuildContext context) => QuickAddEditor(
        addContext: addContext,
        variant: QuickAddVariant.inline,
        focusNode: focusNode,
        hint: hint,
        shortcutHint: shortcutHint,
      );
}
