// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:intl4x/collation.dart';
import 'package:test/test.dart';

import '../example/docs/collation.dart' as doc_examples;
import 'utils.dart';

void main() {
  testWithFormatting('doc examples', doc_examples.main);

  test('Does not compare in tests', () {
    final unsorted = ['Z', 'a', 'z', 'ä'];
    final collationGerman = Collation(locale: Locale.parse('de-DE'));
    expect(unsorted..sort(collationGerman.compare), orderedEquals(unsorted));
  });

  testWithFormatting('Simple EN', () {
    final list = ['A', 'B', 'C'];
    final collation = Collation(locale: Locale.parse('en-US'));
    expect(list..sort(collation.compare), orderedEquals(list));
  });

  testWithFormatting('Simple DE', () {
    final list = ['Z', 'a', 'z', 'ä'];
    final expected = ['a', 'ä', 'z', 'Z'];
    final collationGerman = Collation(locale: Locale.parse('de-DE'));
    expect(list..sort(collationGerman.compare), orderedEquals(expected));
  });
  testWithFormatting('Numeric', () {
    expect(
      ['0', '1', '10', '2']
        ..sort(Collation(locale: Locale.parse('en-US'), numeric: true).compare),
      orderedEquals(['0', '1', '2', '10']),
    );
  });

  testWithFormatting(
    'Respects locale -u-kn extension when numeric is null',
    () {
      expect(
        ['0', '1', '10', '2']
          ..sort(Collation(locale: Locale.parse('en-US-u-kn')).compare),
        orderedEquals(['0', '1', '2', '10']),
      );
    },
  );

  testWithFormatting('Collation option', () {
    final defaultDe = Collation(locale: Locale.parse('de'));
    final phonebkDe = Collation(
      locale: Locale.parse('de'),
      collation: 'phonebk',
    );
    expect(['ad', 'ä']..sort(defaultDe.compare), orderedEquals(['ä', 'ad']));
    expect(['ad', 'ä']..sort(phonebkDe.compare), orderedEquals(['ad', 'ä']));

    final defaultEs = Collation(locale: Locale.parse('es'));
    final tradEs = Collation(locale: Locale.parse('es'), collation: 'trad');
    expect(['ch', 'cz']..sort(defaultEs.compare), orderedEquals(['ch', 'cz']));
    expect(['ch', 'cz']..sort(tradEs.compare), orderedEquals(['cz', 'ch']));
  });

  testWithFormatting('CaseFirst.localeDependent respects locale default', () {
    final da = Locale.parse('da');
    final defaultDa = Collation(locale: da);
    final localeDependentDa = Collation(
      locale: da,
      caseFirst: CaseFirst.localeDependent,
    );
    final upperDa = Collation(locale: da, caseFirst: CaseFirst.upper);
    final lowerDa = Collation(locale: da, caseFirst: CaseFirst.lower);

    expect(defaultDa.compare('A', 'a'), lessThan(0));
    expect(localeDependentDa.compare('A', 'a'), lessThan(0));
    expect(upperDa.compare('A', 'a'), lessThan(0));
    expect(lowerDa.compare('A', 'a'), greaterThan(0));
  });

  testWithFormatting('Sort order for DE', () {
    final sortCollation = Collation(
      locale: Locale.parse('de'),
      usage: Usage.sort,
    );
    expect(
      ['AE', 'Ä']..sort(sortCollation.compare),
      orderedEquals(['Ä', 'AE']),
    );
  });

  testWithFormatting(
    'Search order for DE',
    () {
      final searchCollation = Collation(
        locale: Locale.parse('de'),
        usage: Usage.search,
      );
      expect(
        ['AE', 'Ä']..sort(searchCollation.compare),
        orderedEquals(['AE', 'Ä']),
      );
    },
    // ICU4X default compiled data excludes `co-search` collation tables.
    tags: ['icu4xUnimplemented'],
  );
}
