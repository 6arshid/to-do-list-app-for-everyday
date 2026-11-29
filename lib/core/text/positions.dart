/// Fractional manual ordering. A row's `position` is a double; moving a row
/// between two neighbours takes their midpoint, so no other row changes.
/// When neighbours get too close to tell apart, the group is renumbered.
abstract final class Positions {
  static const double step = 1024;

  /// Below this gap two positions are considered collided.
  static const double minGap = 1e-6;

  /// A position between [before] and [after], either of which may be absent
  /// (the start or the end of the list).
  static double between(double? before, double? after) {
    if (before == null && after == null) return step;
    if (before == null) return after! - step;
    if (after == null) return before + step;
    return (before + after) / 2;
  }

  /// The position after the last one.
  static double after(double? last) => last == null ? step : last + step;

  /// Whether inserting between these neighbours needs a renumber first.
  static bool exhausted(double? before, double? after) {
    if (before == null || after == null) return false;
    return (after - before).abs() < minGap * 2;
  }

  /// Evenly spaced positions for [count] rows, in order.
  static List<double> spread(int count) =>
      [for (var i = 0; i < count; i++) (i + 1) * step];
}
