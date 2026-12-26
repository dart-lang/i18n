// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:collection/collection.dart';
import 'package:intl4x/number_format.dart';
import 'package:test/test.dart';

import '../example/docs/number_format.dart' as doc_examples;
import 'utils.dart';

void main() {
  testWithFormatting('doc examples', doc_examples.main);

  group('grouping', () {
    testWithFormatting('always', () {
      final numberFormatOptions = NumberFormat(
        locale: Locale.parse('en-US'),
        useGrouping: Grouping.always,
      );
      expect(numberFormatOptions.format(1000), '1,000');
      expect(numberFormatOptions.format(10000), '10,000');
    });

    testWithFormatting('never', () {
      final numberFormatOptions = NumberFormat(
        locale: Locale.parse('en-US'),
        useGrouping: Grouping.never,
      );
      expect(numberFormatOptions.format(1000), '1000');
      expect(numberFormatOptions.format(10000), '10000');
    });

    testWithFormatting('auto', () {
      final numberFormatOptions = NumberFormat(
        locale: Locale.parse('en-US'),
        useGrouping: Grouping.auto,
      );
      expect(numberFormatOptions.format(1000), '1,000');
      expect(numberFormatOptions.format(10000), '10,000');
    });

    testWithFormatting('min2', () {
      final numberFormatOptions = NumberFormat(
        locale: Locale.parse('en-US'),
        useGrouping: Grouping.min2,
      );
      expect(numberFormatOptions.format(1000), '1000');
      expect(numberFormatOptions.format(10000), '10,000');
    });
  });

  group('numberingSystem', () {
    testWithFormatting('overrides default locale numbering system', () {
      expect(
        NumberFormat(
          locale: Locale.parse('bn-BD'),
          numberingSystem: NumberingSystem.latin,
        ).format(1234),
        '1,234',
      );
      expect(
        NumberFormat(
          locale: Locale.parse('en-US'),
          numberingSystem: NumberingSystem.arabic,
          useGrouping: Grouping.never,
        ).format(1234),
        '١٢٣٤',
      );
    });
  });

  group('signDisplay', () {
    // Expectations match ECMA-402 (`Intl.NumberFormat`): the sign display is
    // evaluated on the *rounded* value, so -0.4 rounded to 0 fraction digits
    // is negative zero.
    String format(Object number, SignDisplay signDisplay) => NumberFormat(
      locale: Locale.parse('en-US'),
      signDisplay: signDisplay,
      digits: const Digits.withFractionDigits(maximum: 0),
    ).format(number);

    testWithFormatting('auto', () {
      expect(format(-0.4, SignDisplay.auto), '-0');
      expect(format(0.4, SignDisplay.auto), '0');
      expect(format(-1.5, SignDisplay.auto), '-2');
    });

    testWithFormatting('always', () {
      expect(format(-0.4, SignDisplay.always), '-0');
      expect(format(0.4, SignDisplay.always), '+0');
      expect(format(3, SignDisplay.always), '+3');
    });

    testWithFormatting('exceptZero', () {
      expect(format(-0.4, SignDisplay.exceptZero), '0');
      expect(format(0.4, SignDisplay.exceptZero), '0');
      expect(format(3, SignDisplay.exceptZero), '+3');
      expect(format(-1.5, SignDisplay.exceptZero), '-2');
    });

    testWithFormatting('negative', () {
      expect(format(-0.4, SignDisplay.negative), '0');
      expect(format(-0.0, SignDisplay.negative), '0');
      expect(format(-1.5, SignDisplay.negative), '-2');
    });

    testWithFormatting('never', () {
      expect(format(-0.4, SignDisplay.never), '0');
      expect(format(-1.5, SignDisplay.never), '2');
    });
  });

  group('digits', () {
    testWithFormatting('fractionDigits', () {
      String formatter(Object number) => NumberFormat(
        locale: Locale.parse('en-US'),
        minimumIntegerDigits: 5,
        useGrouping: Grouping.never,
      ).format(number);
      expect(formatter(540), '00540');
    });

    testWithFormatting('fractionDigits', () {
      String formatter(Object number) => NumberFormat(
        locale: Locale.parse('en-US'),
        digits: const Digits.withSignificantDigits(maximum: 1),
        useGrouping: Grouping.never,
      ).format(number);
      expect(formatter(540), '500');
    });

    testWithFormatting('significantDigits', () {
      final numberFormatOptions = NumberFormat(
        locale: Locale.parse('en-US'),
        digits: const Digits.withSignificantDigits(minimum: 1, maximum: 3),
      );

      expect(numberFormatOptions.format(3), '3');
      expect(numberFormatOptions.format(3.1), '3.1');
      expect(numberFormatOptions.format(3.12), '3.12');
      expect(numberFormatOptions.format(3.123), '3.12');
    });

    testWithFormatting('fractionDigits min', () {
      String formatter(Object number) => NumberFormat(
        locale: Locale.parse('en-US'),
        minimumIntegerDigits: 3,
        digits: const Digits.withFractionDigits(minimum: 4),
      ).format(number);
      expect(formatter(4.33), '004.3300');
    });

    testWithFormatting('fractionDigits max', () {
      String formatter(Object number) => NumberFormat(
        locale: Locale.parse('en-US'),
        minimumIntegerDigits: 3,
        digits: const Digits.withFractionDigits(maximum: 1),
      ).format(number);
      expect(formatter(4.33), '004.3');
    });

    testWithFormatting('fractionDigits min < max', () {
      String formatter(Object number) => NumberFormat(
        locale: Locale.parse('en-US'),
        minimumIntegerDigits: 3,
        digits: const Digits.withFractionDigits(minimum: 4, maximum: 6),
      ).format(number);
      expect(formatter(4.33), '004.3300');
    });
  });

  testWithFormatting('RoundingMode', () {
    for (final roundingMode in RoundingMode.values) {
      final expectation = switch (roundingMode) {
        RoundingMode.ceil => [2.3, 2.3, 2.3, -2.2, -2.2, -2.2],
        RoundingMode.floor => [2.2, 2.2, 2.2, -2.3, -2.3, -2.3],
        RoundingMode.expand => [2.3, 2.3, 2.3, -2.3, -2.3, -2.3],
        RoundingMode.trunc => [2.2, 2.2, 2.2, -2.2, -2.2, -2.2],
        RoundingMode.halfCeil => [2.2, 2.3, 2.3, -2.2, -2.2, -2.3],
        RoundingMode.halfFloor => [2.2, 2.2, 2.3, -2.2, -2.3, -2.3],
        RoundingMode.halfExpand => [2.2, 2.3, 2.3, -2.2, -2.3, -2.3],
        RoundingMode.halfTrunc => [2.2, 2.2, 2.3, -2.2, -2.2, -2.3],
        RoundingMode.halfEven => [2.2, 2.2, 2.3, -2.2, -2.2, -2.3],
      }.map((e) => e.toString()).toList();
      String formatter(Object number) => NumberFormat(
        locale: Locale.parse('en-US'),
        roundingMode: roundingMode,
        digits: const Digits.withSignificantDigits(maximum: 2),
      ).format(number);
      final inputs = [2.23, 2.25, 2.28, -2.23, -2.25, -2.28];
      for (final pairs in IterableZip([inputs, expectation])) {
        final input = pairs[0];
        final expectiation = pairs[1];
        expect(
          formatter(input),
          expectiation,
          reason: 'In rounding mode ${roundingMode.name}',
        );
      }
    }
  });
  group('RoundingPriority', () {
    String formatter(Object number, Digits digits) => NumberFormat(
      locale: Locale.parse('en-US'),
      digits: digits,
    ).format(number);
    testWithFormatting('lessPrecision', () {
      expect(
        formatter(
          1.23456,
          const Digits.withSignificantAndFractionDigits(
            roundingPriority: RoundingPriority.lessPrecision,
            maximumSignificantDigits: 3,
            maximumFractionDigits: 3,
          ),
        ),
        '1.23',
      );
    });

    testWithFormatting('morePrecision', () {
      expect(
        formatter(
          1.23456,
          const Digits.withSignificantAndFractionDigits(
            roundingPriority: RoundingPriority.morePrecision,
            maximumSignificantDigits: 3,
            maximumFractionDigits: 3,
          ),
        ),
        '1.235',
      );
    });
  });

  group('Some manual tests', () {
    testWithFormatting(
      'doc examples web only',
      () => doc_examples.main(webOnly: true),
    );

    testWithFormatting('percent', () {
      expect(
        NumberFormat.percent(locale: Locale.parse('en-US')).format(4.33),
        '433%',
      );
    });

    testWithFormatting('percent with digits', () {
      expect(
        NumberFormat.percent(
          locale: Locale.parse('en-US'),
          digits: const Digits.withFractionDigits(maximum: 1),
        ).format(0.045),
        '4.5%',
      );
      expect(
        NumberFormat.percent(
          locale: Locale.parse('en-US'),
          digits: const Digits.withFractionDigits(minimum: 2),
        ).format(0.5),
        '50.00%',
      );
      expect(
        NumberFormat.percent(
          locale: Locale.parse('en-US'),
          digits: const Digits.withSignificantDigits(maximum: 2),
        ).format(0.01234),
        '1.2%',
      );
    });

    testWithFormatting('compact', () {
      expect(
        NumberFormat.compact(locale: Locale.parse('en-US')).format(4.33),
        '4.3',
      );
    });

    testWithFormatting('currency with only maximum fraction digits', () {
      expect(
        NumberFormat.currency(
          locale: Locale.parse('en-US'),
          currency: 'USD',
          digits: const Digits.withFractionDigits(maximum: 0),
        ).format(1.5),
        r'$2',
      );
      expect(
        NumberFormat.currency(
          locale: Locale.parse('en-US'),
          currency: 'USD',
          digits: const Digits.withFractionDigits(maximum: 1),
        ).format(1.25),
        r'$1.3',
      );
      expect(
        NumberFormat.currency(
          locale: Locale.parse('en-US'),
          currency: 'JPY',
          digits: const Digits.withFractionDigits(maximum: 3),
        ).format(100),
        '¥100',
      );
      expect(
        NumberFormat.currency(
          locale: Locale.parse('en-US'),
          currency: 'KWD',
          digits: const Digits.withFractionDigits(maximum: 4),
        ).format(100.25),
        matches(r'^KWD\s100\.250$'),
      );
    });
  }, tags: ['icu4xUnimplemented']);

  group('roundingIncrement', () {
    const expected = {
      1: '12.35',
      2: '12.34',
      5: '12.35',
      10: '12.30',
      20: '12.40',
      25: '12.25',
      50: '12.50',
      100: '12.00',
      200: '12.00',
      250: '12.50',
      500: '10.00',
      1000: '10.00',
      2000: '20.00',
      2500: '0.00',
      5000: '0.00',
    };

    testWithFormatting('all ECMA-402 rounding increments', () {
      for (final MapEntry(key: increment, value: formatted)
          in expected.entries) {
        final nf = NumberFormat(
          locale: Locale.parse('en-US'),
          digits: Digits.withFractionDigits(
            minimum: 2,
            maximum: 2,
            roundingIncrement: increment,
          ),
        );
        expect(nf.format(12.345), formatted, reason: 'increment=$increment');
      }
      expect(
        NumberFormat(
          locale: Locale.parse('en-US'),
          digits: const Digits.withFractionDigits(
            minimum: 0,
            maximum: 0,
            roundingIncrement: 5,
          ),
        ).format(12),
        '10',
      );
    });
  });

  group('non-finite doubles', () {
    testWithFormatting('NaN, Infinity, and -Infinity with SignDisplay', () {
      final en = Locale.parse('en-US');
      expect(NumberFormat(locale: en).format(double.nan), 'NaN');
      expect(NumberFormat(locale: en).format(double.infinity), '∞');
      expect(NumberFormat(locale: en).format(double.negativeInfinity), '-∞');

      final always = NumberFormat(locale: en, signDisplay: SignDisplay.always);
      expect(always.format(double.nan), '+NaN');
      expect(always.format(double.infinity), '+∞');
      expect(always.format(double.negativeInfinity), '-∞');

      final never = NumberFormat(locale: en, signDisplay: SignDisplay.never);
      expect(never.format(double.nan), 'NaN');
      expect(never.format(double.infinity), '∞');
      expect(never.format(double.negativeInfinity), '∞');

      final exceptZero = NumberFormat(
        locale: en,
        signDisplay: SignDisplay.exceptZero,
      );
      expect(exceptZero.format(double.nan), 'NaN');
      expect(exceptZero.format(double.infinity), '+∞');
      expect(exceptZero.format(double.negativeInfinity), '-∞');
    });
  });

  group('Digits and FractionDigits asserts', () {
    test('rejects out-of-range FractionDigits maximum', () {
      expect(() => FractionDigits(maximum: -1), throwsA(isA<AssertionError>()));
      expect(() => FractionDigits(maximum: 21), throwsA(isA<AssertionError>()));
    });

    test('rejects roundingIncrement > 1 without equal min and max', () {
      expect(
        () => Digits.withFractionDigits(roundingIncrement: 5),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => Digits.withFractionDigits(
          minimum: 1,
          maximum: 2,
          roundingIncrement: 5,
        ),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => Digits.withFractionDigits(maximum: 2, roundingIncrement: 5),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => const Digits.withFractionDigits(
          minimum: 2,
          maximum: 2,
          roundingIncrement: 5,
        ),
        returnsNormally,
      );
      expect(
        () => const Digits.withFractionDigits(roundingIncrement: 1),
        returnsNormally,
      );
    });
  });
}
