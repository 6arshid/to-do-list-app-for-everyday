/// Digit-script helpers. Persian (۰–۹) and Arabic-Indic (٠–٩) digits both
/// map to and from Latin so input in any script is understood.
abstract final class Digits {
  static const _persianZero = 0x06F0;
  static const _arabicZero = 0x0660;
  static const _latinZero = 0x30;

  /// Replaces Latin digits with Persian ones. Leaves everything else alone.
  static String toPersian(String input) {
    StringBuffer? out;
    for (var i = 0; i < input.length; i++) {
      final c = input.codeUnitAt(i);
      if (c >= _latinZero && c <= _latinZero + 9) {
        out ??= StringBuffer(input.substring(0, i));
        out.writeCharCode(c - _latinZero + _persianZero);
      } else {
        out?.writeCharCode(c);
      }
    }
    return out?.toString() ?? input;
  }

  /// Replaces Persian and Arabic-Indic digits with Latin ones.
  static String toLatin(String input) {
    StringBuffer? out;
    for (var i = 0; i < input.length; i++) {
      final c = input.codeUnitAt(i);
      int? latin;
      if (c >= _persianZero && c <= _persianZero + 9) {
        latin = c - _persianZero + _latinZero;
      } else if (c >= _arabicZero && c <= _arabicZero + 9) {
        latin = c - _arabicZero + _latinZero;
      }
      if (latin != null) {
        out ??= StringBuffer(input.substring(0, i));
        out.writeCharCode(latin);
      } else {
        out?.writeCharCode(c);
      }
    }
    return out?.toString() ?? input;
  }
}
