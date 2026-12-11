// Copyright (c) 2012, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:intl/find_locale.dart';
import 'package:intl/intl.dart';
import 'package:intl/locale.dart';
import 'package:intl/src/intl_helpers.dart' show canonicalizedSystemLocale;
import 'package:test/test.dart';

void main() {
  test('POSIX codesets are not part of the system locale', () {
    final locale = canonicalizedSystemLocale('en_AU.UTF-8');
    expect(Locale.parse(locale).toLanguageTag(), 'en-AU');
    expect(canonicalizedSystemLocale('ko_KR.EUC-KR'), 'ko_KR');
    expect(
      canonicalizedSystemLocale('C.UTF-8'),
      canonicalizedSystemLocale('C'),
    );
  });

  test('Removing a codeset preserves locale modifiers', () {
    expect(canonicalizedSystemLocale('sr_RS.UTF-8@latin'), 'sr_RS@latin');
    expect(canonicalizedSystemLocale('de_DE@x=a.b'), 'de_DE@x=a.b');
  });

  test('Find system locale in browser', () {
    // TODO (alanknight): This only verifies that we found some locale. We
    // should find a way to force the system locale before the test is run
    // and then verify that it's actually the correct value.
    Intl.systemLocale = 'xx_YY';
    var callback = expectAsync0(verifyLocale);
    findSystemLocale().then((value) => callback());
  });
}

void verifyLocale() {
  expect(Intl.systemLocale, isNot(equals('xx_YY')));
  // Allow either en_US or just en type locales. Windows in particular may
  // give us just ru for ru_RU
  var pattern = RegExp(r'\w\w_[A-Z0-9]+');
  var shortPattern = RegExp(r'\w\w');
  var match = pattern.hasMatch(Intl.systemLocale);
  var shortMatch = shortPattern.hasMatch(Intl.systemLocale);
  expect(match || shortMatch, isTrue);
}
