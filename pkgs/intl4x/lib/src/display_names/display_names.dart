// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:meta/meta.dart';

import '../find_locale.dart' show findSystemLocale;
import '../locale/locale.dart' show Locale;
import '../test_checker.dart';
import 'display_names_impl.dart';
import 'display_names_options.dart';

/// Provides localized display names for values of type [T].
///
/// Use one of the typed static constructors, such as [DisplayNames.locale] or
/// [DisplayNames.region], to create a formatter configured for a specific
/// locale and options, then call [of] to format values.
@experimental
final class DisplayNames<T> {
  final DisplayNamesImpl<T> _impl;

  DisplayNames._(this._impl);

  /// Creates a display name formatter for [Locale] values.
  ///
  /// * [locale]: The locale whose language is used to format the names. If
  ///   `null`, the system's current locale is used.
  /// * [style]: The desired length of the name, e.g., [Style.long] or
  ///   [Style.short]. Defaults to [Style.long].
  /// * [languageDisplay]: Controls how language names are displayed, e.g.,
  ///   including the dialect or region. Defaults to [LanguageDisplay.dialect].
  ///
  /// Example:
  /// {@example ../../../example/docs/display_names.dart#display_names_languages}
  static DisplayNames<Locale> locale({
    Locale? locale,
    Style style = Style.long,
    LanguageDisplay languageDisplay = LanguageDisplay.dialect,
  }) => DisplayNames._(
    DisplayNamesImpl.buildLocale(
      locale ?? findSystemLocale(),
      LocaleDisplayNamesOptions(style: style, languageDisplay: languageDisplay),
    ),
  );

  /// Creates a display name formatter for region codes.
  ///
  /// * [locale]: The locale whose language is used to format the names. If
  ///   `null`, the system's current locale is used.
  /// * [style]: The desired length of the name, e.g., [Style.long] ('United
  ///   Kingdom') or [Style.short] ('UK'). Defaults to [Style.long].
  ///
  /// Example:
  /// {@example ../../../example/docs/display_names.dart#display_names_regions}
  static DisplayNames<String> region({
    Locale? locale,
    Style style = Style.long,
  }) => DisplayNames._(
    DisplayNamesImpl.buildRegion(
      locale ?? findSystemLocale(),
      RegionDisplayNamesOptions(style: style),
    ),
  );

  /// Returns the localized display name for [value], falling back to the code
  /// itself if no display name is available.
  ///
  /// For [DisplayNames.region], throws an [ArgumentError] if [value] is not a
  /// syntactically valid Unicode region subtag (two ASCII letters or three
  /// ASCII digits).
  String of(T value) => isInTest ? '$value//${_impl.locale}' : _impl.of(value);
}
