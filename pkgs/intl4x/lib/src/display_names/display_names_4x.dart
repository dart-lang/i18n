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

DisplayNamesImpl getDisplayNames4X(
  Locale locale,
  DisplayNamesOptions options,
) => DisplayNames4X(locale as Locale4x, options);

//TODO(mosum): get more display names from icu4x, some are not exported yet.
class DisplayNames4X extends DisplayNamesImpl {
  final icu.LocaleDisplayNamesFormatter? _formatter;
  final icu.RegionDisplayNames? _regionFormatter;

  DisplayNames4X(Locale4x super.locale, super.options)
    : _formatter = _createWithFallback(
        locale.get4X,
        options.toX,
        icu.LocaleDisplayNamesFormatter.new,
      ),
      _regionFormatter = _createWithFallback(
        locale.get4X,
        options.toX,
        icu.RegionDisplayNames.new,
      );

  @override
  String ofLocale(Locale locale) =>
      _formatter?.of((locale as Locale4x).get4X) ?? locale.toLanguageTag();

  @override
  String ofRegion(String regionCode) =>
      _regionFormatter?.of(regionCode) ?? regionCode;
}

T? _createWithFallback<T>(
  icu.Locale locale,
  icu.DisplayNamesOptions options,
  T Function(icu.Locale, icu.DisplayNamesOptions) create,
) {
  final formatter = _tryCreate(() => create(locale, options));
  if (formatter != null || locale.normalizingEq('und')) {
    return formatter;
  }
  return _tryCreate(() => create(icu.Locale.unknown(), options));
}

T? _tryCreate<T>(T Function() create) {
  try {
    return create();
  } on icu.DataError catch (_) {
    return null;
  }
}

extension on DisplayNamesOptions {
  icu.DisplayNamesOptions get toX {
    final icuStyle = switch (style) {
      Style.narrow => icu.DisplayNamesStyle.narrow,
      Style.short => icu.DisplayNamesStyle.short,
      Style.long => icu.DisplayNamesStyle.long,
    };

    final icuFallback = switch (fallback) {
      Fallback.code => icu.DisplayNamesFallback.code,
      Fallback.none => icu.DisplayNamesFallback.none,
    };

    final icuLanguageDisplay = switch (languageDisplay) {
      LanguageDisplay.dialect => icu.LanguageDisplay.dialect,
      LanguageDisplay.standard => icu.LanguageDisplay.standard,
    };

    return icu.DisplayNamesOptions(
      style: icuStyle,
      fallback: icuFallback,
      languageDisplay: icuLanguageDisplay,
    );
  }
}
