// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:js_interop';

import '../datetime_format/datetime_format_options.dart' show ClockStyle;
import '../options.dart';
import 'locale.dart';

@JS('Intl.Locale')
extension type LocaleJS._(JSObject _) implements JSObject {
  external factory LocaleJS(String s);
  external factory LocaleJS.constructor(String language, JSAny options);
  external LocaleJS minimize();
  external LocaleJS maximize();
  external String get language;
  external String? get script;
  external String? get region;
}

@JS('Intl.getCanonicalLocales')
external JSArray<JSString> _getCanonicalLocales(JSString locales);

Locale parseLocale(String s) {
  try {
    return LocaleEcma(LocaleJS(s.replaceAll('_', '-')));
  } on Object catch (e) {
    throw FormatException('Invalid locale identifier: $e', s);
  }
}

class LocaleEcma implements Locale {
  final LocaleJS _locale;

  LocaleEcma(this._locale);

  @override
  String get language => _locale.language;

  @override
  String? get region => _locale.region;

  @override
  String? get script => _locale.script;

  @override
  Locale get maximized => LocaleEcma(_locale.maximize());

  @override
  Locale get minimized => LocaleEcma(_locale.minimize());

  @override
  Locale get canonicalized {
    final canonicalTags = _getCanonicalLocales(_locale.toString().toJS);
    return LocaleEcma(LocaleJS(canonicalTags.toDart.first.toDart));
  }

  @override
  String toLanguageTag([String separator = '-']) {
    final tag = _locale.toString();
    return separator == '-' ? tag : tag.replaceAll('-', separator);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Locale && toLanguageTag() == other.toLanguageTag());

  @override
  int get hashCode => toLanguageTag().hashCode;

  @override
  String toString() => toLanguageTag();

  @override
  Locale withCalendar(Calendar calendar) => LocaleEcma(
    LocaleJS.constructor(
      _locale.toString(),
      {'calendar': calendar.jsName}.jsify()!,
    ),
  );

  @override
  Locale withNumberingSystem(NumberingSystem system) => LocaleEcma(
    LocaleJS.constructor(
      _locale.toString(),
      {'numberingSystem': system.jsName}.jsify()!,
    ),
  );

  @override
  Locale withClockStyle(ClockStyle clockStyle) => LocaleEcma(
    LocaleJS.constructor(
      _locale.toString(),
      {
        'hour12': clockStyle.is12Hour,
        'hourCycle': clockStyle.hourStyleExtensionString,
      }.jsify()!,
    ),
  );
}
