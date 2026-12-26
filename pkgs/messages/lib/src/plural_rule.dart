// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// CLDR plural categories.
enum PluralCategory { zero, one, two, few, many, other }

/// Selects the CLDR [PluralCategory] for [count] in [locale].
///
/// Exact numeric matches (`=0`, `=1`, ...) are handled by `PluralMessage`
/// directly before calling this function.
typedef PluralRule = PluralCategory Function(num count, String locale);

/// A simple fallback plural rule matching English (`1` is `one`, everything
/// else is `other`).
///
/// Pass a locale-aware rule (for example backed by `package:intl` or
/// `package:intl4x`) when using locales with other plural rules.
PluralCategory defaultPluralRule(num count, String locale) =>
    count == 1 ? PluralCategory.one : PluralCategory.other;
