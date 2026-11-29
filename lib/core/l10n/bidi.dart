/// Direction helpers for text the user typed, which takes its direction from
/// its own first strong character rather than from the interface language.
library;

enum TextFlow { ltr, rtl }

/// Wraps [text] in a first-strong isolate (FSI ... PDI). Inside a sentence
/// of the other direction, the isolated piece keeps its own direction and
/// takes its place as one unit, so a Latin name inside Persian text (or the
/// reverse) cannot disturb the punctuation around it.
String isolate(String text) =>
    '${String.fromCharCode(0x2068)}$text${String.fromCharCode(0x2069)}';

/// The direction of the first strongly directional character in [text], or
/// null when there is none (digits, punctuation, emoji only).
TextFlow? firstStrongDirection(String text) {
  for (final rune in text.runes) {
    if (_isRtl(rune)) return TextFlow.rtl;
    if (_isLtr(rune)) return TextFlow.ltr;
  }
  return null;
}

bool _isRtl(int c) =>
    (c >= 0x0590 && c <= 0x08FF) || // Hebrew, Arabic, Syriac, Thaana…
    (c >= 0xFB1D && c <= 0xFDFF) || // presentation forms A
    (c >= 0xFE70 && c <= 0xFEFC) || // presentation forms B
    (c >= 0x10800 && c <= 0x10FFF) ||
    (c >= 0x1E800 && c <= 0x1EFFF);

bool _isLtr(int c) {
  if (c >= 0x41 && c <= 0x5A) return true; // A-Z
  if (c >= 0x61 && c <= 0x7A) return true; // a-z
  if (c >= 0xC0 && c <= 0x24F && c != 0xD7 && c != 0xF7) return true; // Latin-1, Extended
  if (c >= 0x370 && c <= 0x58F) return true; // Greek, Cyrillic, Armenian
  if (c >= 0x900 && c <= 0x1FFF) return true; // Indic and others
  if (c >= 0x3040 && c <= 0xD7FF) return true; // CJK, Hangul
  return false;
}
