// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:intl/intl.dart' as old_intl;
import 'package:messages/messages.dart';
import 'package:messages_serializer/messages_serializer.dart';
import 'package:test/test.dart';

PluralCategory intlPluralRule(num count, String locale) =>
    old_intl.Intl.pluralLogic(
      count,
      zero: PluralCategory.zero,
      one: PluralCategory.one,
      two: PluralCategory.two,
      few: PluralCategory.few,
      many: PluralCategory.many,
      other: PluralCategory.other,
      locale: locale,
    );

final stringMessage = StringMessage.literal('Hello World');
const interpolatedMessage = StringMessage([0, ' meets ', 1]);

final combinedMessage = CombinedMessage([
  StringMessage.literal('First '),
  StringMessage.literal('Second'),
]);

final pluralMessage = PluralMessage(
  argIndex: 0,
  exactCases: {1: StringMessage.literal('oneNumber case')},
  categoryCases: {
    PluralCategory.two: StringMessage.literal('twoWord case'),
    PluralCategory.few: StringMessage.literal('few case'),
    PluralCategory.many: StringMessage.literal('many case'),
  },
  other: StringMessage.literal('Other case'),
);

final selectMessage = SelectMessage(
  argIndex: 0,
  cases: {
    'case1': StringMessage.literal('Case1'),
    'case2': StringMessage.literal('Case2'),
  },
  other: StringMessage.literal('Other'),
);

void main() {
  test('Serialize partially preserves original indices', () {
    final messages = [
      stringMessage,
      combinedMessage,
      pluralMessage,
      selectMessage,
    ];
    final serialized =
        const JsonSerializer().serialize('hash', 'en', messages, {1, 3});
    final bundle = MessageBundle.fromJson(
      serialized,
      expectedHash: 'hash',
      pluralRule: intlPluralRule,
    );
    expect(bundle.messageAt(0), isNull);
    expect(bundle.format(1), 'First Second');
    expect(bundle.messageAt(2), isNull);
    expect(bundle.format(3, ['case1']), 'Case1');
  });

  test('First serialize, then deserialize again', () {
    final messages = [
      stringMessage,
      interpolatedMessage,
      combinedMessage,
      pluralMessage,
      selectMessage,
    ];
    const hash = 'testhash';
    const locale = 'de_DE';
    final serialized = const JsonSerializer().serialize(hash, locale, messages);
    final bundle = MessageBundle.fromJson(
      serialized,
      expectedHash: hash,
      pluralRule: intlPluralRule,
    );

    expect(bundle.hash, hash);
    expect(bundle.locale, locale);
    expect(bundle.length, messages.length);
    expect(bundle.format(0), 'Hello World');
    expect(bundle.format(1, ['Ada', 'Charles']), 'Ada meets Charles');
    expect(bundle.format(2), 'First Second');
    expect(bundle.format(3, [1]), 'oneNumber case');
    expect(bundle.format(3, [5]), 'Other case');
    expect(bundle.format(4, ['case2']), 'Case2');
    expect(bundle.format(4, ['other']), 'Other');
  });
}
