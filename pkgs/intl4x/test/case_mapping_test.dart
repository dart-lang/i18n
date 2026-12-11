// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:checks/checks.dart';
import 'package:intl4x/case_mapping.dart';

import '../example/docs/case_mapping.dart' as doc_examples;
import 'utils.dart';

void main() {
  testWithFormatting('doc examples', doc_examples.main);

  testWithFormatting('test name', () {
    final enUS = Locale.parse('en-US');
    final trTR = Locale.parse('tr-TR');
    final ltLT = Locale.parse('lt-LT');

    check('İstanbul'.toLocaleLowerCase(enUS)).equals('i̇stanbul');
    check('İstanbul'.toLocaleLowerCase(trTR)).equals('istanbul');
    check('ALPHABET'.toLocaleLowerCase(enUS)).equals('alphabet');

    check('\u0130'.toLocaleLowerCase(Locale.parse('tr'))).equals('i');
    check('\u0130'.toLocaleLowerCase(enUS)).not(.it()..equals('i'));

    final locales = [
      'tr',
      'TR',
      'tr-TR',
      'tr-u-co-search',
      'tr-x-turkish',
    ].map(Locale.parse);
    for (final locale in locales) {
      check('\u0130'.toLocaleLowerCase(locale)).equals('i');
    }

    // --- Lithuanian Testing ---
    // Here, 'I' should lowercase to 'i' and 'i' should uppercase to 'I'.
    // The dotless 'i' (U+0131) and dotted 'I' (U+0130) are not typically used
    // in standard Lithuanian orthography in the same way as Turkish.
    // So, we expect standard Unicode casing behavior.

    check('Lietuva'.toLocaleLowerCase(ltLT)).equals('lietuva');
    check('lietuva'.toLocaleUpperCase(ltLT)).equals('LIETUVA');

    // Test a common character that might have locale-specific casing rules
    // in other languages but should be standard in Lithuanian.
    check('Ė'.toLocaleLowerCase(ltLT)).equals('ė'); // Ė (U+0116) to ė (U+0117)
    check('ė'.toLocaleUpperCase(ltLT)).equals('Ė');

    // Ensure that Turkish-specific behavior does NOT apply to Lithuanian
    check('\u0130'.toLocaleLowerCase(ltLT)).equals(
      '\u0130'.toLocaleLowerCase(enUS),
    ); // Dotted I should behave like in English
    check('I'.toLocaleLowerCase(ltLT)).equals('i'); // Regular I to i
    check('i'.toLocaleUpperCase(ltLT)).equals('I'); // Regular i to I
  });
}
