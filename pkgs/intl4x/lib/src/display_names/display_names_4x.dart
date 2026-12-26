// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// DisplayNames in ICU4X is still an experimental component; package:intl4x
// forwards the @experimental annotation on its public DisplayNames API.
// ignore_for_file: experimental_member_use

import 'package:icu4x/icu4x.dart' as icu;

import '../locale/locale.dart' show Locale;
import '../locale/locale_4x.dart';
import 'display_names_impl.dart';
import 'display_names_options.dart';

DisplayNamesImpl<Locale> getLocaleDisplayNames4X(
  Locale locale,
  LocaleDisplayNamesOptions options,
) => _LocaleDisplayNames4X(locale as Locale4x, options);

DisplayNamesImpl<String> getRegionDisplayNames4X(
  Locale locale,
  RegionDisplayNamesOptions options,
) => _RegionDisplayNames4X(locale as Locale4x, options);

//TODO(mosum): get more display names from icu4x, some are not exported yet.
class _LocaleDisplayNames4X extends DisplayNamesImpl<Locale> {
  final icu.LocaleDisplayNamesFormatter _formatter;

  _LocaleDisplayNames4X(
    Locale4x super.locale,
    LocaleDisplayNamesOptions options,
  ) : _formatter = icu.LocaleDisplayNamesFormatter(locale.get4X, options.toX);

  @override
  String of(Locale value) => _formatter.of((value as Locale4x).get4X);
}

class _RegionDisplayNames4X extends DisplayNamesImpl<String> {
  final icu.RegionDisplayNames _formatter;

  _RegionDisplayNames4X(
    Locale4x super.locale,
    RegionDisplayNamesOptions options,
  ) : _formatter = icu.RegionDisplayNames(locale.get4X, options.toX);

  @override
  String of(String value) {
    final String result;
    try {
      result = _formatter.of(value);
    } on icu.LocaleParseError {
      throw ArgumentError.value(value, 'value', 'Invalid region code');
    }
    // ICU4X's RegionDisplayNames.of currently ignores Fallback.code and returns
    // an empty string when a valid region code has no CLDR display name.
    return result.isEmpty ? value : result;
  }
}

extension on Style {
  icu.DisplayNamesStyle get toX => switch (this) {
    Style.narrow => icu.DisplayNamesStyle.narrow,
    Style.short => icu.DisplayNamesStyle.short,
    Style.long => icu.DisplayNamesStyle.long,
  };
}

extension on LocaleDisplayNamesOptions {
  icu.DisplayNamesOptions get toX => icu.DisplayNamesOptions(
    style: style.toX,
    fallback: icu.DisplayNamesFallback.code,
    languageDisplay: switch (languageDisplay) {
      LanguageDisplay.dialect => icu.LanguageDisplay.dialect,
      LanguageDisplay.standard => icu.LanguageDisplay.standard,
    },
  );
}

extension on RegionDisplayNamesOptions {
  icu.DisplayNamesOptions get toX => icu.DisplayNamesOptions(
    style: style.toX,
    fallback: icu.DisplayNamesFallback.code,
  );
}
