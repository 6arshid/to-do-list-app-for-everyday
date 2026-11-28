import 'dart:ui';

import 'package:everyday_todo/core/design/tokens.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG 2.x: 4.5:1 for text, 3:1 for meaningful graphics and large text.
const _text = 4.5;
const _graphic = 3.0;

void _expectContrast(String name, Color fg, Color bg, double minimum) {
  final ratio = Contrast.ratio(fg, bg);
  expect(ratio, greaterThanOrEqualTo(minimum),
      reason: '$name is ${ratio.toStringAsFixed(2)}:1, needs $minimum:1');
}

void main() {
  const themes = {
    'day': (Palette.day, Brightness.light),
    'night': (Palette.night, Brightness.dark),
    'true black': (Palette.trueBlack, Brightness.dark),
  };

  for (final MapEntry(key: name, value: (palette, brightness))
      in themes.entries) {
    group('$name palette', () {
      final backgrounds = {
        'bg': palette.bg,
        'surface': palette.surface,
        'surfaceAlt': palette.surfaceAlt,
      };

      test('primary and secondary text reads on every background', () {
        for (final MapEntry(key: bgName, value: bg) in backgrounds.entries) {
          _expectContrast('ink on $bgName', palette.ink, bg, _text);
          _expectContrast('inkMuted on $bgName', palette.inkMuted, bg, _text);
        }
      });

      test('faint ink is visible as a ring and placeholder', () {
        for (final MapEntry(key: bgName, value: bg) in backgrounds.entries) {
          _expectContrast('inkFaint on $bgName', palette.inkFaint, bg, _graphic);
        }
      });

      test('semantic colours read as text on page and pane', () {
        for (final bgName in ['bg', 'surface']) {
          final bg = backgrounds[bgName]!;
          _expectContrast('pomegranate on $bgName', palette.pomegranate, bg, _text);
          _expectContrast('lapis on $bgName', palette.lapis, bg, _text);
          _expectContrast('pistachio on $bgName', palette.pistachio, bg, _text);
          _expectContrast('saffronText on $bgName', palette.saffronText, bg, _text);
        }
      });

      test('semantic colours work as graphics on every background', () {
        for (final MapEntry(key: bgName, value: bg) in backgrounds.entries) {
          _expectContrast('pomegranate on $bgName', palette.pomegranate, bg, _graphic);
          _expectContrast('lapis on $bgName', palette.lapis, bg, _graphic);
          _expectContrast('pistachio on $bgName', palette.pistachio, bg, _graphic);
          _expectContrast('saffronStrong on $bgName', palette.saffronStrong, bg, _graphic);
        }
      });

      test('text on fills', () {
        _expectContrast('onSaffron on saffron', palette.onSaffron, palette.saffron, _text);
        _expectContrast('onPomegranate on pomegranate', palette.onPomegranate, palette.pomegranate, _text);
        _expectContrast('pomegranate on its container', palette.pomegranate, palette.pomegranateContainer, _text);
        _expectContrast('ink on pomegranate container', palette.ink, palette.pomegranateContainer, _text);
        _expectContrast('lapis on its container', palette.lapis, palette.lapisContainer, _text);
        _expectContrast('ink on lapis container', palette.ink, palette.lapisContainer, _text);
      });

      test('every accent keeps text contrast', () {
        for (final accent in Accent.values) {
          final tones = accent.tones(brightness);
          final label = accent.name;
          _expectContrast('$label onPrimary', tones.onPrimary, tones.primary, _text);
          _expectContrast('$label onContainer', tones.onContainer, tones.container, _text);
          _expectContrast('$label primary on bg', tones.primary, palette.bg, _text);
          _expectContrast('$label primary on surface', tones.primary, palette.surface, _text);
          _expectContrast('$label primary on surfaceAlt', tones.primary, palette.surfaceAlt, _graphic);
          _expectContrast('$label ink on container', palette.ink, tones.container, _text);
        }
      });

      test('the list and tag palette stands out from its surface', () {
        for (final color in TileColor.values) {
          final resolved = color.resolve(brightness);
          _expectContrast('${color.name} on surface', resolved, palette.surface, _graphic);
          _expectContrast('${color.name} on bg', resolved, palette.bg, _graphic);
          _expectContrast('${color.name} on surfaceAlt', resolved, palette.surfaceAlt, _graphic);
        }
      });
    });
  }

  test('priority colours are distinguishable from the unprioritised ring', () {
    for (final palette in [Palette.day, Palette.night]) {
      for (final bg in [palette.bg, palette.surface]) {
        _expectContrast('high', palette.pomegranate, bg, _graphic);
        _expectContrast('medium', palette.saffronStrong, bg, _graphic);
        _expectContrast('low', palette.lapis, bg, _graphic);
        _expectContrast('none', palette.inkFaint, bg, _graphic);
      }
    }
  });

  test('light saffron is never used as a thin line: it fails on white', () {
    // Documents why saffronStrong exists. If this ever passes, the rule in
    // the brief can be relaxed.
    expect(Contrast.ratio(Palette.day.saffron, Palette.day.surface),
        lessThan(_graphic));
  });
}
