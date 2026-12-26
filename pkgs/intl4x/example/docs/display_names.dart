// Copyright (c) 2025, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:checks/checks.dart';
import 'package:intl4x/display_names.dart';

void main() {
  // #region display_names_languages
  // Display the name of the language German in English
  final germanNames = DisplayNames.locale(locale: Locale.parse('en-US'));
  check(germanNames.of(Locale.parse('de-DE'))).equals('German (Germany)');
  // #endregion display_names_languages

  // #region display_names_regions
  // Display the name of the region Germany in Spanish
  final spanishNames = DisplayNames.region(locale: Locale.parse('es-419'));
  check(spanishNames.of('DE')).equals('Alemania');
  // #endregion display_names_regions
}
