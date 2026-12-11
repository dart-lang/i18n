// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:math';

import 'package:icu4x/icu4x.dart' as icu;
import '../locale/locale.dart';
import '../locale/locale_4x.dart';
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
    final fixedDecimal = _toDecimal(number);
    final format = _formatter.format(fixedDecimal);
    return format;
  }

  icu.Decimal _toDecimal(Object number) {
    final icu.Decimal fixedDecimal;
    fixedDecimal = switch (number) {
      final int i => icu.Decimal.fromInt(i),
      final double d => icu.Decimal.fromDoubleWithRoundTripPrecision(d),
      final String s => icu.Decimal.fromString(s),
      Object() => icu.Decimal.fromString(number.toString()),
    };
    return _constructDouble(fixedDecimal)
      ..applySignDisplay(options.signDisplay.toX);
  }

  icu.Decimal _constructDouble(icu.Decimal fixedDecimal) {
    fixedDecimal.padStart(options.minimumIntegerDigits);
    final minFractionDigits = options.digits?.fractionDigits.$1;
    final maxFractionDigits = options.digits?.fractionDigits.$2;
    final minSignificantDigits = options.digits?.significantDigits.$1;
    final maxSignificantDigits = options.digits?.significantDigits.$2;

    final maxSignificantPosition =
        fixedDecimal.nonzeroMagnitudeStart - (maxSignificantDigits ?? 0) + 1;
    final maxFractionPosition = max(
      fixedDecimal.magnitudeStart,
      -(maxFractionDigits ?? 0),
    );

    final roundingPriority = options.digits?.roundingPriority;
    final bool? useSignificant;
    if (maxFractionDigits != null && maxSignificantDigits != null) {
      useSignificant = switch (roundingPriority ?? RoundingPriority.auto) {
        RoundingPriority.auto => true,
        RoundingPriority.morePrecision =>
          maxSignificantPosition < maxFractionPosition,
        RoundingPriority.lessPrecision =>
          maxSignificantPosition > maxFractionPosition,
      };
    } else {
      useSignificant = null;
    }

    if (minFractionDigits != null && !(useSignificant ?? false)) {
      fixedDecimal.padEnd(-minFractionDigits);
    }
    if (maxFractionDigits != null && !(useSignificant ?? false)) {
      final int position;
      if (minFractionDigits != null) {
        position = min(maxFractionPosition, -minFractionDigits);
      } else {
        position = maxFractionPosition;
      }
      _roundDecimal(fixedDecimal, position);
    }
    if (maxSignificantDigits != null &&
        fixedDecimal.significantLength > maxSignificantDigits &&
        (useSignificant ?? true)) {
      _roundDecimal(fixedDecimal, maxSignificantPosition);
      fixedDecimal.trimEnd();
    }
    if (minSignificantDigits != null &&
        (useSignificant ?? true) &&
        fixedDecimal.significantLength < minSignificantDigits) {
      fixedDecimal.padEnd(
        fixedDecimal.nonzeroMagnitudeStart - minSignificantDigits + 1,
      );
    }
    return fixedDecimal;
  }

  void _roundDecimal(icu.Decimal fixedDecimal, int maxSignificantPosition) {
    final mode = switch (options.roundingMode) {
      RoundingMode.ceil => icu.DecimalSignedRoundingMode.ceil,
      RoundingMode.floor => icu.DecimalSignedRoundingMode.floor,
      RoundingMode.expand => icu.DecimalSignedRoundingMode.expand,
      RoundingMode.trunc => icu.DecimalSignedRoundingMode.trunc,
      RoundingMode.halfCeil => icu.DecimalSignedRoundingMode.halfCeil,
      RoundingMode.halfFloor => icu.DecimalSignedRoundingMode.halfFloor,
      RoundingMode.halfExpand => icu.DecimalSignedRoundingMode.halfExpand,
      RoundingMode.halfTrunc => icu.DecimalSignedRoundingMode.halfTrunc,
      RoundingMode.halfEven => icu.DecimalSignedRoundingMode.halfEven,
    };
    fixedDecimal.roundWithMode(maxSignificantPosition, mode);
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

extension on icu.Decimal {
  int get significantLength => nonzeroMagnitudeStart - magnitudeStart + 1;
}
