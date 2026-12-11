// Copyright (c) 2025, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:checks/checks.dart';
import 'package:intl4x/collation.dart';

void main() {
  {
    // #region collation
    final collation = Collation(locale: Locale.parse('de'));
    final list = ['a', 'b', 'ä'];
    list.sort(collation.compare);
    check(list).deepEquals(['a', 'ä', 'b']);
    // #endregion collation
  }
  {
    // #region compare_locale
    check('a'.compareLocale('b', locale: Locale.parse('en'))).isLessThan(0);
    check('ä'.compareLocale('z', locale: Locale.parse('de'))).isLessThan(0);
    check('ä'.compareLocale('z', locale: Locale.parse('sv'))).isGreaterThan(0);
    // #endregion compare_locale
  }
}
