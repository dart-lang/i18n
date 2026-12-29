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
  (value) => value.toLanguageTag(),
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
    return _formatter.of(code) ?? code;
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
