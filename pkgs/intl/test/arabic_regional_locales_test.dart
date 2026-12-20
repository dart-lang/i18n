// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

library;

import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:intl/number_symbols_data.dart';
import 'package:intl/src/plural_rules.dart' as plural_rules;
import 'package:test/test.dart';

const _expectedCurrencies = <String, String>{
  'ar_AE': 'AED',
  'ar_BH': 'BHD',
  'ar_DJ': 'DJF',
  'ar_EH': 'MAD',
  'ar_ER': 'ERN',
  'ar_IL': 'ILS',
  'ar_IQ': 'IQD',
  'ar_JO': 'JOD',
  'ar_KM': 'KMF',
  'ar_KW': 'KWD',
  'ar_LB': 'LBP',
  'ar_LY': 'LYD',
  'ar_MA': 'MAD',
  'ar_MR': 'MRU',
  'ar_OM': 'OMR',
  'ar_PS': 'ILS',
  'ar_QA': 'QAR',
  'ar_SA': 'SAR',
  'ar_SD': 'SDG',
  'ar_SO': 'SOS',
  'ar_SS': 'SSP',
  'ar_SY': 'SYP',
  'ar_TD': 'XAF',
  'ar_TN': 'TND',
  'ar_YE': 'YER',
};

const _latinDigitLocales = {'ar_AE', 'ar_EH', 'ar_LY', 'ar_MA', 'ar_TN'};

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  group('Arabic regional locales', () {
    for (final entry in _expectedCurrencies.entries) {
      final locale = entry.key;
      final expectedCurrency = entry.value;
      final usesLatinDigits = _latinDigitLocales.contains(locale);

      test('$locale defaults to $expectedCurrency and expected digits', () {
        final symbols = numberFormatSymbols[locale];
        expect(symbols, isNotNull);
        expect(symbols!.DEF_CURRENCY_CODE, expectedCurrency);
        expect(symbols.ZERO_DIGIT, usesLatinDigits ? '0' : '\u0660');

        expect(compactNumberSymbols[locale], isNotNull);
        expect(
          plural_rules.pluralRules[locale],
          same(plural_rules.pluralRules['ar']),
        );
        expect(DateFormat.allLocalesWithSymbols(), contains(locale));

        final format = NumberFormat.simpleCurrency(locale: locale);
        expect(format.currencyName, expectedCurrency);
        expect(format.currencyName, isNot('EGP'));
        expect(
          format.currencySymbol,
          format.simpleCurrencySymbol(expectedCurrency),
        );

        final formatted = format.format(1234.5);
        expect(formatted, contains(format.currencySymbol));
        expect(formatted, isNot(contains('E£')));
        if (usesLatinDigits) {
          expect(formatted, contains('1'));
          expect(formatted, isNot(contains('\u0661')));
        } else {
          expect(formatted, contains('\u0661'));
          expect(formatted, isNot(contains('1')));
        }
      });
    }
  });
}
