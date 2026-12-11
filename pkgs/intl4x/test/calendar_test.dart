// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:checks/checks.dart';
import 'package:intl4x/calendar.dart';
import 'package:test/scaffolding.dart';

import 'utils.dart';

void main() {
  group('firstDayOfWeek', () {
    testWithFormatting('en-US', () {
      final locale = Locale.parse('en-US');
      check(Weekday.firstDayOfWeek(locale)).equals(Weekday.sunday);
    });

    testWithFormatting('fr-FR', () {
      final locale = Locale.parse('fr-FR');
      check(Weekday.firstDayOfWeek(locale)).equals(Weekday.monday);
    });

    testWithFormatting('ar-EG', () {
      final locale = Locale.parse('ar-EG');
      check(Weekday.firstDayOfWeek(locale)).equals(Weekday.saturday);
    });
  });

  group('Weekday ISO enum', () {
    test('values', () {
      check(Weekday.monday.isoIndex).equals(1);
      check(Weekday.tuesday.isoIndex).equals(2);
      check(Weekday.wednesday.isoIndex).equals(3);
      check(Weekday.thursday.isoIndex).equals(4);
      check(Weekday.friday.isoIndex).equals(5);
      check(Weekday.saturday.isoIndex).equals(6);
      check(Weekday.sunday.isoIndex).equals(7);
    });

    test('fromIsoIndex', () {
      check(Weekday.fromIsoIndex(1)).equals(Weekday.monday);
      check(Weekday.fromIsoIndex(7)).equals(Weekday.sunday);
      check(() => Weekday.fromIsoIndex(0)).throws<ArgumentError>();
      check(() => Weekday.fromIsoIndex(8)).throws<ArgumentError>();
    });
  });
}
