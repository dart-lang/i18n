// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import '../locale/locale.dart';
import 'display_names_impl.dart';
import 'display_names_options.dart';

DisplayNamesImpl<Locale> getLocaleDisplayNamesECMA(
  Locale locale,
  LocaleDisplayNamesOptions options,
) => throw UnimplementedError('Cannot use ECMA outside of web environments.');

DisplayNamesImpl<String> getRegionDisplayNamesECMA(
  Locale locale,
  RegionDisplayNamesOptions options,
) => throw UnimplementedError('Cannot use ECMA outside of web environments.');
