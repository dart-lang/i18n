// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:example/AboutPage_messages.g.dart';

Future<void> main(List<String> arguments) async {
  Future<String> loadFile(String path) => File(path).readAsString();

  final en = await AboutPageMessages.load('en', loader: loadFile);
  print('AboutMessage en:');
  print('\t${en.aboutMessage('typesafe.en')}');

  final fr = await AboutPageMessages.load('fr', loader: loadFile);
  print('AboutMessage fr:');
  print('\t${fr.aboutMessage('typesafe.fr')}');
}
