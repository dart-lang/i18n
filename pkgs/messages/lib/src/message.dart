// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'plural_rule.dart';

/// A localized message that can be formatted with positional arguments.
sealed class Message {
  const Message();

  /// Formats this message with [args] for [locale].
  ///
  /// Uses [pluralRule] to select CLDR plural categories when formatting a
  /// [PluralMessage]. When [cleaner] is provided, it is applied to each literal
  /// text segment without modifying interpolated arguments.
  String format(
    List<Object?> args, {
    required String locale,
    required PluralRule pluralRule,
    String Function(String)? cleaner,
  });
}

/// A message made of literal [String] segments and [int] argument indices.
final class StringMessage extends Message {
  final List<Object> parts;

  const StringMessage(this.parts);

  StringMessage.literal(String value) : parts = [value];

  static const int type = 0;

  @override
  String format(
    List<Object?> args, {
    required String locale,
    required PluralRule pluralRule,
    String Function(String)? cleaner,
  }) {
    if (parts.length == 1 && parts[0] is String) {
      final value = parts[0] as String;
      return cleaner?.call(value) ?? value;
    }
    final buffer = StringBuffer();
    for (final part in parts) {
      if (part is String) {
        buffer.write(cleaner?.call(part) ?? part);
      } else {
        buffer.write(args[part as int]);
      }
    }
    return buffer.toString();
  }
}

/// A pluralized message selecting by exact numeric match first, then by CLDR
/// plural category, falling back to [other].
final class PluralMessage extends Message {
  final int argIndex;
  final Map<int, Message> exactCases;
  final Map<PluralCategory, Message> categoryCases;
  final Message other;

  const PluralMessage({
    required this.argIndex,
    required this.other,
    this.exactCases = const {},
    this.categoryCases = const {},
  });

  static const int type = 1;

  @override
  String format(
    List<Object?> args, {
    required String locale,
    required PluralRule pluralRule,
    String Function(String)? cleaner,
  }) {
    final count = args[argIndex] as num;
    final message =
        exactCases[count] ?? categoryCases[pluralRule(count, locale)] ?? other;
    return message.format(
      args,
      locale: locale,
      pluralRule: pluralRule,
      cleaner: cleaner,
    );
  }
}

/// A message switching on a string case, falling back to [other].
final class SelectMessage extends Message {
  final int argIndex;
  final Map<String, Message> cases;
  final Message other;

  const SelectMessage({
    required this.argIndex,
    required this.cases,
    required this.other,
  });

  static const int type = 2;

  @override
  String format(
    List<Object?> args, {
    required String locale,
    required PluralRule pluralRule,
    String Function(String)? cleaner,
  }) {
    final message = cases[args[argIndex]] ?? other;
    return message.format(
      args,
      locale: locale,
      pluralRule: pluralRule,
      cleaner: cleaner,
    );
  }
}

/// A sequence of submessages concatenated in order.
final class CombinedMessage extends Message {
  final List<Message> messages;

  const CombinedMessage(this.messages);

  static const int type = 3;

  @override
  String format(
    List<Object?> args, {
    required String locale,
    required PluralRule pluralRule,
    String Function(String)? cleaner,
  }) {
    final buffer = StringBuffer();
    for (final message in messages) {
      buffer.write(
        message.format(
          args,
          locale: locale,
          pluralRule: pluralRule,
          cleaner: cleaner,
        ),
      );
    }
    return buffer.toString();
  }
}
