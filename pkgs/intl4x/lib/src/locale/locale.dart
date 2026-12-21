// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import '../datetime_format/datetime_format_options.dart' show ClockStyle;
import '../find_locale.dart';
import '../options.dart' show Calendar, NumberingSystem;
import 'locale_4x.dart' if (dart.library.js_interop) 'locale_ecma.dart';

/// Representing a Unicode locale identifier.
///
/// It is composed of the primary `language` subtag for the locale, the
/// `region` (also referred to as 'country') subtag, and the script subtag.
///
/// Examples are `de-DE`, `es-419`, or `zh-Hant-TW`.
//TODO(mosum): Add RecordUse here somehow to record which locales are used.
abstract final class Locale {
  const Locale._();

  /// The language subtag (e.g. 'en', 'zh', 'und').
  String get language;

  /// The region subtag (e.g. 'US', '419'), or null if unspecified.
  String? get region;

  /// The script subtag (e.g. 'Hant', 'Latn'), or null if unspecified.
  String? get script;

  /// Returns a new [Locale] with the most likely language, script, and region
  /// subtags added based on CLDR likely subtags data.
  ///
  /// For example, `en` becomes `en-Latn-US`, `zh` becomes `zh-Hans-CN`, and
  /// `sr` becomes `sr-Cyrl-RS`.
  Locale get maximized;

  /// Returns a new [Locale] with subtags removed if they match the likely
  /// subtags that would be added by [maximized].
  ///
  /// For example, `en-Latn-US` becomes `en`, and `zh-Hant-TW` becomes `zh-TW`.
  Locale get minimized;

  /// Returns a new [Locale] in canonical BCP47 form.
  ///
  /// Replaces deprecated subtags with their preferred values (e.g. `in` ->
  /// `id`, `iw` -> `he`, `mo` -> `ro`) and normalizes extensions.
  Locale get canonicalized;

  /// Generate a language tag by joining the subtags with the [separator].
  String toLanguageTag([String separator = '-']);

  /// Constructs a [Locale] by parsing a Unicode locale identifier (BCP 47
  /// language tag, accepting both `-` and `_` as subtag separators).
  ///
  /// Throws a [FormatException] if [s] is not a valid locale identifier.
  static Locale parse(String s) => parseLocale(s);

  /// Parses [s] as a Unicode locale identifier, returning `null` if [s] is not
  /// a valid locale identifier.
  ///
  /// Accepts both `-` and `_` as subtag separators.
  static Locale? tryParse(String s) {
    try {
      return parse(s);
    } on FormatException {
      return null;
    }
  }

  /// Returns a new `Locale` with the given `calendar`.
  Locale withCalendar(Calendar calendar);

  /// Returns a new `Locale` with the given [system].
  Locale withNumberingSystem(NumberingSystem system);

  /// Returns a new `Locale` with the given [clockStyle].
  Locale withClockStyle(ClockStyle clockStyle);

  /// The system's current locale.
  ///
  /// On the web, this is the browser's `navigator.language`. Elsewhere, it is
  /// derived from `Platform.localeName`, falling back to `und` if that can not
  /// be parsed.
  ///
  /// On Android, `Platform.localeName` does not reflect the device locale. In
  /// Flutter apps, prefer passing the locale explicitly, for example
  /// `Locale.parse(PlatformDispatcher.instance.locale.toLanguageTag())`.
  static Locale get system => findSystemLocale();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Locale && toLanguageTag() == other.toLanguageTag());

  @override
  int get hashCode => toLanguageTag().hashCode;

  @override
  String toString() => toLanguageTag();
}

abstract base class LocaleImpl extends Locale {
  const LocaleImpl() : super._();
}

extension CalendarJsName on Calendar {
  /// Returns the JavaScript-compatible name for the calendar.
  ///
  /// This implementation uses a switch expression to map specific enum
  /// values to their corresponding JS names, falling back to the enum's
  /// `name` for others.
  String get jsName => switch (this) {
    Calendar.traditionalChinese => 'chinese',
    Calendar.traditionalKorean => 'dangi',
    Calendar.ethiopianAmeteAlem => 'ethioaa',
    Calendar.ethiopian => 'ethiopic',
    Calendar.gregorian => 'gregory',
    Calendar.hijriUmalqura => 'islamic-umalqura',
    Calendar.hijriTbla => 'islamic-tbla',
    Calendar.hijriCivil => 'islamic-civil',
    Calendar.minguo => 'roc',
    _ => name,
  };
}

extension NumberingSystemJsName on NumberingSystem {
  /// Returns the BCP 47/CLDR short name for the numbering system.
  String get jsName => switch (this) {
    NumberingSystem.arabic => 'arab',
    NumberingSystem.extendedarabicindic => 'arabext',
    NumberingSystem.balinese => 'bali',
    NumberingSystem.bangla => 'beng',
    NumberingSystem.devanagari => 'deva',
    NumberingSystem.fullwidth => 'fullwide',
    NumberingSystem.gujarati => 'gujr',
    NumberingSystem.gurmukhi => 'guru',
    NumberingSystem.hanjadecimal => 'hant',
    NumberingSystem.khmer => 'khmr',
    NumberingSystem.kannada => 'knda',
    NumberingSystem.lao => 'laoo',
    NumberingSystem.malayalam => 'mlym',
    NumberingSystem.mongolian => 'mong',
    NumberingSystem.myanmar => 'mymr',
    NumberingSystem.odia => 'orya',
    NumberingSystem.tamildecimal => 'taml',
    NumberingSystem.telugu => 'telu',
    NumberingSystem.thai => 'thai',
    NumberingSystem.tibetan => 'tibt',
    NumberingSystem.latin => 'latn',
    NumberingSystem.limbu => 'limb',
  };
}
