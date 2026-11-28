import 'package:flutter/material.dart';

/// Font families bundled with the app (§6.3). Never fetched at run time.
abstract final class AppFonts {
  static const latin = 'SchibstedGrotesk';
  static const persian = 'Vazirmatn';
}

/// The type scale, reachable as `context.type`. Sizes are identical in every
/// language; Persian gets 1.15 times the line height because the script
/// needs the room, and never any letter spacing.
@immutable
class AppType extends ThemeExtension<AppType> {
  const AppType({
    required this.display,
    required this.titleL,
    required this.titleM,
    required this.body,
    required this.bodyS,
    required this.label,
    required this.caption,
  });

  factory AppType.build({
    required bool persian,
    required bool compact,
    required Color ink,
  }) {
    final family = persian ? AppFonts.persian : AppFonts.latin;
    final fallback = [persian ? AppFonts.latin : AppFonts.persian];
    final lineScale = persian ? 1.15 : 1.0;

    TextStyle style(double size, double line, FontWeight weight) => TextStyle(
          fontFamily: family,
          fontFamilyFallback: fallback,
          fontSize: size,
          height: line * lineScale / size,
          fontWeight: weight,
          letterSpacing: 0,
          color: ink,
          leadingDistribution: TextLeadingDistribution.even,
          decoration: TextDecoration.none,
        );

    return AppType(
      display: style(40, 44, FontWeight.w700),
      titleL: style(24, 30, FontWeight.w700),
      titleM: style(17, 24, FontWeight.w600),
      body: compact
          ? style(15, 22, FontWeight.w400)
          : style(16, 24, FontWeight.w400),
      bodyS: style(13, 18, FontWeight.w400),
      label: style(13, 16, FontWeight.w600),
      caption: style(12, 16, FontWeight.w500),
    );
  }

  /// 40/44, bold: the day number on Today, the focus timer.
  final TextStyle display;

  /// 24/30, bold: screen titles.
  final TextStyle titleL;

  /// 17/24, semibold: group headers, dialog titles.
  final TextStyle titleM;

  /// 16/24 (15/22 compact): task titles and body text.
  final TextStyle body;

  /// 13/18: the metadata line, notes preview.
  final TextStyle bodyS;

  /// 13/16, semibold: chips, buttons, navigation.
  final TextStyle label;

  /// 12/16, medium: calendar cells, badges.
  final TextStyle caption;

  /// Body at weight 500, for task titles.
  TextStyle get taskTitle => body.copyWith(fontWeight: FontWeight.w500);

  TextTheme toTextTheme() => TextTheme(
        displayLarge: display,
        displayMedium: display,
        displaySmall: display,
        headlineLarge: titleL,
        headlineMedium: titleL,
        headlineSmall: titleL,
        titleLarge: titleL,
        titleMedium: titleM,
        titleSmall: label,
        bodyLarge: body,
        bodyMedium: body,
        bodySmall: bodyS,
        labelLarge: label,
        labelMedium: label,
        labelSmall: caption,
      );

  @override
  AppType copyWith() => this;

  @override
  AppType lerp(covariant AppType? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

extension TabularFigures on TextStyle {
  /// Fixed-width digits, for times, dates, counters and timers.
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

extension AppTypeContext on BuildContext {
  AppType get type => Theme.of(this).extension<AppType>()!;
}
