// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:code_builder/code_builder.dart';
import 'package:dart_style/dart_style.dart';

import '../generation_options.dart';
import 'import_generation.dart';

class CodeGenerator {
  final GenerationOptions options;
  final List<Spec> classes;
  final Iterable<String> emptyFilePaths;

  CodeGenerator({
    required this.options,
    required this.classes,
    required this.emptyFilePaths,
  });

  String generate() {
    final imports = ImportGeneration(options, emptyFilePaths).generate();
    final lib = Library(
      (p0) => p0
        ..ignoreForFile.addAll([
          'non_constant_identifier_names',
          'unused_import',
          'library_prefixes',
        ])
        ..comments.add(options.header)
        ..directives.addAll(imports)
        ..body.addAll([
          ...classes,
          if (options.pluralSelector != PluralSelectorType.custom)
            pluralSelector(),
        ]),
    );
    final emitter = DartEmitter(orderDirectives: true);
    final source = '${lib.accept(emitter)}';
    final code = DartFormatter().format(source);
    return code;
  }

  Method pluralSelector() => Method(
        (mb) => mb
          ..name = '_pluralRule'
          ..returns = const Reference('PluralCategory')
          ..requiredParameters.addAll([
            Parameter(
              (pb) => pb
                ..name = 'howMany'
                ..type = const Reference('num')
                ..named = false,
            ),
            Parameter(
              (pb) => pb
                ..name = 'locale'
                ..type = const Reference('String')
                ..named = false,
            ),
          ])
          ..body = pluralSelectorBody(),
      );

  Code pluralSelectorBody() {
    return switch (options.pluralSelector) {
      PluralSelectorType.intl => const Code('''
return Intl.pluralLogic(
    howMany,
    zero: PluralCategory.zero,
    one: PluralCategory.one,
    two: PluralCategory.two,
    few: PluralCategory.few,
    many: PluralCategory.many,
    other: PluralCategory.other,
    locale: locale,
  );
  '''),
      PluralSelectorType.intl4x => const Code('''
return Intl(locale: Locale.parse(locale.replaceAll('_', '-'))).plural().select(howMany);
'''),
      PluralSelectorType.custom => throw ArgumentError(),
    };
  }
}
