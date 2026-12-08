// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import '../find_locale.dart';
import '../locale/locale.dart' show Locale;
import '../options.dart' show NumberingSystem;
import '../test_checker.dart';
import 'number_format_impl.dart';
import 'number_format_options.dart';

/// Formats numbers according to locale-specific rules.
///
/// This native library only exposes decimal formatting with standard notation
/// until ICU4X FFI bindings are available for compact, percent, currency, and
/// unit formatting.
final class NumberFormat {
  final NumberFormatImpl _impl;

  /// Creates a [NumberFormat] instance with custom formatting options.
  ///
  /// * [locale]: The locale to use for formatting. Defaults to the system
  ///   locale.
  /// * [style]: The overall formatting style. Only [DecimalStyle] is currently
  ///   supported on native.
  /// * [signDisplay]: When to display the sign for the number. Defaults to
  ///   [SignDisplay.auto].
  /// * [notation]: The notation system to use. Only [StandardNotation] is
  ///   currently supported on native.
  /// * [useGrouping]: Whether to use grouping separators. Defaults to
  ///   [Grouping.auto].
  /// * [numberingSystem]: The numbering system to use (e.g., 'latn', 'arab').
  /// * [roundingMode]: The rounding strategy to use. Defaults to
  ///   [RoundingMode.halfExpand].
  /// * [trailingZeroDisplay]: When to display trailing zeros. Defaults to
  ///   [TrailingZeroDisplay.auto].
  /// * [minimumIntegerDigits]: The minimum number of integer digits to use.
  ///   Defaults to 1.
  /// * [digits]: Specifies the minimum and maximum number of fraction or
  ///   significant digits.
  NumberFormat({
    Locale? locale,
    DecimalStyle style = const DecimalStyle(),
    SignDisplay signDisplay = SignDisplay.auto,
    StandardNotation notation = const StandardNotation(),
    Grouping useGrouping = Grouping.auto,
    NumberingSystem? numberingSystem,
    RoundingMode roundingMode = RoundingMode.halfExpand,
    TrailingZeroDisplay trailingZeroDisplay = TrailingZeroDisplay.auto,
    int minimumIntegerDigits = 1,
    Digits? digits,
  }) : _impl = NumberFormatImpl.build(
         locale ?? findSystemLocale(),
         NumberFormatOptions.custom(
           digits: digits,
           minimumIntegerDigits: minimumIntegerDigits,
           notation: notation,
           numberingSystem: numberingSystem,
           roundingMode: roundingMode,
           signDisplay: signDisplay,
           style: style,
           trailingZeroDisplay: trailingZeroDisplay,
           useGrouping: useGrouping,
         ),
       );

  String format(Object number) {
    if (isInTest) {
      return '$number//${_impl.locale}';
    } else {
      return _impl.formatImpl(number);
    }
  }
}
