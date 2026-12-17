// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

@TestOn('vm')
library;

import 'dart:isolate';

import 'package:intl4x/locale.dart';
import 'package:intl4x/src/number_format/number_format_impl.dart';
import 'package:intl4x/src/number_format/number_format_options.dart';
import 'package:test/test.dart';

void main() {
  group('NumberFormat4X rejects unsupported styles and notations', () {
    final locale = Locale.parse('en-US');

    test('percent style throws UnsupportedError', () {
      expect(
        () => NumberFormatImpl.build(locale, NumberFormatOptions.percent()),
        throwsUnsupportedError,
      );
    });

    test('currency style throws UnsupportedError', () {
      expect(
        () => NumberFormatImpl.build(
          locale,
          NumberFormatOptions.currency(currency: 'USD'),
        ),
        throwsUnsupportedError,
      );
    });

    test('unit style throws UnsupportedError', () {
      expect(
        () => NumberFormatImpl.build(
          locale,
          NumberFormatOptions.unit(unit: Unit.meter),
        ),
        throwsUnsupportedError,
      );
    });

    test('compact notation throws UnsupportedError', () {
      expect(
        () => NumberFormatImpl.build(locale, NumberFormatOptions.compact()),
        throwsUnsupportedError,
      );
    });

    test('scientific notation throws UnsupportedError', () {
      expect(
        () => NumberFormatImpl.build(
          locale,
          NumberFormatOptions.custom(notation: ScientificNotation()),
        ),
        throwsUnsupportedError,
      );
    });

    test('engineering notation throws UnsupportedError', () {
      expect(
        () => NumberFormatImpl.build(
          locale,
          NumberFormatOptions.custom(notation: EngineeringNotation()),
        ),
        throwsUnsupportedError,
      );
    });

    test('custom currency option throws UnsupportedError', () {
      expect(
        () => NumberFormatImpl.build(
          locale,
          NumberFormatOptions.custom(currency: 'USD'),
        ),
        throwsUnsupportedError,
      );
    });
  });

  group('web-only NumberFormat APIs fail to compile on native', () {
    for (final (name, body) in [
      ('NumberFormat.currency', "NumberFormat.currency(currency: 'USD');"),
      ('NumberFormat.percent', 'NumberFormat.percent();'),
      ('NumberFormat.compact', 'NumberFormat.compact();'),
      ('CurrencyStyle', "CurrencyStyle(currency: 'USD');"),
      ('PercentStyle', 'const PercentStyle();'),
      ('UnitStyle', 'const UnitStyle(unit: Unit.meter);'),
      ('CompactNotation', 'CompactNotation();'),
      ('ScientificNotation', 'ScientificNotation();'),
      ('EngineeringNotation', 'EngineeringNotation();'),
    ]) {
      test(name, () async {
        final uri = Uri.dataFromString('''
import 'package:intl4x/number_format.dart';
void main() {
  $body
}
''');
        await expectLater(
          Isolate.spawnUri(uri, [], null),
          throwsA(isA<IsolateSpawnException>()),
        );
      });
    }
  });
}
