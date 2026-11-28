import 'package:flutter/material.dart';

import 'tokens.dart';

/// The resolved colour tokens for the current theme, reachable from any
/// widget as `context.colors`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.brightness,
    required this.palette,
    required this.accent,
  });

  final Brightness brightness;
  final Palette palette;
  final AccentTones accent;

  bool get isDark => brightness == Brightness.dark;

  Color get bg => palette.bg;
  Color get surface => palette.surface;
  Color get surfaceAlt => palette.surfaceAlt;
  Color get outline => palette.outline;
  Color get ink => palette.ink;
  Color get inkMuted => palette.inkMuted;
  Color get inkFaint => palette.inkFaint;
  Color get primary => accent.primary;
  Color get onPrimary => accent.onPrimary;
  Color get primaryContainer => accent.container;
  Color get onPrimaryContainer => accent.onContainer;
  Color get saffron => palette.saffron;
  Color get onSaffron => palette.onSaffron;
  Color get saffronStrong => palette.saffronStrong;
  Color get saffronText => palette.saffronText;
  Color get pomegranate => palette.pomegranate;
  Color get onPomegranate => palette.onPomegranate;
  Color get pomegranateContainer => palette.pomegranateContainer;
  Color get lapis => palette.lapis;
  Color get lapisContainer => palette.lapisContainer;
  Color get pistachio => palette.pistachio;

  /// A list, tag, habit or countdown colour for this theme.
  Color tile(TileColor color) => color.resolve(brightness);

  /// The one shadow in the app, for floating layers only: the composer,
  /// menus, dialogs and a row being dragged.
  List<BoxShadow> get floatingShadow => [
        BoxShadow(
          color: palette.shadow,
          offset: const Offset(0, 8),
          blurRadius: 24,
        ),
      ];

  @override
  AppColors copyWith({
    Brightness? brightness,
    Palette? palette,
    AccentTones? accent,
  }) =>
      AppColors(
        brightness: brightness ?? this.brightness,
        palette: palette ?? this.palette,
        accent: accent ?? this.accent,
      );

  @override
  AppColors lerp(covariant AppColors? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
