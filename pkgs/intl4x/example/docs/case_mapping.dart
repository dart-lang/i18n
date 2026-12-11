// Copyright (c) 2025, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:checks/checks.dart';
import 'package:intl4x/case_mapping.dart';

void main() {
  {
    // #region case_mapping
    final tr = Locale.parse('tr');
    final en = Locale.parse('en');

    final upper = 'TICKET';
    check(upper.toLocaleLowerCase(en)).equals('ticket');
    check(upper.toLocaleLowerCase(tr)).equals('tıcket');

    final lower = 'i';
    check(lower.toLocaleUpperCase(en)).equals('I');
    check(lower.toLocaleUpperCase(tr)).equals('İ');
    // #endregion case_mapping
  }
  {
    // #region to_locale_lower_case
    check('İ'.toLocaleLowerCase(Locale.parse('en-US'))).equals('i̇');
    // #endregion to_locale_lower_case
  }
  {
    // #region to_locale_upper_case
    check('i'.toLocaleUpperCase(Locale.parse('tr'))).equals('İ');
    // #endregion to_locale_upper_case
  }
  {
    // #region to_lower_case
    final caseMapping = CaseMapping(locale: Locale.parse('en-US'));
    check(caseMapping.toLowerCase('İ')).equals('i̇');
    // #endregion to_lower_case
  }
  {
    // #region to_upper_case
    final caseMapping = CaseMapping(locale: Locale.parse('tr'));
    check(caseMapping.toUpperCase('i')).equals('İ');
    // #endregion to_upper_case
  }
}
