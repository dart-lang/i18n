// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import '../locale/locale.dart';
import '../utils.dart';
import 'display_names_options.dart';
import 'display_names_stub.dart'
    if (dart.library.js_interop) 'display_names_ecma.dart';
import 'display_names_stub_4x.dart'
    if (dart.library.ffi) 'display_names_4x.dart';

/// Intermediate abstraction delegating display name formatting to either
/// ECMA-402 on web or ICU4X on native platforms.
abstract class DisplayNamesImpl<T> {
  final Locale locale;

  DisplayNamesImpl(this.locale);

  String of(T value);

  static DisplayNamesImpl<Locale> buildLocale(
    Locale locale,
    LocaleDisplayNamesOptions options,
  ) => buildFormatter(
    locale,
    options,
    getLocaleDisplayNamesECMA,
    getLocaleDisplayNames4X,
  );

  static DisplayNamesImpl<String> buildRegion(
    Locale locale,
    RegionDisplayNamesOptions options,
  ) => buildFormatter(
    locale,
    options,
    getRegionDisplayNamesECMA,
    getRegionDisplayNames4X,
  );
}
