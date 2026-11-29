import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../metrics.dart';
import '../typography.dart';

/// Shows [builder] as a bottom sheet on phones and as a centred dialog on
/// wider layouts, so pickers feel native in both idioms.
Future<T?> showAdaptiveSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  double maxWidth = 420,
  double maxHeightFactor = 0.85,
}) {
  final compact = LayoutSize.of(context).isCompact;
  if (compact) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: false,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * maxHeightFactor,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetGrabber(),
              Flexible(child: builder(context)),
            ],
          ),
        ),
      ),
    );
  }
  return showDialog<T>(
    context: context,
    builder: (context) => Dialog(
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: MediaQuery.sizeOf(context).height * maxHeightFactor,
        ),
        child: builder(context),
      ),
    ),
  );
}

/// The small bar at the top of a bottom sheet.
class SheetGrabber extends StatelessWidget {
  const SheetGrabber({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: Space.x2, bottom: Space.x1),
        child: Center(
          child: Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: context.colors.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      );
}

/// A sheet or dialog body: a title row, scrolling content, optional actions.
class SheetScaffold extends StatelessWidget {
  const SheetScaffold({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
    this.trailing,
    this.scrollable = true,
  });

  final String title;
  final Widget child;

  /// Buttons along the bottom edge.
  final List<Widget> actions;

  /// A control at the end of the title row.
  final Widget? trailing;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
              Space.x6, Space.x4, Space.x4, Space.x2),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: context.type.titleM),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
        Flexible(
          child: scrollable ? SingleChildScrollView(child: child) : child,
        ),
        if (actions.isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
                Space.x6, Space.x2, Space.x6, Space.x4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(width: Space.x2),
                  actions[i],
                ],
              ],
            ),
          )
        else
          const SizedBox(height: Space.x3),
      ],
    );
  }
}
