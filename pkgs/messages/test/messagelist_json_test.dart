// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:intl/intl.dart' as old_intl;
import 'package:messages/messages.dart';
import 'package:test/test.dart';

PluralCategory intlPluralRule(num count, String locale) =>
    old_intl.Intl.pluralLogic(
      count,
      zero: PluralCategory.zero,
      one: PluralCategory.one,
      two: PluralCategory.two,
      few: PluralCategory.few,
      many: PluralCategory.many,
      other: PluralCategory.other,
      locale: locale,
    );

void main() {
  test('MessageBundle decodes and formats messages', () {
    final json = jsonEncode([
      1,
      'en_US',
      'testhash',
      'Hello World',
      [
        SelectMessage.type,
        0,
        'Some case',
        {
          'case1': [StringMessage.type, 'Case ', 0],
          'case2': 'Case 2',
          'case3': [
            PluralMessage.type,
            1,
            'other nested',
            [
              2,
              [StringMessage.type, 0, ': ', 1],
              42,
              'the answer',
              'one',
              'one item',
            ],
          ],
        },
      ],
    ]);

    final bundle = MessageBundle.fromJson(
      json,
      expectedHash: 'testhash',
      pluralRule: intlPluralRule,
    );

    expect(bundle.locale, 'en_US');
    expect(bundle.hash, 'testhash');
    expect(bundle.format(0), 'Hello World');
    expect(bundle.format(1, ['case1']), 'Case case1');
    expect(bundle.format(1, ['case2']), 'Case 2');
    expect(bundle.format(1, ['case3', 1]), 'one item');
    expect(bundle.format(1, ['case3', 2]), 'case3: 2');
    expect(bundle.format(1, ['case3', 42]), 'the answer');
    expect(bundle.format(1, ['case3', 5]), 'other nested');
    expect(bundle.format(1, ['case4']), 'Some case');
  });

  test('MessageBundle rejects wrong hash and version', () {
    expect(
      () => MessageBundle.fromJson(
        jsonEncode([1, 'en', 'actual', 'Hi']),
        expectedHash: 'expected',
      ),
      throwsArgumentError,
    );
    expect(
      () => MessageBundle.fromJson(jsonEncode([99, 'en', 'hash', 'Hi'])),
      throwsFormatException,
    );
  });

  test('MessageBundle handles stripped null slots', () {
    final bundle = MessageBundle.fromJson(
      jsonEncode([1, 'en', 'hash', null, 'Kept']),
    );
    expect(bundle.format(1), 'Kept');
    expect(() => bundle.format(0), throwsStateError);
  });

  test('MessageBundle rejects odd-length plural cases', () {
    final bundle = MessageBundle.fromJson(
      jsonEncode([
        1,
        'en',
        'hash',
        [
          PluralMessage.type,
          0,
          'other',
          [1],
        ],
      ]),
    );
    expect(() => bundle.format(0, [1]), throwsFormatException);
  });
}
