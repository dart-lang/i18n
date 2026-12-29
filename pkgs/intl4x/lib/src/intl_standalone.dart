// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'locale/locale.dart';
import 'locale/platform_locale_name.dart';

Locale findSystemLocale() =>
    Locale.tryParse(platformLocaleNameToBcp47(Platform.localeName)) ??
    Locale.parse('und');
