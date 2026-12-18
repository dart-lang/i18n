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

  testWithFormatting('doubles with integer values select like integers', () {
    final en = getRules(PluralRules(locale: Locale.parse('en-US')));
    expect(en(1.0), 'one');
    expect(en(2.0), 'other');

    final ru = getRules(PluralRules(locale: Locale.parse('ru-RU')));
    expect(ru(0.0), 'many');
    expect(ru(1.0), 'one');
    expect(ru(2.0), 'few');
    expect(ru(21.0), 'one');

    final pl = getRules(PluralRules(locale: Locale.parse('pl-PL')));
    expect(pl(22.0), 'few');
  });

  testWithFormatting('doubles with fractions use the CLDR fraction rules', () {
    final en = getRules(PluralRules(locale: Locale.parse('en-US')));
    expect(en(1.5), 'other');

    final fr = getRules(PluralRules(locale: Locale.parse('fr-FR')));
    expect(fr(1.5), 'one');
  });

  testWithFormatting('digits change the plural category like formatting', () {
    // 1.00 and 21,00 have visible fraction digits, so they are `other`.
    const twoFractionDigits = Digits.withFractionDigits(minimum: 2, maximum: 2);
    final en = getRules(
      PluralRules(locale: Locale.parse('en-US'), digits: twoFractionDigits),
    );
    expect(en(1), 'other');
    final ru = getRules(
      PluralRules(locale: Locale.parse('ru-RU'), digits: twoFractionDigits),
    );
    expect(ru(21), 'other');

    // 1.4 rounds to 1.
    final enRounded = getRules(
      PluralRules(
        locale: Locale.parse('en-US'),
        digits: const Digits.withFractionDigits(maximum: 0),
      ),
    );
    expect(enRounded(1.4), 'one');
    expect(enRounded(1.6), 'other');

    // 1.2 rounds to a single significant digit.
    final enSignificant = getRules(
      PluralRules(
        locale: Locale.parse('en-US'),
        digits: const Digits.withSignificantDigits(maximum: 1),
      ),
    );
    expect(enSignificant(1.2), 'one');
  });

  testWithFormatting('roundingMode changes the plural category', () {
    final enFloor = getRules(
      PluralRules(
        locale: Locale.parse('en-US'),
        digits: const Digits.withFractionDigits(maximum: 0),
        roundingMode: RoundingMode.floor,
      ),
    );
    expect(enFloor(1.6), 'one');
  });

  testWithFormatting('trailingZeroDisplay changes the plural category', () {
    final en = getRules(
      PluralRules(
        locale: Locale.parse('en-US'),
        digits: const Digits.withFractionDigits(minimum: 2),
        trailingZeroDisplay: TrailingZeroDisplay.stripIfInteger,
      ),
    );
    expect(en(1), 'one');
    expect(en(1.5), 'other');
  });

  testWithFormatting('trims trailing zeros after rounding', () {
    final en = getRules(
      PluralRules(
        locale: Locale.parse('en-US'),
        digits: const Digits.withFractionDigits(minimum: 0, maximum: 2),
      ),
    );
    expect(en(1.0001), 'one');
    expect(en(1.01), 'other');
  });

  testWithFormatting('non-finite doubles select other', () {
    final en = getRules(PluralRules(locale: Locale.parse('en-US')));
    expect(en(double.nan), 'other');
    expect(en(double.infinity), 'other');
    expect(en(double.negativeInfinity), 'other');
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
