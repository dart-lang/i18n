// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.
import 'package:checks/checks.dart';
import 'package:intl4x/plural_rules.dart';
import 'package:test/scaffolding.dart';

import '../example/docs/plural_rules.dart' as doc_examples;
import 'utils.dart';

void main() {
  testWithFormatting('doc examples', doc_examples.main);

  testWithFormatting('en-US simple', () {
    final s = getRules(PluralRules(locale: Locale.parse('en-US')));

    check(s(0)).equals('other');
    check(s(1)).equals('one');
    check(s(2)).equals('other');
    check(s(3)).equals('other');
  });

  testWithFormatting('ar-EG simple', () {
    final s = getRules(PluralRules(locale: Locale.parse('ar-EG')));

    check(s(0)).equals('zero');
    check(s(1)).equals('one');
    check(s(2)).equals('two');
    check(s(6)).equals('few');
    check(s(18)).equals('many');
  });

  testWithFormatting('en-US ordinal', () {
    final s = getRules(
      PluralRules(locale: Locale.parse('en-US'), type: PluralType.ordinal),
    );

    check(s(0)).equals('other');
    check(s(1)).equals('one');
    check(s(2)).equals('two');
    check(s(3)).equals('few');
    check(s(4)).equals('other');
    check(s(21)).equals('one');
  });

  testWithFormatting('fallback to other', () {
    final rules = PluralRules(locale: Locale.parse('ar-EG'));

    check(rules.select(0, other: 'fallback')).equals('fallback');
    check(rules.select(1, other: 'fallback')).equals('fallback');
    check(rules.select(2, other: 'fallback')).equals('fallback');
  });

  testWithFormatting('exact overrides CLDR categories', () {
    final en = PluralRules(locale: Locale.parse('en-US'));
    check(en.select(0, exact: {0: 'no items'}, one: '1 item', other: 'items'))
        .equals('no items');
    check(en.select(1, exact: {0: 'no items'}, one: '1 item', other: 'items'))
        .equals('1 item');
    check(en.select(2, exact: {0: 'no items'}, one: '1 item', other: 'items'))
        .equals('items');

    // French maps 0 to CLDR `one`; exact =0 still takes precedence.
    final fr = PluralRules(locale: Locale.parse('fr'));
    check(fr.select(0, exact: {0: 'aucun'}, one: 'un', other: 'plusieurs'))
        .equals('aucun');
    check(fr.select(1, exact: {0: 'aucun'}, one: 'un', other: 'plusieurs'))
        .equals('un');

    // Latvian maps 0, 10, 20 to CLDR `zero`; exact =0 overrides only 0.
    final lv = PluralRules(locale: Locale.parse('lv'));
    check(
      lv.select(0, exact: {0: 'exact zero'}, zero: 'cldr zero', other: 'other'),
    ).equals('exact zero');
    check(
      lv.select(
        10,
        exact: {0: 'exact zero'},
        zero: 'cldr zero',
        other: 'other',
      ),
    ).equals('cldr zero');

    // Russian maps 1 and 21 to CLDR `one`; exact =1 overrides only 1.
    final ru = PluralRules(locale: Locale.parse('ru'));
    check(
      ru.select(1, exact: {1: 'exact one'}, one: 'cldr one', other: 'other'),
    ).equals('exact one');
    check(
      ru.select(21, exact: {1: 'exact one'}, one: 'cldr one', other: 'other'),
    ).equals('cldr one');
  });

  testWithFormatting('exact matches arbitrary numbers, doubles, and nulls', () {
    final en = PluralRules(locale: Locale.parse('en-US'));
    check(
      en.select(
        42,
        exact: {42: 'answer', -1: 'negative', 1.5: 'half'},
        other: 'other',
      ),
    ).equals('answer');
    check(
      en.select(
        -1,
        exact: {42: 'answer', -1: 'negative', 1.5: 'half'},
        other: 'other',
      ),
    ).equals('negative');
    check(
      en.select(
        1.5,
        exact: {42: 'answer', -1: 'negative', 1.5: 'half'},
        other: 'other',
      ),
    ).equals('half');
    check(en.select(0.0, exact: {0: 'zero'}, other: 'other')).equals('zero');
    check(en.select<String?>(0, exact: {0: null}, other: 'other')).isNull;
    check(en.select<String?>(1, exact: {0: null}, other: 'other'))
        .equals('other');
  });

  testWithFormatting('exact works with ordinal plural rules', () {
    final enOrdinal = PluralRules(
      locale: Locale.parse('en-US'),
      type: PluralType.ordinal,
    );
    check(
      enOrdinal.select(
        1,
        exact: {1: 'first'},
        one: 'st',
        two: 'nd',
        few: 'rd',
        other: 'th',
      ),
    ).equals('first');
    check(
      enOrdinal.select(
        21,
        exact: {1: 'first'},
        one: 'st',
        two: 'nd',
        few: 'rd',
        other: 'th',
      ),
    ).equals('st');
  });

  test('isInTest returns other even when exact matches', () {
    final en = PluralRules(locale: Locale.parse('en-US'));
    check(en.select(0, exact: {0: 'no items'}, other: 'other')).equals('other');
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
