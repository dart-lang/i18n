// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:icu4x/icu4x.dart' as icu;

import '../locale/locale.dart';
import '../locale/locale_4x.dart';
import 'decimal_4x.dart';
import 'number_format_impl.dart';
import 'number_format_options.dart';

NumberFormatImpl getNumberFormatter4X(
  Locale locale,
  NumberFormatOptions options,
) => NumberFormat4X(locale as Locale4x, options);

class NumberFormat4X extends NumberFormatImpl {
  final icu.DecimalFormatter _formatter;
  NumberFormat4X(Locale4x super.locale, super.options)
    : _formatter = icu.DecimalFormatter.withGroupingStrategy(
        (options.numberingSystem != null
                ? locale.withNumberingSystem(options.numberingSystem!)
                : locale)
            .get4X,
        options.toX,
      );

  @override
  String formatImpl(Object number) {
    final decimal = toDecimal4X(
      number,
      digits: options.digits,
      roundingMode: options.roundingMode,
      minimumIntegerDigits: options.minimumIntegerDigits,
      trailingZeroDisplay: options.trailingZeroDisplay,
    )..applySignDisplay(options.signDisplay.toX);
    return _formatter.format(decimal);
  }
}

extension on SignDisplay {
  icu.DecimalSignDisplay get toX => switch (this) {
    SignDisplay.always => icu.DecimalSignDisplay.always,
    SignDisplay.never => icu.DecimalSignDisplay.never,
    SignDisplay.auto => icu.DecimalSignDisplay.auto,
    SignDisplay.exceptZero => icu.DecimalSignDisplay.exceptZero,
    SignDisplay.negative => icu.DecimalSignDisplay.negative,
  };
}

extension on NumberFormatOptions {
  icu.DecimalGroupingStrategy get toX => switch (useGrouping) {
    Grouping.always => icu.DecimalGroupingStrategy.always,
    Grouping.auto => icu.DecimalGroupingStrategy.auto,
    Grouping.never => icu.DecimalGroupingStrategy.never,
    Grouping.min2 => icu.DecimalGroupingStrategy.min2,
  };
}
