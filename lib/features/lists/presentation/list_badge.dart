import 'package:flutter/material.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/typography.dart';
import '../domain/task_list.dart';

/// A list's mark in navigation and pickers: its emoji on a tinted tile, or a
/// small coloured tile when it has none. Rounded squares, never circles.
class ListBadge extends StatelessWidget {
  const ListBadge({super.key, required this.list, this.size = 22});

  final TaskList list;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (list.isInbox) {
      return Icon(Ph.tray, size: size - 2, color: colors.inkMuted);
    }
    final color = colors.tile(TileColor.parse(list.color));
    final emoji = list.emoji;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: emoji == null ? color : color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(size * 0.3),
        ),
        child: emoji == null
            ? null
            : Text(
                emoji,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: size * 0.62,
                  height: 1,
                  fontFamilyFallback: const [AppFonts.latin],
                ),
              ),
      ),
    );
  }
}

/// A small coloured tile, for tags, sections and palette legends.
class ColorDot extends StatelessWidget {
  const ColorDot({super.key, required this.color, this.size = 10});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(size * 0.3),
        ),
      );
}
