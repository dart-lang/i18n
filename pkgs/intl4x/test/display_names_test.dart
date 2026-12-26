// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:intl4x/display_names.dart';
import 'package:test/test.dart';

import '../example/docs/display_names.dart' as doc_examples;
import 'utils.dart';

void main() {
  testWithFormatting('doc examples', doc_examples.main);

  testWithFormatting('basic', () {
    expect(
      DisplayNames.locale(locale: Locale.parse('en-US'))
          .of(Locale.parse('de-DE')),
      'German (Germany)',
    );
  });

  group('language', () {
    String ofLocale(Locale locale, Locale language) =>
        DisplayNames.locale(locale: locale, style: Style.long).of(language);
    final en = Locale.parse('en');
    final fr = Locale.parse('fr');
    final de = Locale.parse('de');
    final zh = Locale.parse('zh-Hant');
    testWithFormatting('French', () {
      expect(ofLocale(en, fr), 'French');
    });
    testWithFormatting('German', () {
      expect(ofLocale(en, de), 'German');
    });
    testWithFormatting('French Canada', () {
      expect(ofLocale(en, Locale.parse('fr-CA')), 'Canadian French');
    });
    testWithFormatting('Trad Chinese', () {
      expect(ofLocale(en, zh), 'Traditional Mandarin Chinese');
    }, tags: ['ecmaUnsupported']);
    testWithFormatting('US English', () {
      expect(ofLocale(en, Locale.parse('en-US')), 'American English');
    });
    testWithFormatting('Taiwan Chinese', () {
      expect(ofLocale(en, Locale.parse('zh-TW')), 'Mandarin Chinese (Taiwan)');
    }, tags: ['ecmaUnsupported']);
    testWithFormatting('French Chinese', () {
      expect(ofLocale(zh, fr), '法文');
    });
    testWithFormatting('Chinese', () {
      expect(ofLocale(zh, Locale.parse('zh')), '中文');
    });
    testWithFormatting('German chinese', () {
      expect(ofLocale(zh, de), '德文');
    });
    testWithFormatting('unknown language falls back to code', () {
      expect(ofLocale(en, Locale.parse('qaa')), 'qaa');
    });
    testWithFormatting('locale with Unicode and private-use extensions', () {
      expect(
        ofLocale(en, Locale.parse('de-DE-u-ca-gregory')),
        'German (Germany)',
      );
      expect(ofLocale(en, Locale.parse('en-US-u-hc-h23')), 'American English');
      expect(ofLocale(en, Locale.parse('en-US-x-priv')), 'American English');
      // Variant subtags before the extension are preserved (Chrome trims the
      // localized variant name to 'FONIPA', while ICU4X/Node use 'IPA
      // Phonetics').
      final fonipa = ofLocale(en, Locale.parse('en-US-fonipa'));
      expect(fonipa, isNot('American English'));
      expect(ofLocale(en, Locale.parse('en-US-fonipa-u-ca-gregory')), fonipa);
    });
  });

  testWithFormatting('language with languageDisplay', () {
    String languageWith(LanguageDisplay display) => DisplayNames.locale(
      locale: Locale.parse('en'),
      languageDisplay: display,
    ).of(Locale.parse('en-GB'));

    expect(languageWith(LanguageDisplay.dialect), 'British English');
    expect(languageWith(LanguageDisplay.standard), 'English (United Kingdom)');
  });

  testWithFormatting('region', () {
    final en = DisplayNames.region(locale: Locale.parse('en'));
    expect(en.of('419'), 'Latin America');
    expect(en.of('BZ'), 'Belize');
    expect(en.of('US'), 'United States');
    expect(en.of('BA'), 'Bosnia & Herzegovina');
    expect(en.of('MM'), 'Myanmar (Burma)');

    final zh = DisplayNames.region(locale: Locale.parse('zh-Hant'));
    expect(zh.of('419'), '拉丁美洲');
    expect(zh.of('BZ'), '貝里斯');
    expect(zh.of('US'), '美國');
    expect(zh.of('BA'), '波士尼亞與赫塞哥維納');
    expect(zh.of('MM'), '緬甸');

    final es = DisplayNames.region(locale: Locale.parse('es-419'));
    expect(es.of('DE'), 'Alemania');
  });

  testWithFormatting('region with style', () {
    final shortEn = DisplayNames.region(
      locale: Locale.parse('en'),
      style: Style.short,
    );
    expect(shortEn.of('GB'), 'UK');
    expect(shortEn.of('BA'), 'Bosnia');
  });

  testWithFormatting('unknown region falls back to code', () {
    final en = DisplayNames.region(locale: Locale.parse('en'));
    expect(en.of('QM'), 'QM');
    expect(en.of('qm'), 'qm');
  });

  testWithFormatting('invalid region code throws ArgumentError', () {
    final en = DisplayNames.region(locale: Locale.parse('en'));
    for (final invalid in ['invalid', '1234', '']) {
      expect(() => en.of(invalid), throwsArgumentError);
    }
  });

  test('in test mode returns placeholder without withFormatting', () {
    final en = Locale.parse('en-US');
    expect(
      DisplayNames.locale(locale: en).of(Locale.parse('de-DE')),
      'de-DE//en-US',
    );
    expect(DisplayNames.region(locale: en).of('US'), 'US//en-US');
  });
}
