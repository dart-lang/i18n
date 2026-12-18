// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';

import 'package:messages_builder/builder.dart';
import 'package:messages_builder/code_generation.dart';
import 'package:messages_builder/generation_options.dart';
import 'package:messages_builder/located_message_file.dart';
import 'package:messages_builder/message_family.dart';
import 'package:test/test.dart';

void main() {
  group('GenerationOptions', () {
    test('uses sensible defaults when package_options is absent', () {
      final options = GenerationOptions.fromPubspec('name: my_app\n');
      expect(options.packageName, 'my_app');
      expect(options.arbFolder.path, 'assets/l10n/');
      expect(options.messageFolder.path, 'assets/');
      expect(options.generatedCodeFiles.path, 'lib/');
      expect(options.assetPrefix, 'assets/');
      expect(options.deferredComponents, false);
    });

    test('parses custom options and normalizes asset_prefix', () {
      final options = GenerationOptions.fromPubspec('''
name: my_pkg
package_options:
  messages_builder:
    arb_input_folder: l10n
    message_output_folder: assets/i18n
    generated_code_files: lib/src
    asset_prefix: packages/my_pkg/assets/i18n
    deferred_components: true
    header: Custom header
''');
      expect(options.assetPrefix, 'packages/my_pkg/assets/i18n/');
      expect(options.deferredComponents, true);
      expect(options.header, 'Custom header');
    });

    test('rejects unknown option keys', () {
      expect(
        () => GenerationOptions.fromPubspec('''
name: my_app
package_options:
  messages_builder:
    generate_find_by_id: true
'''),
        throwsArgumentError,
      );
    });
  });

  group('generateMessagesCode', () {
    final options = GenerationOptions.fromPubspec('name: my_app\n');
    final family = groupIntoFamilies([
      LocatedMessageFile(
        path: 'app_en.arb',
        file: parseMessageFile(jsonEncode({
          '@@locale': 'en',
          '@@context': 'HomePage',
          'title': 'Home',
          '@title': {'description': 'Page title'},
          'greet': 'Hello {name}',
          '@greet': {
            'placeholders': {
              'name': {'type': 'String'},
            },
          },
        })),
      ),
    ]).single;

    test('generates immutable static load and fromJson API', () {
      final code = generateMessagesCode(
        family: family,
        filePrefix: 'HomePage',
        options: options,
      );
      expect(code, contains("import 'package:messages/messages.dart';"));
      expect(code, isNot(contains('package:intl')));
      expect(code, contains('class HomePageMessages'));
      expect(
        code,
        contains(
          "static String assetPath(String locale) => 'assets/HomePage_\$locale.json';",
        ),
      );
      expect(code, contains('static Future<HomePageMessages> load('));
      expect(code, contains('factory HomePageMessages.fromJson('));
      expect(code, contains('String get title => _bundle.format(1);'));
      expect(
        code,
        contains('String greet(String name) => _bundle.format(0, [name]);'),
      );
      expect(code, isNot(contains('deferred as')));
    });

    test('includes deferred-component stubs without blocking new locales', () {
      final code = generateMessagesCode(
        family: family,
        filePrefix: 'HomePage',
        options: options,
        deferredImports: const {'en': 'HomePage_en_empty'},
      );
      expect(
        code,
        contains(
          "import 'HomePage_en_empty.g.dart' deferred as HomePage_en_empty;",
        ),
      );
      expect(code, contains("case 'en':"));
      expect(code, contains('await HomePage_en_empty.loadLibrary();'));
      expect(code, isNot(contains('throw ArgumentError')));
    });
  });

  test('MessagesBuilder writes deterministic locale data files and Dart code',
      () async {
    final tempDir = await Directory.systemTemp.createTemp('messages_builder_');
    addTearDown(() => tempDir.delete(recursive: true));

    final arbDir = Directory.fromUri(tempDir.uri.resolve('assets/l10n/'));
    await arbDir.create(recursive: true);
    await File.fromUri(arbDir.uri.resolve('app.arb')).writeAsString(jsonEncode({
      '@@locale': 'en',
      '@@context': 'App',
      'hello': 'Hello',
      '@hello': {'description': 'Greeting'},
    }));
    await File.fromUri(arbDir.uri.resolve('app_de.arb')).writeAsString(
      jsonEncode({
        '@@locale': 'de',
        '@@context': 'App',
        'hello': 'Hallo',
      }),
    );

    final options = GenerationOptions.fromPubspec('name: test_app\n');
    await MessagesBuilder(options: options, rootDirectory: tempDir).build();

    expect(
      File.fromUri(tempDir.uri.resolve('assets/App_en.json')).existsSync(),
      true,
    );
    expect(
      File.fromUri(tempDir.uri.resolve('assets/App_de.json')).existsSync(),
      true,
    );
    expect(
      File.fromUri(tempDir.uri.resolve('lib/App_messages.g.dart')).existsSync(),
      true,
    );
  });

  test('MessagesBuilder sanitizes hyphenated locales in deferred stub names',
      () async {
    final tempDir = await Directory.systemTemp.createTemp('messages_builder_');
    addTearDown(() => tempDir.delete(recursive: true));

    final arbDir = Directory.fromUri(tempDir.uri.resolve('assets/l10n/'));
    await arbDir.create(recursive: true);
    await File.fromUri(arbDir.uri.resolve('app.arb')).writeAsString(jsonEncode({
      '@@locale': 'en-US',
      '@@context': 'App',
      'hello': 'Hello',
      '@hello': {'description': 'Greeting'},
    }));

    final options = GenerationOptions.fromPubspec('''
name: test_app
package_options:
  messages_builder:
    deferred_components: true
''');
    await MessagesBuilder(options: options, rootDirectory: tempDir).build();

    expect(
      File.fromUri(tempDir.uri.resolve('lib/App_en_US_empty.g.dart'))
          .existsSync(),
      true,
    );
    final code = await File.fromUri(
      tempDir.uri.resolve('lib/App_messages.g.dart'),
    ).readAsString();
    expect(code, contains('deferred as App_en_US_empty;'));
    expect(code, contains("case 'en-US':"));
  });

  test('MessagesBuilder returns cleanly when input folder does not exist',
      () async {
    final tempDir = await Directory.systemTemp.createTemp('messages_builder_');
    addTearDown(() => tempDir.delete(recursive: true));

    final options = GenerationOptions.fromPubspec('name: test_app\n');
    await MessagesBuilder(options: options, rootDirectory: tempDir).build();
  });
}
