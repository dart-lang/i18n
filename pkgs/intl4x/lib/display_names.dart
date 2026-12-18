// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// Formatting names in different locales.
///
/// For a given [Locale], show the name of some information in that locale.
/// Construct a typed formatter via [DisplayNames.locale] or
/// [DisplayNames.region], configuring options such as [Style] or
/// [LanguageDisplay].
///
/// Languages:
/// {@example ../example/docs/display_names.dart#display_names_languages}
///
/// Regions:
/// {@example ../example/docs/display_names.dart#display_names_regions}
///
@experimental
library;

import 'package:meta/meta.dart';

// Imports for the doc comment.
import 'src/display_names/display_names.dart';
import 'src/display_names/display_names_options.dart';
import 'src/locale/locale.dart';

export 'src/display_names/display_names.dart' show DisplayNames;
export 'src/display_names/display_names_options.dart'
    show LanguageDisplay, Style;
export 'src/locale/locale.dart' show Locale;
