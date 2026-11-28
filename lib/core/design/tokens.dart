import 'dart:math' as math;
import 'dart:ui';

/// Named colour tokens for one theme (§6.2 of the brief). Screens read these
/// through `context.colors`; nothing else in the app spells out a hex value.
class Palette {
  const Palette({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.outline,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.saffron,
    required this.onSaffron,
    required this.saffronStrong,
    required this.saffronText,
    required this.pomegranate,
    required this.onPomegranate,
    required this.pomegranateContainer,
    required this.lapis,
    required this.lapisContainer,
    required this.pistachio,
    required this.shadow,
  });

  /// Window and page background.
  final Color bg;

  /// Panes, sheets, menus, dialogs.
  final Color surface;

  /// Hover, selected row, chips, input fill.
  final Color surfaceAlt;

  /// Hairlines and dividers.
  final Color outline;

  /// Primary text.
  final Color ink;

  /// Secondary text, metadata.
  final Color inkMuted;

  /// Placeholders, disabled, the empty checkbox ring.
  final Color inkFaint;

  /// The sun. Only as a filled shape of at least 8 px.
  final Color saffron;

  /// Text on saffron fills.
  final Color onSaffron;

  /// Saffron as a line or icon on light surfaces.
  final Color saffronStrong;

  /// Saffron-coloured text.
  final Color saffronText;

  /// High priority, overdue, destructive.
  final Color pomegranate;

  /// Text and icons on a pomegranate fill.
  final Color onPomegranate;

  /// Destructive backgrounds.
  final Color pomegranateContainer;

  /// Low priority, informational.
  final Color lapis;

  /// Informational backgrounds.
  final Color lapisContainer;

  /// Positive trends in statistics.
  final Color pistachio;

  /// Shadow colour of floating layers, already at its final opacity.
  final Color shadow;

  static const day = Palette(
    bg: Color(0xFFF4F8F7),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFE9F0EF),
    outline: Color(0xFFD2DEDC),
    ink: Color(0xFF0F2229),
    inkMuted: Color(0xFF4D6269),
    inkFaint: Color(0xFF6E8288),
    saffron: Color(0xFFF2A413),
    onSaffron: Color(0xFF2B1B00),
    saffronStrong: Color(0xFFB97A00),
    saffronText: Color(0xFF8A5A00),
    pomegranate: Color(0xFFC8283C),
    onPomegranate: Color(0xFFFFFFFF),
    pomegranateContainer: Color(0xFFFBE3E6),
    lapis: Color(0xFF2B4FC7),
    lapisContainer: Color(0xFFE0E7FB),
    pistachio: Color(0xFF3F7D2C),
    shadow: Color(0x1F0F2229), // ink at 12%
  );

  static const night = Palette(
    bg: Color(0xFF0C161B),
    surface: Color(0xFF132128),
    surfaceAlt: Color(0xFF1B2D35),
    outline: Color(0xFF2D444C),
    ink: Color(0xFFE6F0EE),
    inkMuted: Color(0xFFA3B8B9),
    inkFaint: Color(0xFF7C9397),
    saffron: Color(0xFFFFC14D),
    onSaffron: Color(0xFF2B1B00),
    saffronStrong: Color(0xFFFFC14D),
    saffronText: Color(0xFFFFC14D),
    pomegranate: Color(0xFFFF7A88),
    onPomegranate: Color(0xFF3D0810),
    pomegranateContainer: Color(0xFF4A1620),
    lapis: Color(0xFF8FA8FF),
    lapisContainer: Color(0xFF1B2A5C),
    pistachio: Color(0xFF8FCB74),
    shadow: Color(0x66000000), // black at 40%
  );

  /// The dark theme on a pure black background, for OLED screens.
  static const trueBlack = Palette(
    bg: Color(0xFF000000),
    surface: Color(0xFF0A1215),
    surfaceAlt: Color(0xFF1B2D35),
    outline: Color(0xFF2D444C),
    ink: Color(0xFFE6F0EE),
    inkMuted: Color(0xFFA3B8B9),
    inkFaint: Color(0xFF7C9397),
    saffron: Color(0xFFFFC14D),
    onSaffron: Color(0xFF2B1B00),
    saffronStrong: Color(0xFFFFC14D),
    saffronText: Color(0xFFFFC14D),
    pomegranate: Color(0xFFFF7A88),
    onPomegranate: Color(0xFF3D0810),
    pomegranateContainer: Color(0xFF4A1620),
    lapis: Color(0xFF8FA8FF),
    lapisContainer: Color(0xFF1B2A5C),
    pistachio: Color(0xFF8FCB74),
    shadow: Color(0x66000000),
  );
}

/// The four tones an accent contributes to a theme.
class AccentTones {
  const AccentTones({
    required this.primary,
    required this.onPrimary,
    required this.container,
    required this.onContainer,
  });

  /// Accent, links, checked state, today marker.
  final Color primary;

  /// Text and icons on [primary].
  final Color onPrimary;

  /// Selected navigation item, soft highlights.
  final Color container;

  /// Text on [container].
  final Color onContainer;
}

