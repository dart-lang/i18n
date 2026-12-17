// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:intl/number_symbols.dart';
import 'package:intl/src/intl/string_stack.dart';

import 'constants.dart' as constants;
import 'number_format.dart';
import 'number_format_parser.dart';

abstract class NumberParserBase<R> {
  /// The format for which we are parsing.
  final NumberFormat format;

  /// The text we are parsing.
  final String text;

  /// What we use to iterate over the input text.
  final StringStack input;

  /// The result of parsing [text] according to [format]. Automatically
  /// populated in the constructor.
  R? value;

  /// The symbols used by our format.
  NumberSymbols get symbols => format.symbols;

  /// Where we accumulate the normalized representation of the number.
  final StringBuffer _normalized = StringBuffer();

  /// Did we see something that indicates this is, or at least might be,
  /// a positive number.
  bool gotPositive = false;

  /// Did we see something that indicates this is, or at least might be,
  /// a negative number.
  bool gotNegative = false;

  /// Did we see the required positive suffix at the end. Should
  /// match [gotPositive].
  bool gotPositiveSuffix = false;

  /// Did we see the required negative suffix at the end. Should
  /// match [gotNegative].
  bool gotNegativeSuffix = false;

  /// Should we stop parsing before hitting the end of the string.
  bool done = false;

  /// Have we already skipped over any required prefixes.
  bool prefixesSkipped = false;

  /// Whether the previously parsed input character was a digit.
  bool _previousWasDigit = false;

  /// If the number is percent or permill, what do we divide by at the end.
  int scale = 1;

  String get _positivePrefix => format.positivePrefix;
  String get _negativePrefix => format.negativePrefix;
  String get _positiveSuffix => format.positiveSuffix;
  String get _negativeSuffix => format.negativeSuffix;
  int get _localeZero => format.localeZero;

  ///  Create a new [_NumberParser] on which we can call parse().
  NumberParserBase(this.format, this.text) : input = StringStack(text) {
    scale = format.multiplier;
    value = parse();
  }

  ///  The strings we might replace with functions that return the replacement
  /// values. They are functions because we might need to check something
  /// in the context. Note that the ordering is important here. For example,
  /// `symbols.PERCENT` might be " %", and we must handle that before we
  /// look at an individual space.
  Map<String, Function> get replacements =>
      _replacements ??= _initializeReplacements();

  Map<String, Function>? _replacements;

  Map<String, Function> _initializeReplacements() => {
    symbols.DECIMAL_SEP: () => '.',
    symbols.EXP_SYMBOL: () => 'E',
    symbols.GROUP_SEP: () => handleGroupSeparator(symbols.GROUP_SEP),
    symbols.PERCENT: () {
      scale = NumberFormatParser.PERCENT_SCALE;
      return '';
    },
    symbols.PERMILL: () {
      scale = NumberFormatParser.PER_MILLE_SCALE;
      return '';
    },
    ' ': () => handleGroupSeparator(' '),
    '\u00a0': () => handleGroupSeparator('\u00a0'),
    '+': () => '+',
    '-': () => '-',
  };

  void invalidFormat() =>
      throw FormatException('Invalid number: ${input.contents}');

  /// Whether [separator] consists only of whitespace.
  static bool _isSpace(String separator) =>
      separator.isNotEmpty && separator.trim().isEmpty;

  /// Handle a space or group separator at the current position.
  ///
  /// A non-space group separator, such as `,`, is always valid. Whitespace is
  /// only a valid group separator if the locale uses whitespace for grouping,
  /// and then only when it separates two digits, e.g. `'$12 345.00'`. A space
  /// in a locale whose group separator is not whitespace, such as `'12 34'` in
  /// `en_US`, is invalid.
  String handleGroupSeparator(String separator) {
    var groupSeparator = symbols.GROUP_SEP;
    if (_isSpace(separator)) {
      // Whitespace can also be part of a suffix, such as the non-breaking
      // space in the percent suffix `'\u00a0%'`. Leave it for the suffix
      // handling.
      if (_insideSuffix) return '';
      if (!_isSpace(groupSeparator) || !_previousWasDigit) invalidFormat();
      var peeked = input.peek(separator.length + 1);
      if (asDigit(peeked[peeked.length - 1]) == null) invalidFormat();
      return '';
    }
    if (separator != groupSeparator) invalidFormat();
    return '';
  }

  /// Whether the remaining input is at or inside a positive or negative
  /// suffix.
  bool get _insideSuffix {
    var remainder = input.peekAll();
    return _isSuffixRemainder(_positiveSuffix, remainder) ||
        _isSuffixRemainder(_negativeSuffix, remainder);
  }

