// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:checks/checks.dart';
import 'package:intl4x/collation.dart';
import 'package:test/scaffolding.dart';

import '../example/docs/collation.dart' as doc_examples;
import 'utils.dart';

void main() {
  testWithFormatting('doc examples', doc_examples.main);

  test('Does not compare in tests', () {
    final unsorted = ['Z', 'a', 'z', 'ä'];
    final collationGerman = Collation(locale: Locale.parse('de-DE'));
    check(unsorted..sort(collationGerman.compare)).deepEquals(unsorted);
  });

  testWithFormatting('Simple EN', () {
    final list = ['A', 'B', 'C'];
    final collation = Collation(locale: Locale.parse('en-US'));
    check(list..sort(collation.compare)).deepEquals(list);
  });

  testWithFormatting('Simple DE', () {
    final list = ['Z', 'a', 'z', 'ä'];
    final expected = ['a', 'ä', 'z', 'Z'];
    final collationGerman = Collation(locale: Locale.parse('de-DE'));
    check(list..sort(collationGerman.compare)).deepEquals(expected);
  });
  testWithFormatting('Numeric', () {
    check(
      ['0', '1', '10', '2']
        ..sort(Collation(locale: Locale.parse('en-US'), numeric: true).compare),
    ).deepEquals(['0', '1', '2', '10']);
  });

  testWithFormatting(
    'Respects locale -u-kn extension when numeric is null',
    () {
      check(
        ['0', '1', '10', '2']
          ..sort(Collation(locale: Locale.parse('en-US-u-kn')).compare),
      ).deepEquals(['0', '1', '2', '10']);
    },
  );

  testWithFormatting('Search vs. Sort', () {
    final list = ['AE', 'Ä'];

    final searchCollation = Collation(
      locale: Locale.parse('de'),
      usage: Usage.search,
    );
    check(list..sort(searchCollation.compare)).deepEquals(list);

    final sortCollation = Collation(
      locale: Locale.parse('de'),
      usage: Usage.sort,
    );
    check(list..sort(sortCollation.compare))
        .skip(
          'This should pass, see https://github.com/tc39/ecma402/issues/256',
        )
        .deepEquals(list.reversed);
  });
}
