// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:messages/messages.dart';

import 'icu_message_parser.dart';
import 'message_parser.dart';

const _categoryNames = {
  'zero': PluralCategory.zero,
  'one': PluralCategory.one,
  'two': PluralCategory.two,
  'few': PluralCategory.few,
  'many': PluralCategory.many,
};

class PluralParser {
  PluralMessage parse(Node node, List<String> arguments) {
    final identifier = node.children
        .firstWhere((element) => element.type == ST.identifier)
        .value!;

    if (!arguments.contains(identifier)) arguments.add(identifier);

    final parts = node.children
        .firstWhere((element) => element.type == ST.pluralParts)
        .children;

    final exactCases = <int, Message>{};
    final categoryCases = <PluralCategory, Message>{};
    Message? other;

    for (final part in parts) {
      final childMessage =
          part.children.firstWhere((e) => e.type == ST.message);
      final parsed = MessageParser.parseNode(childMessage, arguments);
      if (parsed == null) continue;

      if (part.children[0].type == ST.other) {
        other ??= parsed;
      } else if (part.children[0].type == ST.equalSign &&
          part.children[1].type == ST.number) {
        exactCases[int.parse(part.children[1].value!)] = parsed;
      } else if (part.children[0].type == ST.identifier) {
        final category = _categoryNames[part.children[0].value];
        if (category != null) {
          categoryCases[category] = parsed;
        }
      }
    }

    if (other == null) {
      throw const FormatException('Missing "other" case in plural message.');
    }

    return PluralMessage(
      argIndex: arguments.indexOf(identifier),
      exactCases: exactCases,
      categoryCases: categoryCases,
      other: other,
    );
  }
}
