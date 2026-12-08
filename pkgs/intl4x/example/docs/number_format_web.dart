// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:intl4x/number_format.dart';
import 'package:test/test.dart';

void main() {
  {
    // #region number_format_compact
    expect(
      NumberFormat.compact(locale: Locale.parse('en')).format(1234567),
      '1.2M',
    );
    // #endregion number_format_compact
  }
  {
    // #region number_format_percent
    expect(NumberFormat.percent(locale: Locale.parse('en')).format(0.5), '50%');
    // #endregion number_format_percent
  }
  {
    // #region number_format_currency
    expect(
      NumberFormat.currency(
        locale: Locale.parse('en-US'),
        currency: 'USD',
      ).format(123.45),
      r'$123.45',
    );
    // #endregion number_format_currency
  }
}
