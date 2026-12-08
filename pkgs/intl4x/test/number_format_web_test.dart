// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

@TestOn('browser')
library;

import 'package:intl4x/number_format.dart';
import 'package:test/test.dart';

import '../example/docs/number_format_web.dart' as doc_examples_web;
import 'utils.dart';

void main() {
  testWithFormatting('doc examples web only', doc_examples_web.main);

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
  });
}
