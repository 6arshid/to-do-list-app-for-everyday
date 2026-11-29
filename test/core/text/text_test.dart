import 'package:everyday_todo/core/l10n/bidi.dart';
import 'package:everyday_todo/core/l10n/digits.dart';
import 'package:everyday_todo/core/text/normalise.dart';
import 'package:everyday_todo/core/text/positions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('search normalisation', () {
    test('folds case and whitespace', () {
      expect(normaliseForSearch('  Buy   MILK '), 'buy milk');
      expect(normaliseForSearch('Ærø Tandlæge'), 'ærø tandlæge');
    });

    test('Persian and Arabic letter variants compare equal', () {
      expect(normaliseForSearch('كتاب'), normaliseForSearch('کتاب'));
      expect(normaliseForSearch('علي'), normaliseForSearch('علی'));
      expect(normaliseForSearch('مسئله'), normaliseForSearch('مسیله'));
    });

    test('zero-width non-joiners do not matter', () {
      expect(normaliseForSearch('پس‌فردا'), normaliseForSearch('پسفردا'));
      expect(normaliseForSearch('می‌شود'), 'میشود');
    });

    test('digit script does not matter', () {
      expect(normaliseForSearch('اتاق ۱۴'), normaliseForSearch('اتاق 14'));
      expect(normaliseForSearch('٣ كتاب'), normaliseForSearch('3 کتاب'));
    });

    test('diacritics and tatweel are dropped', () {
      expect(normaliseForSearch('مُحَمَّد'), 'محمد');
      expect(normaliseForSearch('ســـلام'), 'سلام');
    });

    test('search terms', () {
      expect(searchTerms('  Milk  ۲ '), ['milk', '2']);
      expect(searchTerms(''), isEmpty);
    });
  });

  group('digits', () {
    test('to Persian and back', () {
      expect(Digits.toPersian('14:30, 2026'), '۱۴:۳۰, ۲۰۲۶');
      expect(Digits.toLatin('۱۴۰۵/۱۰/۱۵'), '1405/10/15');
      expect(Digits.toLatin('٠١٢٣٤٥٦٧٨٩'), '0123456789');
      expect(Digits.toPersian('no digits'), 'no digits');
    });
  });

  group('first strong direction', () {
    test('follows the first letter, skipping digits and punctuation', () {
      expect(firstStrongDirection('Buy milk'), TextFlow.ltr);
      expect(firstStrongDirection('خرید نان'), TextFlow.rtl);
      expect(firstStrongDirection('3 نان'), TextFlow.rtl);
      expect(firstStrongDirection('"Hello" سلام'), TextFlow.ltr);
      expect(firstStrongDirection('12:30 ...'), isNull);
      expect(firstStrongDirection(''), isNull);
    });
  });

  group('fractional positions', () {
    test('between neighbours', () {
      expect(Positions.between(null, null), Positions.step);
      expect(Positions.between(10, null), 10 + Positions.step);
      expect(Positions.between(null, 10), 10 - Positions.step);
      expect(Positions.between(10, 20), 15);
    });

    test('repeated halving stays ordered until the gap is exhausted', () {
      const lo = 0.0;
      var hi = 1.0;
      var steps = 0;
      while (!Positions.exhausted(lo, hi)) {
        final mid = Positions.between(lo, hi);
        expect(mid, greaterThan(lo));
        expect(mid, lessThan(hi));
        hi = mid;
        steps++;
      }
      expect(steps, greaterThan(15));
    });

    test('spread renumbers evenly', () {
      expect(Positions.spread(3),
          [Positions.step, 2 * Positions.step, 3 * Positions.step]);
      expect(Positions.after(null), Positions.step);
      expect(Positions.after(5), 5 + Positions.step);
    });
  });
}
