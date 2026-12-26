// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:icu4x/icu4x.dart' as icu;

import 'number_format_options.dart';

/// Converts [number] to an ICU4X [icu.Decimal] and applies the digit and
/// rounding options, as ECMA-402 does before formatting a number or selecting
/// its plural category.
///
/// Doubles use their shortest round-trip representation, so `21.0` becomes
/// `21` rather than `21.0`.
icu.Decimal toDecimal4X(
  Object number, {
  required Digits? digits,
  required RoundingMode roundingMode,
  required int minimumIntegerDigits,
  required TrailingZeroDisplay trailingZeroDisplay,
}) {
  final decimal = switch (number) {
    final int i => icu.Decimal.fromInt(i),
    final double d => icu.Decimal.fromDoubleWithRoundTripPrecision(d),
    final String s => icu.Decimal.fromString(s),
    Object() => icu.Decimal.fromString(number.toString()),
  };
  final result = _applyDigits(decimal, digits, roundingMode);
  if (trailingZeroDisplay == TrailingZeroDisplay.stripIfInteger) {
    result.trimEndIfInteger();
  }
  return result..padStart(minimumIntegerDigits);
}

icu.Decimal _applyDigits(
  icu.Decimal decimal,
  Digits? digits,
  RoundingMode roundingMode,
) {
  var result = decimal;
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
      _applySignificantDigits(sigDecimal, effMinSig, effMaxSig, roundingMode);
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
        _applyFractionDigits(result, minFraction, maxFraction, roundingMode);
      }
    } else if (hasSignificant) {
      _applySignificantDigits(
        result,
        minSignificant ?? 1,
        maxSignificant ?? 21,
        roundingMode,
      );
    } else {
      _applyFractionDigits(
        result,
        minFraction,
        maxFraction,
        roundingMode,
        digits.roundingIncrement,
      );
    }
  }
  return result;
}

void _applySignificantDigits(
  icu.Decimal decimal,
  int minSignificant,
  int maxSignificant,
  RoundingMode roundingMode,
) {
  if (!decimal.isZero) {
    final top = decimal.nonzeroMagnitudeStart;
    _roundDecimal(decimal, top - maxSignificant + 1, roundingMode);
    // Re-round if rounding carried into a higher magnitude
    // (e.g. 9.99 -> 10.0).
    if (!decimal.isZero && decimal.nonzeroMagnitudeStart > top) {
      _roundDecimal(
        decimal,
        decimal.nonzeroMagnitudeStart - maxSignificant + 1,
        roundingMode,
      );
    }
  }
  decimal.trimEnd();
  final minPos =
      (decimal.isZero ? 0 : decimal.nonzeroMagnitudeStart) - minSignificant + 1;
  if (minPos < 0) decimal.padEnd(minPos);
}

void _applyFractionDigits(
  icu.Decimal decimal,
  int? minFraction,
  int? maxFraction,
  RoundingMode roundingMode, [
  int? roundingIncrement,
]) {
  if (maxFraction != null) {
    _roundDecimal(decimal, -maxFraction, roundingMode, roundingIncrement);
    decimal.trimStart();
    decimal.trimEnd();
  }
  if (minFraction != null && minFraction > 0) {
    decimal.padEnd(-minFraction);
  }
}

void _roundDecimal(
  icu.Decimal decimal,
  int position,
  RoundingMode roundingMode, [
  int? roundingIncrement,
]) {
  final mode = switch (roundingMode) {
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
  if (roundingIncrement == null || roundingIncrement == 1) {
    decimal.roundWithMode(position, mode);
  } else {
    final (shift, increment) = _roundingIncrement(roundingIncrement);
    decimal.roundWithModeAndIncrement(position + shift, mode, increment);
  }
}

(int, icu.DecimalRoundingIncrement) _roundingIncrement(int value) =>
    switch (value) {
      2 => (0, icu.DecimalRoundingIncrement.multiplesOf2),
      5 => (0, icu.DecimalRoundingIncrement.multiplesOf5),
      10 => (1, icu.DecimalRoundingIncrement.multiplesOf1),
      20 => (1, icu.DecimalRoundingIncrement.multiplesOf2),
      25 => (0, icu.DecimalRoundingIncrement.multiplesOf25),
      50 => (1, icu.DecimalRoundingIncrement.multiplesOf5),
      100 => (2, icu.DecimalRoundingIncrement.multiplesOf1),
      200 => (2, icu.DecimalRoundingIncrement.multiplesOf2),
      250 => (1, icu.DecimalRoundingIncrement.multiplesOf25),
      500 => (2, icu.DecimalRoundingIncrement.multiplesOf5),
      1000 => (3, icu.DecimalRoundingIncrement.multiplesOf1),
      2000 => (3, icu.DecimalRoundingIncrement.multiplesOf2),
      2500 => (2, icu.DecimalRoundingIncrement.multiplesOf25),
      5000 => (3, icu.DecimalRoundingIncrement.multiplesOf5),
      _ => throw ArgumentError.value(
        value,
        'roundingIncrement',
        'Must be one of 1, 2, 5, 10, 20, 25, 50, 100, 200, 250, 500, 1000, '
            '2000, 2500, or 5000',
      ),
    };
