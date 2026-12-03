// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'message.dart';
import 'plural_rule.dart';

/// A decoded bundle of messages for a single [locale].
///
/// Messages are decoded lazily from the parsed JSON array on first access.
class MessageBundle {
  /// The JSON wire format version supported by this library.
  static const int formatVersion = 1;
  static const int _preambleLength = 3;

  /// The locale identifier of the messages in this bundle (for example `'en'`
  /// or `'de_DE'`).
  final String locale;

  /// The 8-character template hash shared across all locales of this bundle.
  final String hash;
  final List<Object?> _rawMessages;
  final List<Message?> _cache;
  final PluralRule _pluralRule;

  MessageBundle._({
    required this.locale,
    required this.hash,
    required List<Object?> rawMessages,
    required PluralRule pluralRule,
  })  : _rawMessages = rawMessages,
        _cache = List<Message?>.filled(rawMessages.length, null),
        _pluralRule = pluralRule;

  /// Parses a JSON message data file produced by `messages_serializer`.
  ///
  /// Throws a [FormatException] if the payload version is unsupported or
  /// malformed, and an [ArgumentError] if [expectedHash] does not match [hash].
  factory MessageBundle.fromJson(
    String data, {
    String? expectedHash,
    PluralRule pluralRule = defaultPluralRule,
  }) {
    final decoded = jsonDecode(data);
    if (decoded is! List || decoded.length < _preambleLength) {
      throw const FormatException('Invalid message bundle format.');
    }
    final version = decoded[0];
    if (version != formatVersion) {
      throw FormatException(
        'Unsupported message bundle version $version '
        '(expected $formatVersion).',
      );
    }
    final locale = decoded[1] as String;
    final hash = decoded[2] as String;
    if (expectedHash != null && hash != expectedHash) {
      throw ArgumentError(
        'Message bundle for locale "$locale" has hash "$hash", '
        'expected "$expectedHash".',
      );
    }
    return MessageBundle._(
      locale: locale,
      hash: hash,
      rawMessages: decoded.sublist(_preambleLength),
      pluralRule: pluralRule,
    );
  }

  /// Number of message slots in this bundle (including any stripped slots).
  int get length => _rawMessages.length;

  /// Returns the decoded [Message] at [index], or `null` if it was stripped.
  Message? messageAt(int index) {
    final cached = _cache[index];
    if (cached != null) return cached;
    final raw = _rawMessages[index];
    if (raw == null) return null;
    return _cache[index] = _decodeMessage(raw);
  }

  /// All messages in this bundle, decoding any not yet accessed.
  List<Message?> get messages =>
      List<Message?>.generate(length, messageAt, growable: false);

  /// Formats the message at [index] with [args].
  String format(
    int index, [
    List<Object?> args = const [],
    String Function(String)? cleaner,
  ]) {
    final message = messageAt(index);
    if (message == null) {
      throw StateError(
          'Message at index $index is not present in this bundle.');
    }
    return message.format(
      args,
      locale: locale,
      pluralRule: _pluralRule,
      cleaner: cleaner,
    );
  }

  static Message _decodeMessage(Object? encoded) {
    if (encoded is String) {
      return StringMessage.literal(encoded);
    }
    if (encoded is! List || encoded.isEmpty) {
      throw FormatException('Invalid encoded message: $encoded');
    }
    return switch (encoded[0]) {
      StringMessage.type => StringMessage(
          List<Object>.generate(
            encoded.length - 1,
            (i) => encoded[i + 1] as Object,
            growable: false,
          ),
        ),
      PluralMessage.type => _decodePlural(encoded),
      SelectMessage.type => _decodeSelect(encoded),
      CombinedMessage.type => CombinedMessage([
          for (var i = 1; i < encoded.length; i++) _decodeMessage(encoded[i]),
        ]),
      final type => throw FormatException('Unknown message type: $type'),
    };
  }

  static PluralMessage _decodePlural(List<Object?> encoded) {
    final argIndex = encoded[1] as int;
    final other = _decodeMessage(encoded[2]);
    final rawCases = encoded[3] as List<Object?>;
    if (rawCases.length.isOdd) {
      throw const FormatException(
        'Plural cases must be pairs of marker and message.',
      );
    }
    final exactCases = <int, Message>{};
    final categoryCases = <PluralCategory, Message>{};
    for (var i = 0; i < rawCases.length; i += 2) {
      final marker = rawCases[i];
      final submessage = _decodeMessage(rawCases[i + 1]);
      if (marker is int) {
        exactCases[marker] = submessage;
      } else if (marker is String) {
        categoryCases[PluralCategory.values.byName(marker)] = submessage;
      } else {
        throw FormatException('Invalid plural marker: $marker');
      }
    }
    return PluralMessage(
      argIndex: argIndex,
      other: other,
      exactCases: exactCases,
      categoryCases: categoryCases,
    );
  }

  static SelectMessage _decodeSelect(List<Object?> encoded) {
    final argIndex = encoded[1] as int;
    final other = _decodeMessage(encoded[2]);
    final rawCases = encoded[3] as Map<String, dynamic>;
    return SelectMessage(
      argIndex: argIndex,
      other: other,
      cases: {
        for (final MapEntry(:key, :value) in rawCases.entries)
          key: _decodeMessage(value),
      },
    );
  }
}
