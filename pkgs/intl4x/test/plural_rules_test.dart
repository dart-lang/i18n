// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.
import 'package:checks/checks.dart';
import 'package:intl4x/plural_rules.dart';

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
