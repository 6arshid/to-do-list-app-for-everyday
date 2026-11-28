import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../app_colors.dart';
import '../metrics.dart';
import '../typography.dart';

/// The brand glyph (check and sun) in a single colour.
class BrandGlyph extends StatelessWidget {
  const BrandGlyph({super.key, this.size = 48, this.color});

  final double size;
  final Color? color;

  static const _asset = 'assets/branding/glyph_mono.svg';

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SvgPicture.asset(
        _asset,
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(
            color ?? context.colors.inkFaint, BlendMode.srcIn),
      ),
    );
  }
}

/// An empty screen: the glyph, one line of copy and at most one action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Space.x8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandGlyph(),
              const SizedBox(height: Space.x4),
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.type.body.copyWith(color: context.colors.inkMuted),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: Space.x4),
                FilledButton.tonal(
                  onPressed: onAction,
                  child: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