  /// Whether [remainder] is a trailing part of [suffix], and [text] actually
  /// ends with [suffix].
  bool _isSuffixRemainder(String suffix, String remainder) =>
      suffix.isNotEmpty &&
      text.endsWith(suffix) &&
      suffix.length >= remainder.length &&
      suffix.endsWith(remainder);

  /// Turn [char] into a number representing a digit, or null if it doesn't
  /// represent a digit in this locale.
  int? asDigit(String char) {
    var charCode = char.codeUnitAt(0);
    var digitValue = charCode - _localeZero;
    if (digitValue >= 0 && digitValue < 10) {
      return digitValue;
    } else {
      return null;
    }
  }

  /// Check to see if the input begins with either the positive or negative
  /// prefixes. Set the [gotPositive] and [gotNegative] variables accordingly.
  void checkPrefixes({bool skip = false}) {
    bool checkPrefix(String prefix) =>
        prefix.isNotEmpty && input.startsWith(prefix);

    // TODO(alanknight): There's a faint possibility of a bug here where
    // a positive prefix is followed by a negative prefix that's also a valid
    // part of the number, but that seems very unlikely.
    if (checkPrefix(_positivePrefix)) gotPositive = true;
    if (checkPrefix(_negativePrefix)) gotNegative = true;

    // The positive prefix might be a substring of the negative, in
    // which case both would match.
    if (gotPositive && gotNegative) {
      if (_positivePrefix.length > _negativePrefix.length) {
        gotNegative = false;
      } else if (_negativePrefix.length > _positivePrefix.length) {
        gotPositive = false;
      }
    }
    if (skip) {
      if (gotPositive) input.pop(_positivePrefix.length);
      if (gotNegative) input.pop(_negativePrefix.length);
    }
  }

  /// If the rest of our input is either the positive or negative suffix,
  /// set [gotPositiveSuffix] or [gotNegativeSuffix] accordingly.
  void checkSuffixes() {
    var remainder = input.peekAll();
    if (remainder == _positiveSuffix) gotPositiveSuffix = true;
    if (remainder == _negativeSuffix) gotNegativeSuffix = true;
  }

  /// We've encountered a character that's not a digit. Go through our
  /// replacement rules looking for how to handle it. If we see something
  /// that's not a digit and doesn't have a replacement, then we're done
  /// and the number is probably invalid.
  void processNonDigit() {
    // It might just be a prefix that we haven't skipped. We don't want to
    // skip them initially because they might also be semantically meaningful,
    // e.g. leading %. So we allow them through the loop, but only once.
    var foundAnInterpretation = false;
    if (input.atStart && !prefixesSkipped) {
      prefixesSkipped = true;
      checkPrefixes(skip: true);
      foundAnInterpretation = true;
    }

    for (var key in replacements.keys) {
      if (input.startsWith(key)) {
        _normalized.write(replacements[key]!());
        input.pop(key.length);
        return;
      }
    }
    // We haven't found either of these things, this seems invalid.
    if (!foundAnInterpretation) {
      done = true;
    }
  }

  /// Parse [text] and return the resulting number. Throws [FormatException]
  /// if we can't parse it.
  R parse() {
    if (text == symbols.NAN) return nan();
    if (text == '$_positivePrefix${symbols.INFINITY}$_positiveSuffix') {
      return positiveInfinity();
    }
    if (text == '$_negativePrefix${symbols.INFINITY}$_negativeSuffix') {
      return negativeInfinity();
    }

    checkPrefixes();
    var parsed = parseNumber(input);

    if (gotPositive && !gotPositiveSuffix) invalidNumber();
    if (gotNegative && !gotNegativeSuffix) invalidNumber();
    if (!input.atEnd) invalidNumber();

    return parsed;
  }

  /// The number is invalid, throw a [FormatException].
  void invalidNumber() =>
      throw FormatException('Invalid Number: ${input.contents}');

  /// Parse the number portion of the input, i.e. not any prefixes or suffixes,
  /// and assuming NaN and Infinity are already handled.
  R parseNumber(StringStack input) {
    if (gotNegative) {
      _normalized.write('-');
    }
    while (!done && !input.atEnd) {
      var digit = asDigit(input.peek());
      if (digit != null) {
        _normalized.writeCharCode(constants.asciiZeroCodeUnit + digit);
        input.next();
        _previousWasDigit = true;
      } else {
        processNonDigit();
        _previousWasDigit = false;
      }
      checkSuffixes();
    }

    var normalizedText = _normalized.toString();
    final parsed = fromNormalized(normalizedText);
    return scaled(parsed, scale);
  }

  R fromNormalized(String normalizedText);

  R scaled(R parsed, int scale);

  R nan();

  R positiveInfinity();

  R negativeInfinity();
}
