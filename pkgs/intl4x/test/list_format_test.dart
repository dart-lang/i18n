// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:checks/checks.dart';
import 'package:intl4x/list_format.dart';
import 'package:test/scaffolding.dart';

import '../example/docs/list_format.dart' as doc_examples;
import 'utils.dart';

void main() {
  testWithFormatting('doc examples', doc_examples.main);

  final list = ['A', 'B', 'C'];
  final enUS = Locale.parse('en-US');
  group('List style options', () {
    testWithFormatting('long', () {
      final listFormat = ListFormat(locale: enUS, style: ListStyle.long);
      check(listFormat.format(list)).equals('A, B, and C');
    });
    testWithFormatting('short', () {
      final listFormat = ListFormat(locale: enUS, style: ListStyle.short);
      check(listFormat.format(list)).equals('A, B, & C');
    });
    testWithFormatting('narrow', () {
      final listFormat = ListFormat(locale: enUS, style: ListStyle.narrow);
      check(listFormat.format(list)).equals('A, B, C');
    });
  });

  group('List type options', () {
    testWithFormatting('long', () {
      final listFormat = ListFormat(locale: enUS, type: ListType.and);
      check(listFormat.format(list)).equals('A, B, and C');
    });
    testWithFormatting('short', () {
      final listFormat = ListFormat(locale: enUS, type: ListType.or);
      check(listFormat.format(list)).equals('A, B, or C');
    });
    testWithFormatting('narrow', () {
      final listFormat = ListFormat(locale: enUS, type: ListType.unit);
      check(listFormat.format(list)).equals('A, B, C');
    });
  });

  group('List style and type combinations', () {
    testWithFormatting('long', () {
      final formatter = ListFormat(
        locale: enUS,
        style: ListStyle.narrow,
        type: ListType.and,
      );
      check(formatter.format(list)).equals('A, B, C');
    });
    testWithFormatting('short', () {
      final formatter = ListFormat(
        locale: enUS,
        style: ListStyle.short,
        type: ListType.unit,
      );
      check(formatter.format(list)).equals('A, B, C');
    });
  });

  testWithFormatting('extension', () {
    check(list.joinAnd(locale: enUS)).equals('A, B, and C');
    check(list.joinOr(locale: enUS)).equals('A, B, or C');
    check(list.joinUnit(locale: enUS)).equals('A, B, C');
  });
}
