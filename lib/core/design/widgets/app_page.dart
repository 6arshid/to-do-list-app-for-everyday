import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/gen/app_localizations.dart';
import '../app_colors.dart';
import '../metrics.dart';
import '../phosphor.dart';
import '../typography.dart';
import 'app_icon.dart';

/// The standard screen frame: a title row with actions over a body, both
/// capped at the reading width so the title lines up with the content.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.body,
    this.titleWidget,
    this.actions = const [],
    this.floatingActionButton,
    this.maxWidth = Breakpoints.readingWidth,
    this.showBack,
    this.belowHeader,
  });

  final String title;

  /// Replaces the title text. [title] still names the page for semantics.
  final Widget? titleWidget;
  final Widget body;
  final List<Widget> actions;
  final Widget? floatingActionButton;

  /// Null lets the header and body use the full width (calendar, board).
  final double? maxWidth;

  /// Whether to offer a way back. By default: when there is something to pop
  /// and the layout is not wide, where the sidebar is the way back. Pages
  /// that sit under another page (About under Settings) pass true.
  final bool? showBack;

  /// A fixed strip between the header and the scrolling body.
  final Widget? belowHeader;

  @override
  Widget build(BuildContext context) {
    final size = LayoutSize.of(context);
    final canPop =
        GoRouter.of(context).canPop() || Navigator.of(context).canPop();
    final back = canPop && (showBack ?? !size.isWide);
    final l10n = AppLocalizations.of(context);

    Widget constrain(Widget child) {
      if (maxWidth == null) return child;
      return Align(
        alignment: AlignmentDirectional.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth!),
          child: child,
        ),
      );
    }

    final header = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: back ? size.gutter - Space.x3 : size.gutter,
          end: size.gutter - Space.x2,
        ),
        child: Row(
          children: [
            if (back)
              IconButton(
                tooltip: l10n.actionBack,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const AppIcon(Ph.arrowLeft),
              ),
            if (back) const SizedBox(width: Space.x1),
            Expanded(
              child: Semantics(
                header: true,
                namesRoute: true,
                label: titleWidget == null ? null : title,
                child: titleWidget ??
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.titleL,
                    ),
              ),
            ),
            ...actions,
          ],
        ),
      ),
    );

    return Scaffold(
      floatingActionButton: floatingActionButton,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            constrain(header),
            if (belowHeader != null) constrain(belowHeader!),
            Expanded(child: constrain(body)),
          ],
        ),
      ),
    );
  }
}

/// A group header in Title M with an optional count and trailing action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.count,
    this.trailing,
    this.color,
    this.padding,
  });

  final String title;

  /// Already formatted in the user's digits.
  final String? count;
  final Widget? trailing;
  final Color? color;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final gutter = LayoutSize.of(context).gutter;
    return Semantics(
      header: true,
      child: Padding(
        padding: padding ??
            EdgeInsetsDirectional.fromSTEB(gutter, Space.x6, gutter, Space.x2),
        child: Row(
          children: [
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.titleM.copyWith(color: color ?? colors.ink),
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: Space.x2),
              Text(
                count!,
                style: context.type.titleM.tabular.copyWith(
                    color: colors.inkMuted, fontWeight: FontWeight.w500),
              ),
            ],
            if (trailing != null) ...[const Spacer(), trailing!],
          ],
        ),
      ),
    );
  }
}
