import 'package:flutter/widgets.dart';

/// Spacing on a 4-point grid (§6.4).
abstract final class Space {
  static const double x1 = 4;
  static const double x2 = 8;
  static const double x3 = 12;
  static const double x4 = 16;
  static const double x6 = 24;
  static const double x8 = 32;
  static const double x12 = 48;
}

/// Corner radii follow hierarchy, not one value everywhere.
abstract final class Radii {
  static const double checkbox = 7;
  static const double chip = 10;
  static const double button = 10;
  static const double input = 14;
  static const double card = 14;
  static const double sheet = 24;

  static const chipAll = BorderRadius.all(Radius.circular(chip));
  static const buttonAll = BorderRadius.all(Radius.circular(button));
  static const cardAll = BorderRadius.all(Radius.circular(card));
  static const sheetAll = BorderRadius.all(Radius.circular(sheet));
  static const sheetTop = BorderRadius.vertical(top: Radius.circular(sheet));

  /// The app tile: 22.5% of its size.
  static double tile(double size) => size * 0.225;
}

/// Layout breakpoints and fixed sizes.
abstract final class Breakpoints {
  /// Below this: bottom bar, one pane, detail as a sheet.
  static const double medium = 600;

  /// From this up: sidebar and three panes.
  static const double wide = 1024;

  /// Task lists never read wider than this.
  static const double readingWidth = 760;

  static const double sidebarWidth = 264;
  static const double detailWidth = 400;
}

enum LayoutSize {
  compact,
  medium,
  wide;

  static LayoutSize of(BuildContext context) =>
      forWidth(MediaQuery.sizeOf(context).width);

  static LayoutSize forWidth(double width) {
    if (width < Breakpoints.medium) return compact;
    if (width < Breakpoints.wide) return medium;
    return wide;
  }

  bool get isCompact => this == compact;
  bool get isWide => this == wide;

  /// Page gutters: 16 on phones, 24 on wider layouts.
  double get gutter => this == compact ? Space.x4 : Space.x6;
}

/// Durations and curves (§6.6). Motion answers an action; nothing moves on
/// its own except the Day Arc celebration.
abstract final class Motion {
  /// State changes.
  static const fast = Duration(milliseconds: 120);

  /// Entering and leaving.
  static const enter = Duration(milliseconds: 200);

  /// Panes and sheets.
  static const pane = Duration(milliseconds: 320);

  static const Curve enterCurve = Curves.easeOutCubic;
  static const Curve exitCurve = Curves.easeInCubic;

  /// [duration], or zero when the system asks for reduced motion.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;

  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);
}
