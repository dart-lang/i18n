// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:intl/message_lookup_by_library.dart';
import 'package:test/test.dart';

enum _TestChoice { alpha, beta, gamma }

void main() {
  test('evaluates null, String, int, empty list, and simple interpolation', () {
    expect(MessageLookupByLibrary.evaluateJsonTemplate(null, const []), isNull);
    expect(
      MessageLookupByLibrary.evaluateJsonTemplate('plain', const []),
      equals('plain'),
    );
    expect(
      MessageLookupByLibrary.evaluateJsonTemplate(0, const ['hello']),
      equals('hello'),
    );
    expect(
      MessageLookupByLibrary.evaluateJsonTemplate(1, const ['a', 42]),
      equals('42'),
    );
    expect(
      MessageLookupByLibrary.evaluateJsonTemplate(const <Object?>[], const []),
      equals(''),
    );
    expect(
      MessageLookupByLibrary.evaluateJsonTemplate(
        const ['Hello ', 0, ', count=', 1],
        const ['world', 3],
      ),
      equals('Hello world, count=3'),
    );
  });

  test('evaluates Intl.plural templates', () {
    final template = <Object?>[
      'Intl.plural',
      0,
      'none',
      [0, ' item'],
      'two items',
      null,
      null,
      [0, ' items'],
    ];

    expect(
      MessageLookupByLibrary.evaluateJsonTemplate(template, const [0]),
      equals('none'),
    );
    expect(
      MessageLookupByLibrary.evaluateJsonTemplate(template, const [1]),
      equals('1 item'),
    );
    expect(
      MessageLookupByLibrary.evaluateJsonTemplate(template, const [2]),
      equals('two items'),
    );
    expect(
      MessageLookupByLibrary.evaluateJsonTemplate(template, const [5]),
      equals('5 items'),
    );
  });

  test('evaluates Intl.gender templates', () {
    final template = <Object?>[
      'Intl.gender',
      0,
      [1, ' wrote her message'],
      [1, ' wrote his message'],
      [1, ' wrote their message'],
    ];

    expect(
      MessageLookupByLibrary.evaluateJsonTemplate(template, const [
        'female',
        'Alice',
      ]),
      equals('Alice wrote her message'),
    );
    expect(
      MessageLookupByLibrary.evaluateJsonTemplate(template, const [
        'male',
        'Bob',
      ]),
      equals('Bob wrote his message'),
    );
    expect(
      MessageLookupByLibrary.evaluateJsonTemplate(template, const [
        'other',
        'Sam',
      ]),
      equals('Sam wrote their message'),
    );
  });

  test('evaluates Intl.select templates with strings, enums, and bools', () {
    final choiceTemplate = <Object?>[
      'Intl.select',
      0,
      <Object, Object?>{
        'alpha': 'Selected alpha',
        'beta': ['Hello ', 1, '!'],
        'argOnly': 1,
        'other': 'Fallback',
      },
    ];
    final boolTemplate = <Object?>[
      'Intl.select',
      0,
      <Object, Object?>{
        'true': 'Enabled',
        'false': 'Disabled',
        'other': 'Unknown',
      },
    ];

    expect(
      MessageLookupByLibrary.evaluateJsonTemplate(choiceTemplate, const [
        'alpha',
        'World',
      ]),
      equals('Selected alpha'),
    );
    expect(
      MessageLookupByLibrary.evaluateJsonTemplate(choiceTemplate, const [
        'beta',
        'World',
      ]),
      equals('Hello World!'),
    );
    expect(
      MessageLookupByLibrary.evaluateJsonTemplate(choiceTemplate, const [
        'argOnly',
        'JustArg',
      ]),
      equals('JustArg'),
    );
    expect(
      MessageLookupByLibrary.evaluateJsonTemplate(choiceTemplate, const [
        'unmatched',
        'World',
      ]),
      equals('Fallback'),
    );
    expect(
      MessageLookupByLibrary.evaluateJsonTemplate(choiceTemplate, const [
        _TestChoice.alpha,
        'World',
      ]),
      equals('Selected alpha'),
    );
    expect(
      MessageLookupByLibrary.evaluateJsonTemplate(choiceTemplate, const [
        _TestChoice.beta,
        'World',
      ]),
      equals('Hello World!'),
    );
    expect(
      MessageLookupByLibrary.evaluateJsonTemplate(choiceTemplate, const [
        _TestChoice.gamma,
        'World',
      ]),
      equals('Fallback'),
    );
    expect(
      MessageLookupByLibrary.evaluateJsonTemplate(boolTemplate, const [true]),
      equals('Enabled'),
    );
    expect(
      MessageLookupByLibrary.evaluateJsonTemplate(boolTemplate, const [false]),
      equals('Disabled'),
    );
  });

  test(
    'evaluates nested submessages and submessages inside composite lists',
    () {
      final nestedTemplate = <Object?>[
        'Intl.select',
        0,
        <Object, Object?>{
          'USD': [
            'Intl.plural',
            1,
            null,
            [1, ' dollar'],
            null,
            null,
            null,
            [1, ' dollars'],
          ],
          'other': [
            'Intl.select',
            2,
            <Object, Object?>{
              'short': [1, ' ', 0],
              'other': ['Amount: ', 1, ' ', 0],
            },
          ],
        },
      ];
      final compositeWithNested = <Object?>[
        'Status: ',
        [
          'Intl.select',
          0,
          <Object, Object?>{'ok': 'Good', 'other': 'Bad'},
        ],
        ' (',
        1,
        ')',
      ];

      expect(
        MessageLookupByLibrary.evaluateJsonTemplate(nestedTemplate, const [
          'USD',
          1,
          'short',
        ]),
        equals('1 dollar'),
      );
      expect(
        MessageLookupByLibrary.evaluateJsonTemplate(nestedTemplate, const [
          'USD',
          5,
          'short',
        ]),
        equals('5 dollars'),
      );
      expect(
        MessageLookupByLibrary.evaluateJsonTemplate(nestedTemplate, const [
          'EUR',
          3,
          'long',
        ]),
        equals('Amount: 3 EUR'),
      );
      expect(
        MessageLookupByLibrary.evaluateJsonTemplate(compositeWithNested, const [
          'ok',
          200,
        ]),
        equals('Status: Good (200)'),
      );
      expect(
        MessageLookupByLibrary.evaluateJsonTemplate(compositeWithNested, const [
          'fail',
          500,
        ]),
        equals('Status: Bad (500)'),
      );
    },
  );
}
