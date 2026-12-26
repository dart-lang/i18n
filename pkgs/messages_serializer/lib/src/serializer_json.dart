// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:messages/messages.dart';

/// Serializes [Message]s into the compact JSON format v1 read by
/// `MessageBundle.fromJson`.
class JsonSerializer {
  const JsonSerializer();

  String get extension => '.json';

  /// Encodes [messages] as `[1, locale, hash, ...messages]`.
  ///
  /// When [keepOnly] is provided, indices not in [keepOnly] are written as
  /// `null` so that kept messages keep their original positional indices.
  String serialize(
    String hash,
    String locale,
    List<Message?> messages, [
    Set<int>? keepOnly,
  ]) {
    final result = <Object?>[
      MessageBundle.formatVersion,
      locale,
      hash,
      for (var i = 0; i < messages.length; i++)
        if (keepOnly == null || keepOnly.contains(i))
          messages[i] == null ? null : _encodeMessage(messages[i]!)
        else
          null,
    ];
    return jsonEncode(result);
  }

  Object _encodeMessage(Message message) => switch (message) {
        StringMessage() => _encodeString(message),
        PluralMessage() => _encodePlural(message),
        SelectMessage() => _encodeSelect(message),
        CombinedMessage() => [
            CombinedMessage.type,
            for (final sub in message.messages) _encodeMessage(sub),
          ],
      };

  Object _encodeString(StringMessage message) {
    if (message.parts.isEmpty) return '';
    if (message.parts.length == 1 && message.parts[0] is String) {
      return message.parts[0] as String;
    }
    return [StringMessage.type, ...message.parts];
  }

  List<Object> _encodePlural(PluralMessage message) => [
        PluralMessage.type,
        message.argIndex,
        _encodeMessage(message.other),
        [
          for (final MapEntry(:key, :value) in message.exactCases.entries) ...[
            key,
            _encodeMessage(value),
          ],
          for (final MapEntry(:key, :value)
              in message.categoryCases.entries) ...[
            key.name,
            _encodeMessage(value),
          ],
        ],
      ];

  List<Object> _encodeSelect(SelectMessage message) => [
        SelectMessage.type,
        message.argIndex,
        _encodeMessage(message.other),
        {
          for (final MapEntry(:key, :value) in message.cases.entries)
            key: _encodeMessage(value),
        },
      ];
}
