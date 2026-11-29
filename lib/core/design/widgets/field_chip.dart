import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../metrics.dart';
import '../typography.dart';
import 'app_icon.dart';

/// A tappable value in the task detail and the composer: icon, label, soft
/// background. An empty field reads muted.
class FieldChip extends StatelessWidget {
  const FieldChip({
    super.key,
    required this.label,
    this.icon,
    this.leading,
    this.iconColor,
    this.color,
    this.active = false,
    this.onTap,
    this.tooltip,
    this.dense = false,
    this.highlighted = false,
  });

  final String label;
  final IconData? icon;
  final Widget? leading;
  final Color? iconColor;

  /// Overrides the text colour (overdue dates).
  final Color? color;

  /// Whether the field has a value; an empty one reads muted.
  final bool active;
  final VoidCallback? onTap;
  final String? tooltip;

  /// A shorter chip, for the composer's row.
  final bool dense;

  /// The value was recognised in typed text: the chip takes the same tint
  /// as the highlight in the field.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = color ??
        (highlighted
            ? colors.onPrimaryContainer
            : (active ? colors.ink : colors.inkMuted));
    Widget chip = Semantics(
      button: onTap != null,
      child: Material(
        color: highlighted ? colors.primaryContainer : colors.surfaceAlt,
        borderRadius: Radii.chipAll,
        child: InkWell(
          onTap: onTap,
          borderRadius: Radii.chipAll,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: dense ? 32 : 36, maxWidth: 280),
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                  horizontal: dense ? 10 : Space.x3, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: Space.x2),
                  ] else if (icon != null) ...[
                    AppIcon(icon!, size: 16, color: iconColor ?? foreground),
                    if (label.isNotEmpty) SizedBox(width: dense ? 6 : Space.x2),
                  ],
                  if (label.isNotEmpty)
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.type.label.copyWith(color: foreground),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (tooltip != null) chip = Tooltip(message: tooltip!, child: chip);
    return chip;
  }
}
