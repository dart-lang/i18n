// Copyright (c) 2025, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:checks/checks.dart';
import 'package:intl4x/list_format.dart';

void main() {
  {
    // #region list_format
    check(
      ['A', 'B', 'C'].joinAnd(locale: Locale.parse('en')),
    ).equals('A, B, and C');
    // #endregion list_format
  }
  {
    // #region join_and
    check(
      ['A', 'B', 'C'].joinAnd(locale: Locale.parse('en')),
    ).equals('A, B, and C');
    // #endregion join_and
  }
  {
    // #region join_or
    check(
      ['A', 'B', 'C'].joinOr(locale: Locale.parse('en')),
    ).equals('A, B, or C');
    // #endregion join_or
  }
  {
    // #region join_unit
    check(
      ['A', 'B', 'C'].joinUnit(locale: Locale.parse('en')),
    ).equals('A, B, C');
    // #endregion join_unit
  }
  {
    // #region format
    check(
      ListFormat(locale: Locale.parse('en')).format(['Dog', 'Cat']),
    ).equals('Dog and Cat');
    // #endregion format
  }
}
