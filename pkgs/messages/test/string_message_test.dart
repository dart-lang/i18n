// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:messages/messages.dart';
import 'package:test/test.dart';

void main() {
  // 'About {website}!'
  const message = StringMessage(['About ', 0, '!']);

  test('inserts arguments', () {
    expect(
      message.format(['dart.dev'], locale: 'en', pluralRule: defaultPluralRule),
      'About dart.dev!',
    );
  });

  test('cleaner is applied to the text, but not to arguments', () {
    expect(
      message.format(
        ['dart.dev'],
        locale: 'en',
        pluralRule: defaultPluralRule,
        cleaner: (text) => text.toUpperCase(),
      ),
      'ABOUT dart.dev!',
    );
  });

  test('cleaner may change the length of the text', () {
    expect(
      message.format(
        ['dart.dev'],
        locale: 'en',
        pluralRule: defaultPluralRule,
        cleaner: (text) => text.isEmpty ? text : '[$text~~]',
      ),
      '[About ~~]dart.dev[!~~]',
    );
  });

  test('cleaner with adjacent arguments', () {
    // '{first}{last}'
    const adjacent = StringMessage([0, 1]);
    expect(
      adjacent.format(
        ['Ada', 'Lovelace'],
        locale: 'en',
        pluralRule: defaultPluralRule,
        cleaner: (text) => text.toUpperCase(),
      ),
      'AdaLovelace',
    );
  });

  test('cleaner without arguments', () {
    expect(
      StringMessage.literal('About').format(
        [],
        locale: 'en',
        pluralRule: defaultPluralRule,
        cleaner: (text) => text.toUpperCase(),
      ),
      'ABOUT',
    );
  });
}
