import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../metrics.dart';

/// What the tile shows.
enum TileState { open, done, wontDo, note }

/// The app's checkbox: a 22 px rounded square with a ring in the priority
/// colour. Checking it fills it with the accent, draws the check in over
/// 180 ms and pops a small saffron sun at the upper end corner, echoing the
/// logo. The drawn size is fixed; the tap target is [targetSize].
class TileCheckbox extends StatefulWidget {
  const TileCheckbox({
    super.key,
    required this.state,
    this.ringColor,
    this.onChanged,
    this.targetSize = 48,
    this.semanticLabel,
  });

  final TileState state;

  /// The ring when open: the priority colour, or faint ink for none.
  final Color? ringColor;

  /// Called with the wanted checked state. Null makes the tile read-only.
  final ValueChanged<bool>? onChanged;
  final double targetSize;

  /// Null leaves semantics to the surrounding row.
  final String? semanticLabel;

  static const double size = 22;

  @override
  State<TileCheckbox> createState() => _TileCheckboxState();
}

class _TileCheckboxState extends State<TileCheckbox>
    with TickerProviderStateMixin {
  late final AnimationController _check = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    value: widget.state == TileState.done ? 1 : 0,
  );
  late final AnimationController _sun = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: 1,
  );
  bool _hovered = false;

  @override
  void didUpdateWidget(TileCheckbox old) {
    super.didUpdateWidget(old);
    final wasDone = old.state == TileState.done;
    final isDone = widget.state == TileState.done;
    if (wasDone == isDone) return;
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (isDone) {
      if (reduced) {
        _check.value = 1;
      } else {
        _check.forward(from: 0);
        _sun.forward(from: 0);
      }
    } else {
      if (reduced) {
        _check.value = 0;
      } else {
        _check.reverse();
      }
      _sun.value = 1;
    }
  }

  @override
  void dispose() {
    _check.dispose();
    _sun.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final interactive =
        widget.onChanged != null && widget.state != TileState.note;

    Widget tile = AnimatedBuilder(
      animation: Listenable.merge([_check, _sun]),
      builder: (context, _) => CustomPaint(
        size: const Size.square(TileCheckbox.size),
        painter: _TilePainter(
          state: widget.state,
          check: _check.value,
          sun: _sun.value,
          ring: widget.ringColor ?? colors.inkFaint,
          fill: colors.primary,
          mark: colors.onPrimary,
          faint: colors.inkFaint,
          saffron: colors.saffron,
          hover: _hovered && interactive ? colors.surfaceAlt : null,
          rtl: Directionality.of(context) == TextDirection.rtl,
        ),
      ),
    );

    tile = SizedBox.square(
      dimension: widget.targetSize,
      child: Center(child: tile),
    );

    if (interactive) {
      tile = MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => widget.onChanged!(widget.state == TileState.open),
          child: tile,
        ),
      );
    }

    final label = widget.semanticLabel;
    if (label == null) return ExcludeSemantics(child: tile);
    return Semantics(
      label: label,
      checked: widget.state == TileState.note
          ? null
          : widget.state != TileState.open,
      button: interactive,
      onTap: interactive
          ? () => widget.onChanged!(widget.state == TileState.open)
          : null,
      excludeSemantics: true,
      child: tile,
    );
  }
}

class _TilePainter extends CustomPainter {
  _TilePainter({
    required this.state,
    required this.check,
    required this.sun,
    required this.ring,
    required this.fill,
    required this.mark,
    required this.faint,
    required this.saffron,
    required this.hover,
    required this.rtl,
  });

  final TileState state;

  /// 0 unchecked, 1 fully checked.
  final double check;

  /// 0 just completed, 1 the sun has faded.
  final double sun;
  final Color ring;
  final Color fill;
  final Color mark;
  final Color faint;
  final Color saffron;
  final Color? hover;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final rect = Offset.zero & size;

    if (state == TileState.note) {
      canvas.drawLine(
        Offset(s * 0.27, s / 2),
        Offset(s * 0.73, s / 2),
        Paint()
          ..color = faint
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
      return;
    }

    final inner = RRect.fromRectAndRadius(
        rect.deflate(1), const Radius.circular(Radii.checkbox - 1));

    if (hover != null && check == 0) {
      canvas.drawRRect(inner, Paint()..color = hover!);
    }

    final wontDo = state == TileState.wontDo;
    final ringColor = wontDo ? faint : Color.lerp(ring, fill, check)!;
    if (check > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(Radii.checkbox)),
        Paint()..color = fill.withValues(alpha: check),
      );
    }
    if (check < 1) {
      canvas.drawRRect(
        inner,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = ringColor.withValues(alpha: ringColor.a * (1 - check)),
      );
    }

    if (wontDo) {
      // A diagonal from the lower start corner to the upper end corner.
      final from = Offset(rtl ? s * 0.72 : s * 0.28, s * 0.72);
      final to = Offset(rtl ? s * 0.28 : s * 0.72, s * 0.28);
      canvas.drawLine(
        from,
        to,
        Paint()
          ..color = faint
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
      return;
    }

    if (check > 0) {
      // The check mark is not mirrored: it reads the same in every script.
      final path = Path()
        ..moveTo(s * 0.26, s * 0.53)
        ..lineTo(s * 0.43, s * 0.69)
        ..lineTo(s * 0.75, s * 0.34);
      final PathMetric metric = path.computeMetrics().first;
      canvas.drawPath(
        metric.extractPath(0, metric.length * Curves.easeOut.transform(check)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = mark,
      );
    }

    if (sun < 1) {
      // The saffron sun: pops in during the first fifth, then fades.
      final pop = (sun / 0.2).clamp(0.0, 1.0);
      final fade = 1 - Curves.easeIn.transform(sun);
      final center = Offset(rtl ? 1.5 : s - 1.5, 1.5);
      canvas.drawCircle(
        center,
        2.5 * Curves.easeOutBack.transform(pop),
        Paint()..color = saffron.withValues(alpha: fade),
      );
    }
  }

  @override
  bool shouldRepaint(_TilePainter old) =>
      old.state != state ||
      old.check != check ||
      old.sun != sun ||
      old.ring != ring ||
      old.fill != fill ||
      old.mark != mark ||
      old.hover != hover ||
      old.rtl != rtl;
}
