// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.
import 'package:intl4x/plural_rules.dart';
import 'package:test/test.dart';

import '../example/docs/plural_rules.dart' as doc_examples;
import 'utils.dart';

void main() {
  testWithFormatting('doc examples', doc_examples.main);

  testWithFormatting('en-US simple', () {
    final s = getRules(PluralRules(locale: Locale.parse('en-US')));

    expect(s(0), 'other');
    expect(s(1), 'one');
    expect(s(2), 'other');
    expect(s(3), 'other');
  });

  testWithFormatting('ar-EG simple', () {
    final s = getRules(PluralRules(locale: Locale.parse('ar-EG')));

    expect(s(0), 'zero');
    expect(s(1), 'one');
    expect(s(2), 'two');
    expect(s(6), 'few');
    expect(s(18), 'many');
  });

  testWithFormatting('en-US ordinal', () {
    final s = getRules(
      PluralRules(locale: Locale.parse('en-US'), type: PluralType.ordinal),
    );

    expect(s(0), 'other');
    expect(s(1), 'one');
    expect(s(2), 'two');
    expect(s(3), 'few');
    expect(s(4), 'other');
    expect(s(21), 'one');
  });

  testWithFormatting('fallback to other', () {
    final rules = PluralRules(locale: Locale.parse('ar-EG'));

    expect(rules.select(0, other: 'fallback'), 'fallback');
    expect(rules.select(1, other: 'fallback'), 'fallback');
    expect(rules.select(2, other: 'fallback'), 'fallback');
  });

  testWithFormatting(
    'exact matches take precedence over plural categories',
    () {
      final en = PluralRules(locale: Locale.parse('en-US'));
      expect(
        en.select(
          0,
          exact: {0: 'none', 2: 'pair', 42: 'answer'},
          one: 'one',
          other: 'other',
        ),
        'none',
      );
      expect(
        en.select(
          2,
          exact: {0: 'none', 2: 'pair', 42: 'answer'},
          one: 'one',
          other: 'other',
        ),
        'pair',
      );
      expect(
        en.select(
          42,
          exact: {0: 'none', 2: 'pair', 42: 'answer'},
          one: 'one',
          other: 'other',
        ),
        'answer',
      );
      expect(
        en.select(
          1,
          exact: {0: 'none', 2: 'pair', 42: 'answer'},
          one: 'one',
          other: 'other',
        ),
        'one',
      );

      // Russian: 1 matches exact =1 while 21 still matches CLDR category `one`,
      // and 0 matches exact =0 while 5 still matches CLDR category `many`.
      final ru = PluralRules(locale: Locale.parse('ru-RU'));
      String selectRu(num n) => ru.select(
        n,
        exact: {0: 'exact0', 1: 'exact1'},
        one: 'cat_one',
        few: 'cat_few',
        many: 'cat_many',
        other: 'cat_other',
      );
      expect(selectRu(0), 'exact0');
      expect(selectRu(1), 'exact1');
      expect(selectRu(21), 'cat_one');
      expect(selectRu(2), 'cat_few');
      expect(selectRu(5), 'cat_many');
    },
  );

  testWithFormatting('exact matches handle doubles and nullable values', () {
    final en = PluralRules(locale: Locale.parse('en-US'));
    expect(en.select(0.0, exact: {0: 'zero'}, other: 'other'), 'zero');
    expect(en.select(-0.0, exact: {0: 'zero'}, other: 'other'), 'zero');
    expect(
      en.select(1.5, exact: {0: 'zero', 1.5: 'one_half'}, other: 'other'),
      'one_half',
    );
    expect(
      en.select(2.5, exact: {0: 'zero', 1.5: 'one_half'}, other: 'other'),
      'other',
    );
    expect(en.select<String?>(0, exact: {0: null}, other: 'other'), isNull);
  });

  test('exact matches work under default isInTest stubbing', () {
    final en = PluralRules(locale: Locale.parse('en-US'));
    expect(
      en.select(0, exact: {0: 'no items'}, one: '1 item', other: 'items'),
      'no items',
    );
    expect(
      en.select(1, exact: {0: 'no items'}, one: '1 item', other: 'items'),
      'items',
    );
  });
}

String Function(num n) getRules(PluralRules rules) =>
    (num n) => rules.select(
      n,
      zero: 'zero',
      one: 'one',
      two: 'two',
      few: 'few',
      many: 'many',
      other: 'other',
    );
