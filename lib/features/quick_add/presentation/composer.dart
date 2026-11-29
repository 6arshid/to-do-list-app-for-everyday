import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/app_icon.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../application/add_context.dart';
import '../application/quick_add.dart';

/// Opens the composer: the one floating surface with a shadow, sitting above
/// the keyboard. After each task it stays open and empty for the next one;
/// back or Escape closes it.
Future<void> showComposer(BuildContext context, AddContext addContext) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x33000000),
    builder: (context) => Composer(addContext: addContext),
  );
}

class Composer extends ConsumerStatefulWidget {
  const Composer({super.key, required this.addContext});

  final AddContext addContext;

  @override
  ConsumerState<Composer> createState() => _ComposerState();
}

class _ComposerState extends ConsumerState<Composer> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    _controller.clear();
    _focus.requestFocus();
    await ref.read(quickAddProvider).addPlain(text, widget.addContext);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: Radii.sheetTop,
          boxShadow: colors.floatingShadow,
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(
            Space.x4, Space.x4, Space.x2, Space.x3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                autofocus: true,
                minLines: 1,
                maxLines: 4,
                style: context.type.body,
                textInputAction: TextInputAction.done,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: l10n.addTaskHint,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
                onSubmitted: (_) => _submit(),
              ),
            ),
            ListenableBuilder(
              listenable: _controller,
              builder: (context, _) {
                final ready = _controller.text.trim().isNotEmpty;
                return IconButton.filled(
                  tooltip: l10n.actionAdd,
                  onPressed: ready ? _submit : null,
                  icon: const AppIcon(Ph.arrowUp, size: 20),
                );
              },
            ),
          ],
        ),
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
