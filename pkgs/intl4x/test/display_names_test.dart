// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:checks/checks.dart';
import 'package:intl4x/display_names.dart';
import 'package:test/scaffolding.dart';

import '../example/docs/display_names.dart' as doc_examples;
import 'utils.dart';

void main() {
  testWithFormatting('doc examples', doc_examples.main);

  testWithFormatting('basic', () {
    check(
      DisplayNames(
        locale: Locale.parse('en-US'),
      ).ofLocale(Locale.parse('de-DE')),
    ).equals('German (Germany)');
  });

  group('language', () {
    String ofLocale(Locale locale, Locale language) =>
        DisplayNames(locale: locale, style: Style.long).ofLocale(language);
    final en = Locale.parse('en');
    final fr = Locale.parse('fr');
    final de = Locale.parse('de');
    final zh = Locale.parse('zh-Hant');
    testWithFormatting('French', () {
      check(ofLocale(en, fr)).equals('French');
    });
    testWithFormatting('German', () {
      check(ofLocale(en, de)).equals('German');
    });
    testWithFormatting('French Canada', () {
      check(ofLocale(en, Locale.parse('fr-CA'))).equals('Canadian French');
    });
    testWithFormatting('Trad Chinese', () {
      check(ofLocale(en, zh)).equals('Traditional Mandarin Chinese');
    }, tags: ['ecmaUnsupported']);
    testWithFormatting('US English', () {
      check(ofLocale(en, Locale.parse('en-US'))).equals('American English');
    });
    testWithFormatting('Taiwan Chinese', () {
      check(
        ofLocale(en, Locale.parse('zh-TW')),
      ).equals('Mandarin Chinese (Taiwan)');
    }, tags: ['ecmaUnsupported']);
    testWithFormatting('French Chinese', () {
      check(ofLocale(zh, fr)).equals('法文');
    });
    testWithFormatting('Chinese', () {
      check(ofLocale(zh, Locale.parse('zh'))).equals('中文');
    });
    testWithFormatting('German chinese', () {
      check(ofLocale(zh, de)).equals('德文');
    });
  });

  testWithFormatting('language with languageDisplay', () {
    String languageWith(LanguageDisplay display) => DisplayNames(
      locale: Locale.parse('en'),
      languageDisplay: display,
    ).ofLocale(Locale.parse('en-GB'));

    check(languageWith(LanguageDisplay.dialect)).equals('British English');
    check(
      languageWith(LanguageDisplay.standard),
    ).equals('English (United Kingdom)');
  });

  testWithFormatting('region', () {
    String regionNames(Locale locale, String region) =>
        DisplayNames(locale: locale).ofRegion(region);

    final en = Locale.parse('en');
    check(regionNames(en, '419')).equals('Latin America');
    check(regionNames(en, 'BZ')).equals('Belize');
    check(regionNames(en, 'US')).equals('United States');
    check(regionNames(en, 'BA')).equals('Bosnia & Herzegovina');
    check(regionNames(en, 'MM')).equals('Myanmar (Burma)');

    final zh = Locale.parse('zh-Hant');
    check(regionNames(zh, '419')).equals('拉丁美洲');
    check(regionNames(zh, 'BZ')).equals('貝里斯');
    check(regionNames(zh, 'US')).equals('美國');
    check(regionNames(zh, 'BA')).equals('波士尼亞與赫塞哥維納');
    check(regionNames(zh, 'MM')).equals('緬甸');

    final es = Locale.parse('es-419');
    check(regionNames(es, 'DE')).equals('Alemania');
  });
}
