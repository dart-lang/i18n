// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:checks/checks.dart';
import 'package:intl4x/datetime_format.dart';
import 'package:test/scaffolding.dart';

void main() {
  group('Locale', () {
    test('parse and toLanguageTag', () {
      final locale = Locale.parse('en-US');
      check(locale.toLanguageTag()).equals('en-US');
      check(locale.toString()).equals('en-US');
    });

    test('parse accepts underscore separators', () {
      final enUS = Locale.parse('en_US');
      check(enUS).equals(Locale.parse('en-US'));
      check(enUS.toLanguageTag()).equals('en-US');
      check(enUS.language).equals('en');
      check(enUS.region).equals('US');
      check(enUS.script).isNull;

      final zhHansCN = Locale.parse('zh_Hans_CN');
      check(zhHansCN).equals(Locale.parse('zh-Hans-CN'));
      check(zhHansCN.toLanguageTag()).equals('zh-Hans-CN');
      check(zhHansCN.language).equals('zh');
      check(zhHansCN.script).equals('Hans');
      check(zhHansCN.region).equals('CN');

      final mixed = Locale.parse('zh_Hans-CN');
      check(mixed).equals(Locale.parse('zh-Hans-CN'));

      final withExtension = Locale.parse('en_US_u_ca_buddhist');
      check(withExtension)
          .equals(Locale.parse('en-US').withCalendar(Calendar.buddhist));
    });

    test('parse throws FormatException on invalid input', () {
      const invalidLocales = [
        '',
        'en__US',
        '_en',
        'en_',
        '123',
        'en_US.UTF-8',
        'invalid_locale_tag',
      ];
      for (final invalid in invalidLocales) {
        check(
              () => Locale.parse(invalid),
              because: 'Expected FormatException for "$invalid"',
            )
            .throws<FormatException>()
            .has('source', (e) => e.source)
            .equals(invalid);
      }
    });

    test('tryParse', () {
      check(Locale.tryParse('en-US')).equals(Locale.parse('en-US'));
      check(Locale.tryParse('en_US')).equals(Locale.parse('en-US'));
      check(Locale.tryParse('zh_Hans_CN')).equals(Locale.parse('zh-Hans-CN'));

      check(Locale.tryParse('')).isNull;
      check(Locale.tryParse('en__US')).isNull;
      check(Locale.tryParse('_en')).isNull;
      check(Locale.tryParse('en_')).isNull;
      check(Locale.tryParse('123')).isNull;
      check(Locale.tryParse('en_US.UTF-8')).isNull;
      check(Locale.tryParse('invalid_locale_tag')).isNull;
    });

    test('toLanguageTag', () {
      final locale = Locale.parse('de-DE');
      check(locale.toLanguageTag()).equals('de-DE');
    });

    test('withCalendar', () {
      final locale = Locale.parse('en-US').withCalendar(Calendar.buddhist);
      check(locale.toLanguageTag()).equals('en-US-u-ca-buddhist');
    });

    test('withNumberingSystem', () {
      final locale = Locale.parse('en-US')
          .withNumberingSystem(NumberingSystem.arabic);
      check(locale.toLanguageTag()).equals('en-US-u-nu-arab');
    });

    test('withClockStyle', () {
      final locale = Locale.parse('en-US')
          .withClockStyle(ClockStyle.oneToTwelve);
      check(locale.toLanguageTag()).equals('en-US-u-hc-h12');
    });

    test('subtag getters (language, region, script)', () {
      final enUS = Locale.parse('en-US');
      check(enUS.language).equals('en');
      check(enUS.region).equals('US');
      check(enUS.script).isNull;

      final zhHantTW = Locale.parse('zh-Hant-TW');
      check(zhHantTW.language).equals('zh');
      check(zhHantTW.script).equals('Hant');
      check(zhHantTW.region).equals('TW');

      final srLatn = Locale.parse('sr-Latn');
      check(srLatn.language).equals('sr');
      check(srLatn.script).equals('Latn');
      check(srLatn.region).isNull;

      final de = Locale.parse('de');
      check(de.language).equals('de');
      check(de.region).isNull;
      check(de.script).isNull;
    });

    test('equality and hashCode', () {
      final a1 = Locale.parse('en-US');
      final a2 = Locale.parse('en-US');
      final b = Locale.parse('en-GB');

      check(a1).equals(a2);
      check(a1.hashCode).equals(a2.hashCode);
      check(a1).not(.it()..equals(b));
    });

    test('maximized', () {
      final en = Locale.parse('en');
      final enMax = en.maximized;
      check(enMax.toLanguageTag()).equals('en-Latn-US');
      check(enMax.language).equals('en');
      check(enMax.script).equals('Latn');
      check(enMax.region).equals('US');
      // Original locale is not mutated
      check(en.toLanguageTag()).equals('en');

      final zh = Locale.parse('zh');
      check(zh.maximized.toLanguageTag()).equals('zh-Hans-CN');

      final sr = Locale.parse('sr');
      check(sr.maximized.toLanguageTag()).equals('sr-Cyrl-RS');
    });

    test('minimized', () {
      final enLatnUS = Locale.parse('en-Latn-US');
      final enMin = enLatnUS.minimized;
      check(enMin.toLanguageTag()).equals('en');
      check(enMin.language).equals('en');
      check(enMin.script).isNull;
      check(enMin.region).isNull;
      // Original locale is not mutated
      check(enLatnUS.toLanguageTag()).equals('en-Latn-US');

      final zhHansCN = Locale.parse('zh-Hans-CN');
      check(zhHansCN.minimized.toLanguageTag()).equals('zh');

      final zhHantTW = Locale.parse('zh-Hant-TW');
      check(zhHantTW.minimized.toLanguageTag()).equals('zh-TW');

      final withExtension = Locale.parse('en-Latn-US-u-ca-buddhist');
      check(withExtension.minimized.toLanguageTag()).equals('en-u-ca-buddhist');
    });

    test('canonicalized', () {
      final enUS = Locale.parse('en-US');
      check(enUS.canonicalized.toLanguageTag()).equals('en-US');

      final indonesian = Locale.parse('in');
      check(indonesian.canonicalized.toLanguageTag()).equals('id');
      // On native (ICU4X), parsing does not canonicalize, so the original
      // locale is not mutated and stays 'in'. On web, ECMA Intl.Locale
      // canonicalizes at construction time.
      if (!const bool.fromEnvironment('dart.library.js_interop')) {
        check(indonesian.toLanguageTag()).equals('in');
      }

      final hebrew = Locale.parse('iw');
      check(hebrew.canonicalized.toLanguageTag()).equals('he');

      final moldavian = Locale.parse('mo');
      check(moldavian.canonicalized.toLanguageTag()).equals('ro');

      final withExtension = Locale.parse('en-US-u-ca-buddhist');
      check(withExtension.canonicalized.toLanguageTag())
          .equals('en-US-u-ca-buddhist');
    });
  });
}
