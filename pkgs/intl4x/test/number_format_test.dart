// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:checks/checks.dart';
import 'package:intl4x/number_format.dart';
import 'package:test/scaffolding.dart';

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
      check(numberFormatOptions.format(1000)).equals('1,000');
      check(numberFormatOptions.format(10000)).equals('10,000');
    });

    testWithFormatting('never', () {
      final numberFormatOptions = NumberFormat(
        locale: Locale.parse('en-US'),
        useGrouping: Grouping.never,
      );
      check(numberFormatOptions.format(1000)).equals('1000');
      check(numberFormatOptions.format(10000)).equals('10000');
    });

    testWithFormatting('auto', () {
      final numberFormatOptions = NumberFormat(
        locale: Locale.parse('en-US'),
        useGrouping: Grouping.auto,
      );
      check(numberFormatOptions.format(1000)).equals('1,000');
      check(numberFormatOptions.format(10000)).equals('10,000');
    });

    testWithFormatting('min2', () {
      final numberFormatOptions = NumberFormat(
        locale: Locale.parse('en-US'),
        useGrouping: Grouping.min2,
      );
      check(numberFormatOptions.format(1000)).equals('1000');
      check(numberFormatOptions.format(10000)).equals('10,000');
    });
  });

  group('numberingSystem', () {
    testWithFormatting('overrides default locale numbering system', () {
      check(
        NumberFormat(
          locale: Locale.parse('bn-BD'),
          numberingSystem: NumberingSystem.latin,
        ).format(1234),
      ).equals('1,234');
      check(
        NumberFormat(
          locale: Locale.parse('en-US'),
          numberingSystem: NumberingSystem.arabic,
          useGrouping: Grouping.never,
        ).format(1234),
      ).equals('١٢٣٤');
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
      check(format(-0.4, SignDisplay.auto)).equals('-0');
      check(format(0.4, SignDisplay.auto)).equals('0');
      check(format(-1.5, SignDisplay.auto)).equals('-2');
    });

    testWithFormatting('always', () {
      check(format(-0.4, SignDisplay.always)).equals('-0');
      check(format(0.4, SignDisplay.always)).equals('+0');
      check(format(3, SignDisplay.always)).equals('+3');
    });

    testWithFormatting('exceptZero', () {
      check(format(-0.4, SignDisplay.exceptZero)).equals('0');
      check(format(0.4, SignDisplay.exceptZero)).equals('0');
      check(format(3, SignDisplay.exceptZero)).equals('+3');
      check(format(-1.5, SignDisplay.exceptZero)).equals('-2');
    });

    testWithFormatting('negative', () {
      check(format(-0.4, SignDisplay.negative)).equals('0');
      check(format(-0.0, SignDisplay.negative)).equals('0');
      check(format(-1.5, SignDisplay.negative)).equals('-2');
    });

    testWithFormatting('never', () {
      check(format(-0.4, SignDisplay.never)).equals('0');
      check(format(-1.5, SignDisplay.never)).equals('2');
    });
  });

  group('digits', () {
    testWithFormatting('fractionDigits', () {
      String formatter(Object number) => NumberFormat(
        locale: Locale.parse('en-US'),
        minimumIntegerDigits: 5,
        useGrouping: Grouping.never,
      ).format(number);
      check(formatter(540)).equals('00540');
    });

    testWithFormatting('fractionDigits', () {
      String formatter(Object number) => NumberFormat(
        locale: Locale.parse('en-US'),
        digits: const Digits.withSignificantDigits(maximum: 1),
        useGrouping: Grouping.never,
      ).format(number);
      check(formatter(540)).equals('500');
    });

    testWithFormatting('significantDigits', () {
      final numberFormatOptions = NumberFormat(
        locale: Locale.parse('en-US'),
        digits: const Digits.withSignificantDigits(minimum: 1, maximum: 3),
      );

      check(numberFormatOptions.format(3)).equals('3');
      check(numberFormatOptions.format(3.1)).equals('3.1');
      check(numberFormatOptions.format(3.12)).equals('3.12');
      check(numberFormatOptions.format(3.123)).equals('3.12');
    });

    testWithFormatting('fractionDigits min', () {
      String formatter(Object number) => NumberFormat(
        locale: Locale.parse('en-US'),
        minimumIntegerDigits: 3,
        digits: const Digits.withFractionDigits(minimum: 4),
      ).format(number);
      check(formatter(4.33)).equals('004.3300');
    });

    testWithFormatting('fractionDigits max', () {
      String formatter(Object number) => NumberFormat(
        locale: Locale.parse('en-US'),
        minimumIntegerDigits: 3,
        digits: const Digits.withFractionDigits(maximum: 1),
      ).format(number);
      check(formatter(4.33)).equals('004.3');
    });

    testWithFormatting('fractionDigits min < max', () {
      String formatter(Object number) => NumberFormat(
        locale: Locale.parse('en-US'),
        minimumIntegerDigits: 3,
        digits: const Digits.withFractionDigits(minimum: 4, maximum: 6),
      ).format(number);
      check(formatter(4.33)).equals('004.3300');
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
      for (var i = 0; i < inputs.length; i++) {
        check(
          formatter(inputs[i]),
          because: 'In rounding mode ${roundingMode.name}',
        ).equals(expectation[i]);
      }
    }
  });
  group('RoundingPriority', () {
    String formatter(Object number, Digits digits) => NumberFormat(
      locale: Locale.parse('en-US'),
      digits: digits,
    ).format(number);
    testWithFormatting('lessPrecision', () {
      check(
        formatter(
          1.23456,
          const Digits.withSignificantAndFractionDigits(
            roundingPriority: RoundingPriority.lessPrecision,
            maximumSignificantDigits: 3,
            maximumFractionDigits: 3,
          ),
        ),
      ).equals('1.23');
    });

    testWithFormatting('morePrecision', () {
      check(
        formatter(
          1.23456,
          const Digits.withSignificantAndFractionDigits(
            roundingPriority: RoundingPriority.morePrecision,
            maximumSignificantDigits: 3,
            maximumFractionDigits: 3,
          ),
        ),
      ).equals('1.235');
    });
  });

  group('Some manual tests', () {
    testWithFormatting(
      'doc examples web only',
      () => doc_examples.main(webOnly: true),
    );

    testWithFormatting('percent', () {
      check(
        NumberFormat.percent(locale: Locale.parse('en-US')).format(4.33),
      ).equals('433%');
    });

    testWithFormatting('percent with digits', () {
      check(
        NumberFormat.percent(
          locale: Locale.parse('en-US'),
          digits: const Digits.withFractionDigits(maximum: 1),
        ).format(0.045),
      ).equals('4.5%');
      check(
        NumberFormat.percent(
          locale: Locale.parse('en-US'),
          digits: const Digits.withFractionDigits(minimum: 2),
        ).format(0.5),
      ).equals('50.00%');
      check(
        NumberFormat.percent(
          locale: Locale.parse('en-US'),
          digits: const Digits.withSignificantDigits(maximum: 2),
        ).format(0.01234),
      ).equals('1.2%');
    });

    testWithFormatting('compact', () {
      check(
        NumberFormat.compact(locale: Locale.parse('en-US')).format(4.33),
      ).equals('4.3');
    });

    testWithFormatting('currency with only maximum fraction digits', () {
      check(
        NumberFormat.currency(
          locale: Locale.parse('en-US'),
          currency: 'USD',
          digits: const Digits.withFractionDigits(maximum: 0),
        ).format(1.5),
      ).equals(r'$2');
      check(
        NumberFormat.currency(
          locale: Locale.parse('en-US'),
          currency: 'USD',
          digits: const Digits.withFractionDigits(maximum: 1),
        ).format(1.25),
      ).equals(r'$1.3');
    });
  }, tags: ['icu4xUnimplemented']);
}
