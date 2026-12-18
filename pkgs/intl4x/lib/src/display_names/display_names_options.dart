// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:meta/meta.dart';

import '../options.dart' show Style;
export '../options.dart' show Style;

class LocaleDisplayNamesOptions {
  final Style style;
  final LanguageDisplay languageDisplay;

  const LocaleDisplayNamesOptions({
    required this.style,
    required this.languageDisplay,
  });
}

class RegionDisplayNamesOptions {
  final Style style;

  const RegionDisplayNamesOptions({required this.style});
}

/// How to display language names.
@experimental
enum LanguageDisplay {
  /// Display language names in their most common form, e.g., "English (US)".
  dialect,

  /// Display language names in a more standardized form, e.g.,
  /// "American English".
  standard,
}
