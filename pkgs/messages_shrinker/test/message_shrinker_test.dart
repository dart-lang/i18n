// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:intl/intl.dart' as old_intl;
import 'package:messages/messages.dart';
import 'package:messages_builder/arb_parser.dart';
import 'package:messages_serializer/messages_serializer.dart';
import 'package:messages_shrinker/messages_shrinker.dart';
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

void main() {
  late String dataFileContents;
  late String dataFile;

  setUp(() {
    dataFileContents = readArbFileToDataFile();
    dataFile = 'test/testarb.json';
    File(dataFile).writeAsStringSync(dataFileContents);
  });

  String getMessage(int i, List<int> args) =>
      MessageBundle.fromJson(dataFileContents, pluralRule: intlPluralRule)
          .format(i, args);

  test('Shrink a json', () {
    const messageIndex = 1;
    final output =
        MessageShrinker().shrinkJson(dataFileContents, [messageIndex]);
    final bundle = MessageBundle.fromJson(output, pluralRule: intlPluralRule);
    final args = [2];
    expect(bundle.format(1, args), getMessage(messageIndex, args));
    expect(() => bundle.format(0), throwsStateError);
  });

  test(
    'Shrink a json with const from file',
    () {
      const outputFile = '/tmp/shrunkFile.json';
      MessageShrinker().shrink(
        dataFile,
        'test/const_files.json',
        outputFile,
      );

      final dataFileContentsShrunk = File(outputFile).readAsStringSync();
      expect(dataFileContentsShrunk.length, lessThan(dataFileContents.length));
      final bundle = MessageBundle.fromJson(
        dataFileContentsShrunk,
        pluralRule: intlPluralRule,
      );
      final args = [2];
      expect(bundle.format(1, args), getMessage(1, args));
    },
  );
}

String readArbFileToDataFile() {
  const path = 'test/testarb.arb';
  final arbFile = File(path).readAsStringSync();
  final arb = jsonDecode(arbFile) as Map<String, dynamic>;
  final parsed = ArbParser().parseMessageFile(arb);
  return const JsonSerializer()
      .serialize('', 'en', parsed.messages.map((e) => e.message).toList());
}
