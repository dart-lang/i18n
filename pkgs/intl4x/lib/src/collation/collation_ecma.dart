// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

@JS('Intl')
library;

import 'dart:js_interop';

import '../locale/locale.dart';
import 'collation_impl.dart';
import 'collation_options.dart';

CollationImpl getCollatorECMA(Locale locale, CollationOptions options) =>
    CollationECMA.tryToBuild(locale, options);

extension type Collator._(JSObject _) implements JSObject {
  external Collator([JSArray<JSString> locales, JSAny options]);
  external int compare(String a, String b);

  external static JSArray<JSString> supportedLocalesOf(
    JSArray<JSString> locales, [
    JSAny options,
  ]);
}

class CollationECMA extends CollationImpl {
  CollationECMA(super.locale, super.options);

  static CollationImpl tryToBuild(Locale locale, CollationOptions options) {
    final supportedLocales = supportedLocalesOf(locale);
    return CollationECMA(
      supportedLocales.firstOrNull ?? Locale.parse('und'),
      options,
    );
  }

  static List<Locale> supportedLocalesOf(Locale locale) =>
      Collator.supportedLocalesOf([locale.toLanguageTag().toJS].toJS).toDart
          .map((e) => Locale.parse(e.toDart))
          .toList();

  @override
  int compareImpl(String a, String b) {
    final collatorJS = Collator(
      [locale.toLanguageTag().toJS].toJS,
      options.toJsOptions(),
    );
    return collatorJS.compare(a, b);
  }
}

extension on CollationOptions {
  JSAny toJsOptions() => {
    'usage': usage.name,
    if (sensitivity != null) 'sensitivity': sensitivity!.jsName,
    'ignorePunctuation': ignorePunctuation,
    if (numeric != null) 'numeric': numeric,
    if (caseFirst != null) 'caseFirst': caseFirst!.jsName,
    if (collation != null) 'collation': collation,
  }.jsify()!;
}

extension on Sensitivity {
  /// The JavaScript-compatible string representation of the sensitivity.
  String get jsName => switch (this) {
    // Map the single custom name.
    Sensitivity.caseSensitivity => 'case',
    // All other cases implicitly use the enum's name (e.g., 'base', 'accent',
    // 'variant').
    _ => name,
  };
}

extension on CaseFirst {
  /// The JavaScript-compatible string representation of the case first option.
  String get jsName => switch (this) {
    // Map the custom name 'localeDependent' to 'false'.
    CaseFirst.localeDependent => 'false',
    // All other cases implicitly use the enum's name (e.g., 'upper', 'lower').
    _ => name,
  };
}
