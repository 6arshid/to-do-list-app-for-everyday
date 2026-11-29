import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/widgets/app_icon.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/providers.dart';
import '../application/add_context.dart';
import 'quick_add_editor.dart';

/// Opens the composer: the one floating surface with a shadow. On touch it
/// sits above the keyboard as a sheet; with a pointer it is a centred
/// dialog. After each task it stays open and empty for the next one; back
/// or Escape closes it.
Future<void> showComposer(BuildContext context, AddContext addContext) {
  final idiom = ProviderScope.containerOf(context).read(inputIdiomProvider);
  if (idiom == InputIdiom.pointer) {
    return showDialog<void>(
      context: context,
      barrierColor: const Color(0x33000000),
      builder: (context) => Dialog(
        alignment: const Alignment(0, -0.4),
        insetPadding: const EdgeInsets.all(Space.x6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Composer(addContext: addContext, inDialog: true),
        ),
      ),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x33000000),
    builder: (context) => Composer(addContext: addContext),
  );
}

class Composer extends StatelessWidget {
  const Composer({super.key, required this.addContext, this.inDialog = false});

  final AddContext addContext;
  final bool inDialog;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final editor = Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
          Space.x4, Space.x2, Space.x2, Space.x3),
      child: QuickAddEditor(addContext: addContext, autofocus: true),
    );
    if (inDialog) return editor;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: Radii.sheetTop,
          boxShadow: colors.floatingShadow,
        ),
        child: SafeArea(top: false, child: editor),
      ),
    );
  }
}

/// The floating add button of touch layouts: a rounded tile, not a circle.
class AddTaskButton extends StatelessWidget {
  const AddTaskButton({super.key, required this.addContext});

  final AddContext addContext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FloatingActionButton(
      tooltip: l10n.addTaskHint,
      onPressed: () => showComposer(context, addContext),
      child: const AppIcon(Ph.plus, size: 26),
    );
  }
}
