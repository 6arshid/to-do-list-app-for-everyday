import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _load(String locale) =>
    json.decode(File('lib/core/l10n/arb/app_$locale.arb').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> arb) =>
    arb.keys.where((key) => !key.startsWith('@')).toSet();

final _placeholder = RegExp(r'\{(\w+)');

Set<String> _placeholders(String message) =>
    _placeholder.allMatches(message).map((m) => m.group(1)!).toSet();

void main() {
  final en = _load('en');
  final fa = _load('fa');
  final da = _load('da');

  test('every language has exactly the same keys', () {
    final keys = _keys(en);
    expect(_keys(fa).difference(keys), isEmpty, reason: 'extra keys in fa');
    expect(keys.difference(_keys(fa)), isEmpty, reason: 'missing in fa');
    expect(_keys(da).difference(keys), isEmpty, reason: 'extra keys in da');
    expect(keys.difference(_keys(da)), isEmpty, reason: 'missing in da');
  });

  test('every English string has a description for translators', () {
    for (final key in _keys(en)) {
      final meta = en['@$key'] as Map<String, dynamic>?;
      expect(meta?['description'], isA<String>(), reason: key);
      expect((meta!['description'] as String).trim(), isNotEmpty, reason: key);
    }
  });

  test('translations keep the placeholders of the English string', () {
    for (final key in _keys(en)) {
      final declared =
          ((en['@$key'] as Map<String, dynamic>)['placeholders'] as Map?)
                  ?.keys
                  .cast<String>()
                  .toSet() ??
              <String>{};
      for (final MapEntry(key: locale, value: arb) in {'fa': fa, 'da': da}.entries) {
        final used = _placeholders(arb[key] as String);
        expect(used.containsAll(declared), isTrue,
            reason: '$locale.$key should use $declared, uses $used');
      }
    }
  });

  test('no string is empty and none shouts', () {
    for (final arb in [en, fa, da]) {
      for (final key in _keys(arb)) {
        final value = arb[key] as String;
        expect(value.trim(), isNotEmpty, reason: key);
        expect(value.contains('!'), isFalse,
            reason: '$key: the voice has no exclamation marks');
      }
    }
  });

  test('Persian uses Persian letter forms and punctuation', () {
    for (final key in _keys(fa)) {
      final value = fa[key] as String;
      expect(value.contains('ي'), isFalse, reason: '$key has Arabic yeh');
      expect(value.contains('ك'), isFalse, reason: '$key has Arabic kaf');
      // A Latin comma or question mark next to Persian text is a typo.
      expect(RegExp(r'[؀-ۿ][,?;]').hasMatch(value), isFalse,
          reason: '$key uses Latin punctuation after Persian text');
    }
  });
}
