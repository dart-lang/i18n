// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:icu4x/icu4x.dart' as icu;

import '../locale/locale.dart';
import '../locale/locale_4x.dart';
import '../number_format/decimal_4x.dart';
import 'plural_rules_impl.dart';
import 'plural_rules_options.dart';

PluralRulesImpl getPluralSelect4X(Locale locale, PluralRulesOptions options) =>
    PluralRules4X(locale as Locale4x, options);

class PluralRules4X extends PluralRulesImpl {
  final icu.PluralRules _pluralRules;

  PluralRules4X(Locale4x super.locale, super.options)
    : _pluralRules = switch (options.type) {
        PluralType.cardinal => icu.PluralRules.cardinal(locale.get4X),
        PluralType.ordinal => icu.PluralRules.ordinal(locale.get4X),
      };

  @override
  PluralCategory selectImpl(num number) {
    if (number is double && !number.isFinite) {
      return PluralCategory.other;
    }
    // Round the number the same way NumberFormat does, so the category matches
    // the formatted number, for example `1.00` is `other` in English.
    final decimal = toDecimal4X(
      number,
      digits: options.digits,
      roundingMode: options.roundingMode,
      minimumIntegerDigits: options.minimumIntegerDigits,
      trailingZeroDisplay: options.trailingZeroDisplay,
    );
    return _pluralRules
        .categoryFor(icu.PluralOperands.fromFixedDecimal(decimal))
        .toDart;
  }
}

extension on icu.PluralCategory {
  PluralCategory get toDart => switch (this) {
    icu.PluralCategory.zero => PluralCategory.zero,
    icu.PluralCategory.one => PluralCategory.one,
    icu.PluralCategory.two => PluralCategory.two,
    icu.PluralCategory.few => PluralCategory.few,
    icu.PluralCategory.many => PluralCategory.many,
    icu.PluralCategory.other => PluralCategory.other,
  };
}
