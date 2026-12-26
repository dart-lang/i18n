// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:js_interop';

import '../locale/locale.dart';
import 'display_names_impl.dart';
import 'display_names_options.dart';

DisplayNamesImpl<Locale> getLocaleDisplayNamesECMA(
  Locale locale,
  LocaleDisplayNamesOptions options,
) => _DisplayNamesECMA<Locale>(
  _resolveLocale(locale),
  options.toJsOptions(),
  (value) => _stripExtensions(value.toLanguageTag()),
);

DisplayNamesImpl<String> getRegionDisplayNamesECMA(
  Locale locale,
  RegionDisplayNamesOptions options,
) => _DisplayNamesECMA<String>(
  _resolveLocale(locale),
  options.toJsOptions(),
  (value) => value,
);

@JS('Intl.DisplayNames')
extension type _DisplayNamesJS._(JSObject _) implements JSObject {
  external factory _DisplayNamesJS([JSArray<JSString> locales, JSAny options]);
  external String? of(String object);

  external static JSArray<JSString> supportedLocalesOf(
    JSArray<JSString> locales,
  );
}

/// Matches the start of any BCP 47 extension or private-use singleton subtag.
///
/// `Intl.DisplayNames` with `type: 'language'` only accepts a Unicode language
/// identifier (language, script, region, and variants) and throws a
/// `RangeError` if `-u-`, `-x-`, or other extensions are present, whereas
/// ICU4X's `LocaleDisplayNamesFormatter` ignores them.
final _extensionSingleton = RegExp(r'-[0-9A-Za-z](?:-|$)');

String _stripExtensions(String languageTag) {
  final match = _extensionSingleton.firstMatch(languageTag);
  return match == null ? languageTag : languageTag.substring(0, match.start);
}

Locale _resolveLocale(Locale locale) {
  final supportedLocales = _DisplayNamesJS.supportedLocalesOf(
    [locale.toLanguageTag().toJS].toJS,
  ).toDart;
  return supportedLocales.isNotEmpty
      ? Locale.parse(supportedLocales.first.toDart)
      : Locale.parse('und');
}

class _DisplayNamesECMA<T> extends DisplayNamesImpl<T> {
  final _DisplayNamesJS _formatter;
  final String Function(T) _toJsCode;

  _DisplayNamesECMA(super.locale, JSAny jsOptions, this._toJsCode)
    : _formatter = _DisplayNamesJS(
        [locale.toLanguageTag().toJS].toJS,
        jsOptions,
      );

  @override
  String of(T value) {
    final code = _toJsCode(value);
    try {
      return _formatter.of(code) ?? code;
    } on Object {
      throw ArgumentError.value(value, 'value', 'Invalid display name code');
    }
  }
}

extension on LocaleDisplayNamesOptions {
  JSAny toJsOptions() => {
    'style': style.name,
    'type': 'language',
    'languageDisplay': languageDisplay.name,
    'fallback': 'code',
  }.jsify()!;
}

extension on RegionDisplayNamesOptions {
  JSAny toJsOptions() =>
      {'style': style.name, 'type': 'region', 'fallback': 'code'}.jsify()!;
}
