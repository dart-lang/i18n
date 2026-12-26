// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:intl4x/locale.dart';
import 'package:intl4x/src/locale/platform_locale_name.dart';
import 'package:test/test.dart';

void main() {
  const cases = {
    // Linux and Android: POSIX locale names from `LANG`.
    'en_US': 'en-US',
    'en_US.UTF-8': 'en-US',
    'en_AU.UTF-8': 'en-AU',
    'de_DE@euro': 'de-DE-u-cu-eur',
    'de_DE@EURO': 'de-DE-u-cu-eur',
    'de_DE.ISO-8859-15@euro': 'de-DE-u-cu-eur',
    'sr_RS@latin': 'sr-Latn-RS',
    'sr_RS@Latin': 'sr-Latn-RS',
    'sr_RS.UTF-8@latin': 'sr-Latn-RS',
    'sr_Latn_RS@latin': 'sr-Latn-RS',
    'sr_Cyrl_RS@latin': 'sr-Latn-RS',
    'sl_1994@latin': 'sl-Latn-1994',
    'uz_UZ.UTF-8@cyrillic': 'uz-Cyrl-UZ',
    'sd_IN@devanagari': 'sd-Deva-IN',
    'C': 'und',
    'C.UTF-8': 'und',
    'POSIX': 'und',
    '': 'und',
    // Windows: `GetUserDefaultLocaleName`.
    'en-US': 'en-US',
    'sr-Latn-RS': 'sr-Latn-RS',
    'zh-Hant-TW': 'zh-Hant-TW',
    'de-DE_phoneb': 'de-DE-u-co-phonebk',
    'es-ES_tradnl': 'es-ES-u-co-trad',
    'zh-CN_stroke': 'zh-CN-u-co-stroke',
    'zh-TW_pronun': 'zh-TW-u-co-zhuyin',
    'ja-JP_radstr': 'ja-JP-u-co-unihan',
    'hu-HU_technl': 'hu-HU',
    'hu-HU_tchncl': 'hu-HU',
    'ka-GE_modern': 'ka-GE',
    // macOS and iOS: preferred language, or a `CFLocale` identifier.
    'zh-Hans-CN': 'zh-Hans-CN',
    'en-DE': 'en-DE',
    'zh_Hant_TW': 'zh-Hant-TW',
    'en-US-u-ca-japanese': 'en-US-u-ca-japanese',
    'en_US@calendar=japanese': 'en-US-u-ca-japanese',
    'en_US@rg=dezzzz': 'en-US-u-rg-dezzzz',
    'th_TH@calendar=buddhist;numbers=thai': 'th-TH-u-ca-buddhist-nu-thai',
    // Keys are sorted, and legacy keyword names and values are mapped.
    'en_GB@hours=h23;calendar=gregorian;measure=imperial':
        'en-GB-u-ca-gregory-hc-h23-ms-uksystem',
    'en_US@measure=us': 'en-US-u-ms-ussystem',
    'en_GB@measure=uk': 'en-GB-u-ms-uksystem',
    'de_DE@collation=phonebook;currency=EUR': 'de-DE-u-co-phonebk-cu-eur',
    'ar_SA@calendar=islamic-umalqura': 'ar-SA-u-ca-islamic-umalqura',
    'en_US@fw=mon': 'en-US-u-fw-mon',
    'en_US@colnumeric=yes': 'en-US-u-kn-true',
    // Invalid values and unknown keywords are dropped.
    'en_US@timezone=America/New_York': 'en-US',
    'en_US@unknownkeyword=value;calendar=hebrew': 'en-US-u-ca-hebrew',
    // Legacy POSIX variant converts to `-u-va-posix`.
    'en_US_POSIX': 'en-US-u-va-posix',
    // Mixed separators.
    'en_US-POSIX': 'en-US-u-va-posix',
    'en-US_POSIX': 'en-US-u-va-posix',
    'sr_Latn-RS': 'sr-Latn-RS',
    'zh-Hans_CN': 'zh-Hans-CN',
    'sr-Latn_RS': 'sr-Latn-RS',
  };

  group('platformLocaleNameToBcp47', () {
    for (final MapEntry(key: localeName, value: expected) in cases.entries) {
      test('"$localeName" -> "$expected"', () {
        final tag = platformLocaleNameToBcp47(localeName);
        expect(tag, expected);
        expect(() => Locale.parse(tag), returnsNormally);
      });
    }

    test('POSIX variant parses identically as -u-va-posix', () {
      expect(
        Locale.parse(platformLocaleNameToBcp47('en_US_POSIX')).toLanguageTag(),
        'en-US-u-va-posix',
      );
    });

    test('line terminators in the modifier do not throw', () {
      const cases = {
        'de_DE@euro\n': 'de-DE',
        'sr_RS@\nlatin': 'sr-RS',
        'en_US.UTF-8@calendar=japanese\r\n': 'en-US-u-ca-japanese',
        'en_US@calendar=japanese;\nhours=h23': 'en-US-u-ca-japanese-hc-h23',
      };
      for (final MapEntry(key: localeName, value: expected) in cases.entries) {
        final tag = platformLocaleNameToBcp47(localeName);
        expect(tag, expected, reason: 'for "$localeName"');
        expect(() => Locale.parse(tag), returnsNormally);
      }
    });
  });
}
