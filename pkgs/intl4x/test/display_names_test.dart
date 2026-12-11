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
      DisplayNames.locale(locale: Locale.parse('en-US'))
          .of(Locale.parse('de-DE')),
    ).equals('German (Germany)');
  });

  group('language', () {
    String ofLocale(Locale locale, Locale language) =>
        DisplayNames.locale(locale: locale, style: Style.long).of(language);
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
      check(ofLocale(en, Locale.parse('zh-TW')))
          .equals('Mandarin Chinese (Taiwan)');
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
    testWithFormatting('unknown language falls back to code', () {
      check(ofLocale(en, Locale.parse('qaa'))).equals('qaa');
    });
  });

  testWithFormatting('language with languageDisplay', () {
    String languageWith(LanguageDisplay display) => DisplayNames.locale(
      locale: Locale.parse('en'),
      languageDisplay: display,
    ).of(Locale.parse('en-GB'));

    check(languageWith(LanguageDisplay.dialect)).equals('British English');
    check(languageWith(LanguageDisplay.standard))
        .equals('English (United Kingdom)');
  });

  testWithFormatting('region', () {
    final en = DisplayNames.region(locale: Locale.parse('en'));
    check(en.of('419')).equals('Latin America');
    check(en.of('BZ')).equals('Belize');
    check(en.of('US')).equals('United States');
    check(en.of('BA')).equals('Bosnia & Herzegovina');
    check(en.of('MM')).equals('Myanmar (Burma)');

    final zh = DisplayNames.region(locale: Locale.parse('zh-Hant'));
    check(zh.of('419')).equals('拉丁美洲');
    check(zh.of('BZ')).equals('貝里斯');
    check(zh.of('US')).equals('美國');
    check(zh.of('BA')).equals('波士尼亞與赫塞哥維納');
    check(zh.of('MM')).equals('緬甸');

    final es = DisplayNames.region(locale: Locale.parse('es-419'));
    check(es.of('DE')).equals('Alemania');
  });

  testWithFormatting('region with style', () {
    final shortEn = DisplayNames.region(
      locale: Locale.parse('en'),
      style: Style.short,
    );
    check(shortEn.of('GB')).equals('UK');
    check(shortEn.of('BA')).equals('Bosnia');
  });

  testWithFormatting('unknown region falls back to code', () {
    final en = DisplayNames.region(locale: Locale.parse('en'));
    check(en.of('QM')).equals('QM');
    check(en.of('qm')).equals('qm');
  });

  test('in test mode returns placeholder without withFormatting', () {
    final en = Locale.parse('en-US');
    check(DisplayNames.locale(locale: en).of(Locale.parse('de-DE')))
        .equals('de-DE//en-US');
    check(DisplayNames.region(locale: en).of('US')).equals('US//en-US');
  });
}
