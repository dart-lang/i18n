// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// Provides locale-sensitive number formatting.
///
/// Use the [NumberFormat] class to format numbers in a locale-sensitive
/// manner.
///
/// {@example ../example/docs/number_format.dart#number_format}
library;

import 'src/number_format/number_format.dart' show NumberFormat;

export 'src/locale/locale.dart' show Locale;
export 'src/number_format/number_format.dart'
    if (dart.library.ffi) 'src/number_format/number_format_native.dart'
    show NumberFormat;
export 'src/number_format/number_format_options_web.dart'
    if (dart.library.ffi) 'src/number_format/number_format_options_native.dart';
export 'src/options.dart' show NumberingSystem;
