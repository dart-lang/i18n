// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:dart_style/dart_style.dart';

import 'generation_options.dart';
import 'message_family.dart';
import 'parameterized_message.dart';

/// Generates the Dart source for a [MessageFamily].
///
/// The generated class contains no message strings and no closed list of
/// locales; any locale data file built from the same template ARB matches
/// `_hash` and can be loaded at runtime without recompiling.
String generateMessagesCode({
  required MessageFamily family,
  required String filePrefix,
  required GenerationOptions options,
  Map<String, String> deferredImports = const {},
}) {
  final context = family.template.file.context;
  final className = _className(context);
  final hash = family.template.hash;
  final messages = family.template.file.messages;

  final buffer = StringBuffer();
  for (final line in options.header.split('\n')) {
    buffer.writeln('// $line');
  }
  buffer.writeln();
  if (deferredImports.isNotEmpty) {
    buffer.writeln(
      '// ignore_for_file: library_prefixes, non_constant_identifier_names, '
      'unused_import',
    );
  } else {
    buffer.writeln('// ignore_for_file: non_constant_identifier_names');
  }
  buffer.writeln();
  buffer.writeln("import 'package:messages/messages.dart';");
  if (deferredImports.isNotEmpty) {
    buffer.writeln();
    for (final MapEntry(:value) in deferredImports.entries) {
      buffer.writeln("import '$value.g.dart' deferred as $value;");
    }
  }
  buffer.writeln();
  buffer.writeln('class $className {');
  buffer.writeln('  $className._(this._bundle);');
  buffer.writeln();
  buffer.writeln('  final MessageBundle _bundle;');
  buffer.writeln();
  buffer.writeln("  static const _hash = '$hash';");
  buffer.writeln();
  buffer.writeln('  String get locale => _bundle.locale;');
  buffer.writeln();
  buffer.writeln(
    '  static String assetPath(String locale) => '
    "'${options.assetPrefix}${filePrefix}_\$locale.json';",
  );
  buffer.writeln();
  buffer.writeln('  static Future<$className> load(');
  buffer.writeln('    String locale, {');
  buffer.writeln('    required Future<String> Function(String path) loader,');
  buffer.writeln('    PluralRule pluralRule = defaultPluralRule,');
  buffer.writeln('  }) async {');
  if (deferredImports.isNotEmpty) {
    buffer.writeln('    switch (locale) {');
    for (final MapEntry(key: locale, value: prefix)
        in deferredImports.entries) {
      buffer.writeln("      case '$locale':");
      buffer.writeln('        await $prefix.loadLibrary();');
    }
    buffer.writeln('    }');
  }
  buffer.writeln('    final data = await loader(assetPath(locale));');
  buffer
      .writeln('    return $className.fromJson(data, pluralRule: pluralRule);');
  buffer.writeln('  }');
  buffer.writeln();
  buffer.writeln('  factory $className.fromJson(');
  buffer.writeln('    String json, {');
  buffer.writeln('    PluralRule pluralRule = defaultPluralRule,');
  buffer.writeln('  }) =>');
  buffer.writeln('      $className._(');
  buffer.writeln('        MessageBundle.fromJson(');
  buffer.writeln('          json,');
  buffer.writeln('          expectedHash: _hash,');
  buffer.writeln('          pluralRule: pluralRule,');
  buffer.writeln('        ),');
  buffer.writeln('      );');

  for (var i = 0; i < messages.length; i++) {
    final method = _formatMessageMethod(i, messages[i]);
    if (method != null) {
      buffer.writeln();
      buffer.writeln(method);
    }
  }

  buffer.writeln('}');
  return DartFormatter().format(buffer.toString());
}

String _className(String? context) {
  final raw = '${context ?? ''}Messages';
  return raw
      .split('_')
      .where((part) => part.isNotEmpty)
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join();
}

String? _formatMessageMethod(int index, ParameterizedMessage message) {
  if (!message.nameIsDartConform) return null;
  if (message.placeholders.isEmpty) {
    return '  String get ${message.name} => _bundle.format($index);';
  }
  final params = message.placeholders
      .map((p) => '${p.type ?? 'String'} ${p.name}')
      .join(', ');
  final args = message.placeholders.map((p) => p.name).join(', ');
  return '  String ${message.name}($params) => '
      '_bundle.format($index, [$args]);';
}