/// The six accent choices offered in settings. Firoozeh is the default.
enum Accent {
  firoozeh(
    day: AccentTones(
      primary: Color(0xFF087F7A),
      onPrimary: Color(0xFFFFFFFF),
      container: Color(0xFFD3F1EC),
      onContainer: Color(0xFF053F3C),
    ),
    night: AccentTones(
      primary: Color(0xFF4FD1C1),
      onPrimary: Color(0xFF00201D),
      container: Color(0xFF0E4A46),
      onContainer: Color(0xFFB4F0E7),
    ),
  ),
  lapis(
    day: AccentTones(
      primary: Color(0xFF2B4FC7),
      onPrimary: Color(0xFFFFFFFF),
      container: Color(0xFFE0E7FB),
      onContainer: Color(0xFF152A75),
    ),
    night: AccentTones(
      primary: Color(0xFF8FA8FF),
      onPrimary: Color(0xFF0A1A4D),
      container: Color(0xFF1B2A5C),
      onContainer: Color(0xFFD5DEFF),
    ),
  ),
  pomegranate(
    day: AccentTones(
      primary: Color(0xFFC8283C),
      onPrimary: Color(0xFFFFFFFF),
      container: Color(0xFFFBE3E6),
      onContainer: Color(0xFF6B0F1C),
    ),
    night: AccentTones(
      primary: Color(0xFFFF7A88),
      onPrimary: Color(0xFF3D0810),
      container: Color(0xFF4A1620),
      onContainer: Color(0xFFFFD5DA),
    ),
  ),
  pistachio(
    day: AccentTones(
      primary: Color(0xFF3F7D2C),
      onPrimary: Color(0xFFFFFFFF),
      container: Color(0xFFDDEFD5),
      onContainer: Color(0xFF1C3D12),
    ),
    night: AccentTones(
      primary: Color(0xFF8FCB74),
      onPrimary: Color(0xFF0E2606),
      container: Color(0xFF234A17),
      onContainer: Color(0xFFCDEBBF),
    ),
  ),
  plum(
    day: AccentTones(
      primary: Color(0xFF7A3E9D),
      onPrimary: Color(0xFFFFFFFF),
      container: Color(0xFFEFE0F7),
      onContainer: Color(0xFF3F1A57),
    ),
    night: AccentTones(
      primary: Color(0xFFC79BE8),
      onPrimary: Color(0xFF2A0F3D),
      container: Color(0xFF46265C),
      onContainer: Color(0xFFEBD6F9),
    ),
  ),
  slate(
    day: AccentTones(
      primary: Color(0xFF4A5C6E),
      onPrimary: Color(0xFFFFFFFF),
      container: Color(0xFFE1E7EC),
      onContainer: Color(0xFF22303D),
    ),
    night: AccentTones(
      primary: Color(0xFFA9B8C6),
      onPrimary: Color(0xFF15202B),
      container: Color(0xFF2A3947),
      onContainer: Color(0xFFD9E2EA),
    ),
  );

  const Accent({required this.day, required this.night});

  final AccentTones day;
  final AccentTones night;

  AccentTones tones(Brightness brightness) =>
      brightness == Brightness.dark ? night : day;
}

/// The twelve colours a list, tag, habit or countdown can take. Each keeps at
/// least 3:1 against `surface` in its theme (enforced by the contrast test).
enum TileColor {
  firoozeh(Color(0xFF087F7A), Color(0xFF4FD1C1)),
  lapis(Color(0xFF2B4FC7), Color(0xFF8FA8FF)),
  pomegranate(Color(0xFFC8283C), Color(0xFFFF7A88)),
  saffron(Color(0xFFB97A00), Color(0xFFFFC14D)),
  pistachio(Color(0xFF3F7D2C), Color(0xFF8FCB74)),
  plum(Color(0xFF7A3E9D), Color(0xFFC79BE8)),
  rose(Color(0xFFC2477F), Color(0xFFF291BB)),
  sumac(Color(0xFF9A3B26), Color(0xFFE58A6F)),
  sky(Color(0xFF1E7FB8), Color(0xFF6CC1F2)),
  olive(Color(0xFF6B7220), Color(0xFFBFC660)),
  slate(Color(0xFF56687A), Color(0xFFA9B8C6)),
  ink(Color(0xFF0F2229), Color(0xFFE6F0EE));

  const TileColor(this.day, this.night);

  final Color day;
  final Color night;

  Color resolve(Brightness brightness) =>
      brightness == Brightness.dark ? night : day;

  /// Looks a colour up by its stored name, falling back to [firoozeh].
  static TileColor parse(String? name) {
    for (final color in values) {
      if (color.name == name) return color;
    }
    return firoozeh;
  }
}

/// WCAG 2.x relative luminance and contrast, used by the contrast test and by
/// code that must pick a readable foreground at run time.
abstract final class Contrast {
  static double luminance(Color color) {
    double channel(double v) => v <= 0.03928
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * channel(color.r) +
        0.7152 * channel(color.g) +
        0.0722 * channel(color.b);
  }

  static double ratio(Color a, Color b) {
    final la = luminance(a);
    final lb = luminance(b);
    final hi = math.max(la, lb);
    final lo = math.min(la, lb);
    return (hi + 0.05) / (lo + 0.05);
  }
}
