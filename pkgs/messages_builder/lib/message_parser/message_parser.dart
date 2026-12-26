// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:messages/messages.dart';

import '../parameterized_message.dart';
import '../placeholder.dart';
import 'icu_message_parser.dart';
import 'plural_parser.dart';
import 'select_parser.dart';

class MessageParser {
  static ParameterizedMessage parse(
    String debugString,
    String fileContents,
    String name,
  ) {
    final node = Parser(name, debugString, fileContents).parse();
    final arguments = <String>[];
    final message = parseNode(node, arguments) ?? StringMessage.literal('');
    final placeholders = arguments.map(Placeholder.new).toList();
    return ParameterizedMessage(message, name, placeholders);
  }

  static Message? parseNode(Node node, List<String> arguments) {
    final submessages = <Message>[];

    // The text and placeholders since the last plural or select, combined into
    // a single [StringMessage].
    final parts = <Object>[];
    final text = StringBuffer();
    void flushText() {
      if (text.isNotEmpty) {
        parts.add(text.toString());
        text.clear();
      }
    }

    void flushStringMessage() {
      flushText();
      if (parts.isNotEmpty) {
        submessages.add(StringMessage([...parts]));
        parts.clear();
      }
    }

    for (final child in node.children) {
      switch (child.type) {
        case ST.string:
          text.write(child.value!);
        case ST.pluralExpr:
          flushStringMessage();
          submessages.add(PluralParser().parse(child, arguments));
        case ST.placeholderExpr:
          flushText();
          final identifier = child.children
              .firstWhere((element) => element.type == ST.identifier)
              .value!;
          if (!arguments.contains(identifier)) {
            arguments.add(identifier);
          }
          parts.add(arguments.indexOf(identifier));
        case ST.selectExpr:
          flushStringMessage();
          submessages.add(SelectParser().parse(child, arguments));
        default:
          break;
      }
    }
    flushStringMessage();

    return switch (submessages) {
      [] => null,
      [final message] => message,
      _ => CombinedMessage(submessages),
    };
  }
}
