// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:messages/messages.dart';

import 'icu_message_parser.dart';
import 'message_parser.dart';

class SelectParser {
  SelectMessage parse(Node node, List<String> arguments) {
    final identifier = node.children
        .firstWhere((element) => element.type == ST.identifier)
        .value!;
    if (!arguments.contains(identifier)) arguments.add(identifier);

    final parts = node.children
        .firstWhere((element) => element.type == ST.selectParts)
        .children;
    final cases = <String, Message>{};
    Message? other;
    for (final part
        in parts.where((element) => element.type == ST.selectPart)) {
      final key = part.children[0].value!;
      final parsed = MessageParser.parseNode(
        part.children.firstWhere((element) => element.type == ST.message),
        arguments,
      )!;
      if (key == 'other') {
        other = parsed;
      } else {
        cases[key] = parsed;
      }
    }
    if (other == null) {
      throw const FormatException('Missing "other" case in select message.');
    }
    return SelectMessage(
      argIndex: arguments.indexOf(identifier),
      cases: cases,
      other: other,
    );
  }
}
