// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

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
    var result = fixedDecimal;
    final digits = options.digits;
    if (digits != null) {
      final (minFraction, maxFraction) = digits.fractionDigits;
      final (minSignificant, maxSignificant) = digits.significantDigits;
      final hasSignificant = minSignificant != null || maxSignificant != null;
      final usePriority =
          digits.roundingPriority == RoundingPriority.morePrecision ||
          digits.roundingPriority == RoundingPriority.lessPrecision;

      if (usePriority && maxFraction != null) {
        final effMinSig = minSignificant ?? 1;
        final effMaxSig = maxSignificant ?? 21;
        final sigDecimal = icu.Decimal.fromString(result.toString());
        _applySignificantDigits(sigDecimal, effMinSig, effMaxSig);
        final sRoundingMag =
            (sigDecimal.isZero ? 0 : sigDecimal.nonzeroMagnitudeStart) -
            effMaxSig +
            1;
        final fRoundingMag = -maxFraction;
        final useSignificant =
            digits.roundingPriority == RoundingPriority.morePrecision
            ? sRoundingMag <= fRoundingMag
            : sRoundingMag > fRoundingMag;
        if (useSignificant) {
          result = sigDecimal;
        } else {
          _applyFractionDigits(result, minFraction, maxFraction);
        }
      } else if (hasSignificant) {
        _applySignificantDigits(
          result,
          minSignificant ?? 1,
          maxSignificant ?? 21,
        );
      } else {
        _applyFractionDigits(result, minFraction, maxFraction);
      }
    }
    if (options.trailingZeroDisplay == TrailingZeroDisplay.stripIfInteger) {
      result.trimEndIfInteger();
    }
    return result..padStart(options.minimumIntegerDigits);
  }

  void _applySignificantDigits(
    icu.Decimal fixedDecimal,
    int minSignificant,
    int maxSignificant,
  ) {
    if (!fixedDecimal.isZero) {
      final top = fixedDecimal.nonzeroMagnitudeStart;
      _roundDecimal(fixedDecimal, top - maxSignificant + 1);
      // Re-round if rounding carried into a higher magnitude
      // (e.g. 9.99 -> 10.0).
      if (!fixedDecimal.isZero && fixedDecimal.nonzeroMagnitudeStart > top) {
        _roundDecimal(
          fixedDecimal,
          fixedDecimal.nonzeroMagnitudeStart - maxSignificant + 1,
        );
      }
    }
    fixedDecimal.trimEnd();
    final minPos =
        (fixedDecimal.isZero ? 0 : fixedDecimal.nonzeroMagnitudeStart) -
        minSignificant +
        1;
    if (minPos < 0) fixedDecimal.padEnd(minPos);
  }

  void _applyFractionDigits(
    icu.Decimal fixedDecimal,
    int? minFraction,
    int? maxFraction,
  ) {
    if (maxFraction != null) {
      _roundDecimal(fixedDecimal, -maxFraction);
      fixedDecimal.trimEnd();
    }
    if (minFraction != null && minFraction > 0) {
      fixedDecimal.padEnd(-minFraction);
    }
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
