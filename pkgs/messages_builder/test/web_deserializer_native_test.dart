// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:intl/intl.dart' as old_intl;
import 'package:messages/messages.dart';
import 'package:messages_builder/arb_parser.dart';
import 'package:messages_builder/parameterized_message.dart';
import 'package:messages_serializer/messages_serializer.dart';
import 'package:test/test.dart';

import 'testarb.arb.dart';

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

void main() {
  test('generateMessageFile from Object json', () {
    final message = StringMessage.literal('Hello World');
    final message1 = ParameterizedMessage(message, 'helloWorld', []);
    final messageList = <ParameterizedMessage>[message1];
    final buffer = const JsonSerializer()
        .serialize('', 'en', messageList.map((e) => e.message).toList());
    final bundle = MessageBundle.fromJson(buffer, pluralRule: intlPluralRule);
    expect(bundle.format(0), 'Hello World');
  });

  test('generateMessageFile from simple arb JSON', () {
    final arb = <String, dynamic>{
      '@@locale': 'en',
      'helloWorld': 'Hello World'
    };
    final parsed = ArbParser().parseMessageFile(arb);
    final buffer = const JsonSerializer()
        .serialize('', 'en', parsed.messages.map((e) => e.message).toList());
    final bundle = MessageBundle.fromJson(buffer, pluralRule: intlPluralRule);
    expect(bundle.format(0), 'Hello World');
  });

  test('generateMessageFile from simple arb JSON with placeholder', () {
    final arb = <String, dynamic>{
      '@@locale': 'en',
      'helloWorld': 'Hello {name}'
    };
    final parsed = ArbParser().parseMessageFile(arb);
    final buffer = const JsonSerializer()
        .serialize('', 'en', parsed.messages.map((e) => e.message).toList());
    final bundle = MessageBundle.fromJson(buffer, pluralRule: intlPluralRule);
    expect((bundle.messageAt(0) as StringMessage).parts, ['Hello ', 0]);
    expect(bundle.format(0, ['Ada']), 'Hello Ada');
  });

  test('generateMessageFile from simple arb JSON with only placeholders', () {
    final arb = <String, dynamic>{
      '@@locale': 'en',
      'helloWorld': '{greeting}{space}{name}'
    };
    final parsed = ArbParser().parseMessageFile(arb);
    final buffer = const JsonSerializer()
        .serialize('', 'en', parsed.messages.map((e) => e.message).toList());
    final bundle = MessageBundle.fromJson(buffer, pluralRule: intlPluralRule);
    expect((bundle.messageAt(0) as StringMessage).parts, [0, 1, 2]);
    expect(bundle.format(0, ['Hi', ' ', 'Ada']), 'Hi Ada');
  });

  test('generateMessageFile from complex arb JSON', () {
    final arb = jsonDecode(arbFile) as Map<String, dynamic>;
    final parsed = ArbParser().parseMessageFile(arb);
    final buffer = const JsonSerializer()
        .serialize('', 'en', parsed.messages.map((e) => e.message).toList());
    final bundle = MessageBundle.fromJson(buffer, pluralRule: intlPluralRule);
    expect(bundle.format(2, ['female', 'b']), 'test One new message');
  });

  test('Key with spaces is not ok', () {
    final key = 'key with spaces';
    final message = ArbParser().parseMessage('Some message', null, key, 'id');
    expect(message.nameIsDartConform, false);
  });

  test('Key without spaces is ok', () {
    final key = 'key_without_spaces';
    final message = ArbParser().parseMessage('Some message', null, key, 'id');
    expect(message.nameIsDartConform, true);
  });
}
