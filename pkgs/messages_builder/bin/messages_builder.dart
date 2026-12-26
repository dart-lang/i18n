// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:messages_builder/builder.dart';
import 'package:messages_builder/generation_options.dart';

/// Regenerates `.json` data files and `.g.dart` message classes.
Future<void> main(List<String> args) async {
  final pubspecFile =
      File.fromUri(Directory.current.uri.resolve('pubspec.yaml'));
  final options =
      GenerationOptions.fromPubspec(await pubspecFile.readAsString());
  await MessagesBuilder(options: options).build();
}
