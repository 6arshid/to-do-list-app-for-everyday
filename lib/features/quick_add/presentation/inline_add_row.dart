import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/app_icon.dart';
import '../../../core/design/widgets/tile_checkbox.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../tasks/presentation/task_style.dart';
import '../application/add_context.dart';
import '../application/quick_add.dart';

/// The desktop "Add a task" row at the top of every task list. Typing and
/// pressing Enter adds a task and leaves the field ready for the next one.
class InlineAddRow extends ConsumerStatefulWidget {
  const InlineAddRow({
    super.key,
    required this.addContext,
    this.focusNode,
    this.hint,
    this.shortcutHint = 'Ctrl+N',
    this.onSubmit,
  });

  final AddContext addContext;
  final FocusNode? focusNode;
  final String? hint;

  /// The shortcut shown at the end edge, or null for none.
  final String? shortcutHint;

  /// Replaces the default "add as plain text"; the composer passes its own.
  final Future<void> Function(String text)? onSubmit;

  @override
  ConsumerState<InlineAddRow> createState() => _InlineAddRowState();
}

class _InlineAddRowState extends ConsumerState<InlineAddRow> {
  final _controller = TextEditingController();
  late final FocusNode _focus = widget.focusNode ?? FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  void _onFocus() {
    if (_focused != _focus.hasFocus) {
      setState(() => _focused = _focus.hasFocus);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    if (widget.focusNode == null) _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    _controller.clear();
    _focus.requestFocus();
    if (widget.onSubmit != null) {
      await widget.onSubmit!(text);
    } else {
      await ref.read(quickAddProvider).addPlain(text, widget.addContext);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final metrics = ref.watch(rowMetricsProvider);
    final size = LayoutSize.of(context);
    final startPad = size.gutter - metrics.tileInset;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
          Space.x2, Space.x1, Space.x2, Space.x1),
      child: AnimatedContainer(
        duration: Motion.of(context, Motion.fast),
        decoration: BoxDecoration(
          color: _focused ? colors.surface : Colors.transparent,
          borderRadius: Radii.cardAll,
          border: Border.all(
            color: _focused ? colors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        padding: EdgeInsetsDirectional.only(
          start: (startPad - Space.x2 - 2).clamp(0, double.infinity),
          end: size.gutter - Space.x2 - 2,
        ),
        child: Row(
          children: [
            SizedBox.square(
              dimension: metrics.tileTarget,
              child: Center(
                child: SizedBox.square(
                  dimension: TileCheckbox.size,
                  child: Center(
                    child: AppIcon(
                      Ph.plus,
                      size: 18,
                      color: _focused ? colors.primary : colors.inkFaint,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: Space.x3 - metrics.tileInset),
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                style: context.type.body,
                textInputAction: TextInputAction.done,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: widget.hint ?? l10n.addTaskHint,
                  filled: false,
                  isCollapsed: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                      vertical: (metrics.minHeight - 24) / 2),
                ),
                onSubmitted: (_) => _submit(),
                onTapOutside: (_) {},
              ),
            ),
            if (widget.shortcutHint != null && !_focused)
              Text(
                widget.shortcutHint!,
                textDirection: TextDirection.ltr,
                style: context.type.caption.copyWith(color: colors.inkFaint),
              ),
          ],
        ),
      ),
    );
  }
}
