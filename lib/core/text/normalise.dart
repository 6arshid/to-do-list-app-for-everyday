/// Text folding for search and for matching names. Two strings that a person
/// would call the same word compare equal after this: case, Persian and
/// Arabic letter variants, zero-width non-joiners and digit script all stop
/// mattering.
library;

const _zwnj = 0x200C;
const _zwj = 0x200D;

/// Folds [input] for comparison and search.
String normaliseForSearch(String input) {
  final out = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    final mapped = _fold(rune);
    if (mapped != null) out.writeCharCode(mapped);
  }
  return out.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Returns the folded code point, or null to drop the character.
int? _fold(int c) {
  if (c == _zwnj || c == _zwj) return null;
  // Arabic diacritics, superscript alef, hamza above/below, tatweel.
  if ((c >= 0x064B && c <= 0x065F) || c == 0x0670 || c == 0x0640) return null;
  // Persian and Arabic-Indic digits to Latin.
  if (c >= 0x06F0 && c <= 0x06F9) return c - 0x06F0 + 0x30;
  if (c >= 0x0660 && c <= 0x0669) return c - 0x0660 + 0x30;
  switch (c) {
    case 0x064A: // ي Arabic yeh
    case 0x0649: // ى alef maksura
    case 0x0626: // ئ yeh with hamza
      return 0x06CC; // ی
    case 0x0643: // ك Arabic kaf
      return 0x06A9; // ک
    case 0x0623: // أ
    case 0x0625: // إ
    case 0x0622: // آ
      return 0x0627; // ا
    case 0x0629: // ة teh marbuta
    case 0x06C0: // ۀ heh with yeh above
      return 0x0647; // ه
    case 0x0624: // ؤ
      return 0x0648; // و
  }
  return c;
}

/// Splits a search phrase into folded words.
List<String> searchTerms(String query) => normaliseForSearch(query)
    .split(' ')
    .where((term) => term.isNotEmpty)
    .toList();
