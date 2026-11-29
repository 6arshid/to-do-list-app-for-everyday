import 'package:flutter/material.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../domain/day_progress.dart';

/// The Day Arc (§6.5): a shallow arc across the Today header, like the
/// sun's path over a horizon. The done part is drawn in the accent from the
/// start edge (so it runs right to left in Persian) and a small saffron sun
/// sits at the progress point. When the last task of the day is done the
/// sun travels to the end and the arc turns saffron: the app's only
/// celebration, played at most once a day and never with reduced motion.
class DayArc extends StatefulWidget {
  const DayArc({
    super.key,
    required this.progress,
    this.celebrate = false,
    this.onCelebrated,
    this.height = 36,
  });

  final DayProgress progress;

  /// Whether finishing the day now may play the celebration.
  final bool celebrate;

  /// Called once the day has been finished while this arc was showing, so
  /// the celebration is not played again today.
  final VoidCallback? onCelebrated;
  final double height;

  /// How long the sun takes to travel to the end of the arc.
  static const travel = Duration(milliseconds: 900);

  @override
  State<DayArc> createState() => _DayArcState();
}

class _DayArcState extends State<DayArc> with TickerProviderStateMixin {
  late final AnimationController _position = AnimationController(
    vsync: this,
    value: _target(widget.progress),
  );

  /// 0 is the accent, 1 is saffron.
  late final AnimationController _glow = AnimationController(
    vsync: this,
    value: widget.progress.isComplete ? 1 : 0,
  );

  static double _target(DayProgress progress) =>
      progress.isComplete ? 1 : progress.fraction;

  @override
  void didUpdateWidget(DayArc old) {
    super.didUpdateWidget(old);
    final progress = widget.progress;
    if (progress == old.progress) return;
    final target = _target(progress);
    final glow = progress.isComplete ? 1.0 : 0.0;
    final finishing = progress.isComplete && !old.progress.isComplete;
    final celebrated = widget.onCelebrated;
    if (finishing && celebrated != null) {
      // Recording it changes state elsewhere, which cannot happen while
      // the tree is building.
      WidgetsBinding.instance.addPostFrameCallback((_) => celebrated());
    }

    if (MediaQuery.disableAnimationsOf(context)) {
      _position.value = target;
      _glow.value = glow;
      return;
    }
    if (finishing && widget.celebrate) {
      // The celebration: the sun travels the rest of its path, then the
      // arc warms to saffron.
      _position
          .animateTo(1, duration: DayArc.travel, curve: Curves.easeInOutCubic)
          .whenCompleteOrCancel(() {
        if (mounted && widget.progress.isComplete) {
          _glow.animateTo(1,
              duration: Motion.pane, curve: Motion.enterCurve);
        }
      });
      return;
    }
    _position.animateTo(target,
        duration: Motion.enter, curve: Motion.enterCurve);
    _glow.animateTo(glow, duration: Motion.fast);
  }

  @override
  void dispose() {
    _position.dispose();
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      height: widget.height,
      child: AnimatedBuilder(
        animation: Listenable.merge([_position, _glow]),
        builder: (context, _) => CustomPaint(
          size: Size.infinite,
          painter: _ArcPainter(
            position: _position.value,
            glow: _glow.value,
            track: colors.outline,
            done: colors.primary,
            warm: colors.saffronStrong,
            sun: colors.saffron,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  _ArcPainter({
    required this.position,
    required this.glow,
    required this.track,
    required this.done,
    required this.warm,
    required this.sun,
    required this.rtl,
  });

  final double position;
  final double glow;
  final Color track;
  final Color done;
  final Color warm;
  final Color sun;
  final bool rtl;

  static const _sunRadius = 5.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 4 * _sunRadius) return;
    if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    const inset = _sunRadius + 1;
    const left = inset;
    final right = size.width - inset;
    final base = size.height - inset;
    const top = inset;
    // A quadratic curve whose highest point is [top].
    final path = Path()
      ..moveTo(left, base)
      ..quadraticBezierTo(size.width / 2, 2 * top - base, right, base);

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    // The horizon, then the sun's path.
    canvas.drawLine(Offset(0, base), Offset(size.width, base),
        Paint()
          ..color = track
          ..strokeWidth = 1);
    canvas.drawPath(path, line..color = track);

    final metric = path.computeMetrics().first;
    final at = metric.length * position.clamp(0.0, 1.0);
    if (at > 0) {
      canvas.drawPath(
          metric.extractPath(0, at), line..color = Color.lerp(done, warm, glow)!);
    }
    final point = metric.getTangentForOffset(at)?.position ?? Offset(left, base);
    canvas.drawCircle(point, _sunRadius, Paint()..color = sun);
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.position != position ||
      old.glow != glow ||
      old.track != track ||
      old.done != done ||
      old.warm != warm ||
      old.sun != sun ||
      old.rtl != rtl;
}
