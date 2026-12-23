// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:intl4x/datetime_format.dart';
import 'package:test/test.dart';

import '../example/docs/datetime_format.dart' as doc_examples;
import 'utils.dart';

void main() {
  group('Basic', () {
    final dateTime = DateTime(2012, 12, 20, 3, 0, 0);
    testWithFormatting(
      'd',
      () => expect(
        DateTimeFormat.day(locale: Locale.parse('en-US')).format(dateTime),
        '20',
      ),
    );
    testWithFormatting(
      'm',
      () => expect(
        DateTimeFormat.month(locale: Locale.parse('en-US')).format(dateTime),
        '12',
      ),
    );
    testWithFormatting(
      'y',
      () => expect(
        DateTimeFormat.year(
          locale: Locale.parse('en-US'),
          yearStyle: YearStyle.full,
        ).format(dateTime),
        '2012',
      ),
    );
    testWithFormatting(
      'md',
      () => expect(
        DateTimeFormat.monthDay(locale: Locale.parse('en-US')).format(dateTime),
        '12/20',
      ),
    );
    testWithFormatting(
      'ymd',
      () => expect(
        DateTimeFormat.yearMonthDay(
          locale: Locale.parse('en-US'),
          yearStyle: YearStyle.full,
        ).format(dateTime),
        '12/20/2012',
      ),
    );
    testWithFormatting(
      'ymdt',
      () => expect(
        DateTimeFormat.yearMonthDayTime(
          locale: Locale.parse('en-US'),
          timePrecision: TimePrecision.hour,
          yearStyle: YearStyle.full,
        ).format(dateTime),
        matches(r'12/20/2012[,]? 3\sAM'),
      ),
    );
    testWithFormatting(
      'ymdet',
      () => expect(
        DateTimeFormat.yearMonthDayWeekdayTime(
          locale: Locale.parse('en-US'),
          timePrecision: TimePrecision.hour,
          yearStyle: YearStyle.full,
        ).format(dateTime),
        matches(r'Thu, 12/20/2012[,]? 3\sAM'),
      ),
    );
    testWithFormatting(
      'time',
      () => expect(
        DateTimeFormat.time(
          locale: Locale.parse('en-US'),
          timePrecision: TimePrecision.hour,
        ).format(dateTime),
        matches(r'3\sAM'),
      ),
    );
    testWithFormatting(
      'e',
      () => expect(
        DateTimeFormat.weekday(
          locale: Locale.parse('en-US'),
          length: DateTimeLength.long,
        ).format(dateTime),
        'Thursday',
      ),
    );
    testWithFormatting(
      'mde',
      () => expect(
        DateTimeFormat.monthDayWeekday(
          locale: Locale.parse('en-US'),
          length: DateTimeLength.long,
        ).format(dateTime),
        'Thursday, December 20',
      ),
    );
    testWithFormatting(
      'ym',
      () => expect(
        DateTimeFormat.yearMonth(
          locale: Locale.parse('en-US'),
          length: DateTimeLength.long,
          yearStyle: YearStyle.full,
        ).format(dateTime),
        'December 2012',
      ),
    );
  });

  group('timezone ymd', () {
    final dateTime = DateTime(2021, 12, 17, 3, 0, 42);
    final ymd = DateTimeFormat.yearMonthDay(
      locale: Locale.parse('en-US'),
      yearStyle: YearStyle.full,
    );
    const timeZone = 'America/Los_Angeles';

    testWithFormatting(
      'short',
      () => expect(
        ymd.withTimeZoneShort().format(dateTime, timeZone),
        matches(r'12/17/2021[,]? PST'),
      ),
    );

    testWithFormatting(
      'short with era',
      () => expect(
        DateTimeFormat.yearMonthDay(
          locale: Locale.parse('en-US'),
          yearStyle: YearStyle.withEra,
        ).withTimeZoneShort().format(dateTime, timeZone),
        matches(r'12/17/2021 AD[,]? PST'),
      ),
    );

    testWithFormatting(
      'long',
      () => expect(
        ymd.withTimeZoneLong().format(dateTime, timeZone),
        matches(r'12/17/2021[,]? Pacific Standard Time'),
      ),
    );

    testWithFormatting(
      'shortOffset',
      () => expect(
        ymd.withTimeZoneShortOffset().format(dateTime, timeZone),
        matches(r'12/17/2021[,]? GMT-8'),
      ),
    );

    testWithFormatting(
      'longOffset',
      () => expect(
        ymd.withTimeZoneLongOffset().format(dateTime, timeZone),
        matches(r'12/17/2021[,]? GMT-08:00'),
      ),
    );

    testWithFormatting(
      'shortGeneric',
      () => expect(
        ymd.withTimeZoneShortGeneric().format(dateTime, timeZone),
        matches(r'12/17/2021[,]? PT'),
      ),
    );

    testWithFormatting(
      'longGeneric',
      () => expect(
        ymd.withTimeZoneLongGeneric().format(dateTime, timeZone),
        matches(r'12/17/2021[,]? Pacific Time'),
      ),
    );

    testWithFormatting(
      'fixed timezone long generic',
      () => expect(
        ymd.withTimeZoneLongGeneric().format(dateTime, 'Etc/GMT+8'),
        matches(r'12/17/2021[,]? GMT-08:00'),
      ),
    );

    testWithFormatting(
      'fixed timezone short',
      () => expect(
        ymd.withTimeZoneShort().format(dateTime, 'Etc/GMT+8'),
        matches(r'12/17/2021[,]? GMT-8'),
      ),
    );

    testWithFormatting(
      'invalid timezone',
      () => expect(
        ymd.withTimeZoneLongGeneric().format(dateTime, 'invalidTimeZoneString'),
        matches(r'12/17/2021[,]? GMT+?'),
      ),
    );

    testWithFormatting(
      'uses time of day on a metazone transition day',
      // America/Cancun moved from Central Time to Eastern Time on 2015-02-01
      // at 02:00 local time.
      () {
        final before = DateTime(2015, 2, 1, 1, 30);
        final after = DateTime(2015, 2, 1, 3, 0);
        expect(
          ymd.withTimeZoneShort().format(before, 'America/Cancun'),
          matches(r'^2/1/2015[,]? CST$'),
        );
        expect(
          ymd.withTimeZoneShortGeneric().format(before, 'America/Cancun'),
          matches(r'^2/1/2015[,]? CT$'),
        );
        expect(
          ymd.withTimeZoneShort().format(after, 'America/Cancun'),
          matches(r'^2/1/2015[,]? EST$'),
        );
      },
    );
  });

  group('timezone ymdt', () {
    final dateTime = DateTime(2021, 12, 17, 3, 0, 42);
    final ymdt = DateTimeFormat.yearMonthDayTime(
      locale: Locale.parse('en-US'),
      timePrecision: TimePrecision.hour,
      yearStyle: YearStyle.full,
    );
    const timeZone = 'America/Los_Angeles';
    testWithFormatting(
      'short',
      () => expect(
        ymdt.withTimeZoneShort().format(dateTime, timeZone),
        matches(r'12/17/2021[,]? 3\sAM PST'),
      ),
    );
    testWithFormatting(
      'long',
      () => expect(
        ymdt.withTimeZoneLong().format(dateTime, timeZone),
        matches(r'12/17/2021[,]? 3\sAM Pacific Standard Time'),
      ),
    );
    testWithFormatting(
      'shortOffset',
      () => expect(
        ymdt.withTimeZoneShortOffset().format(dateTime, timeZone),
        matches(r'12/17/2021[,]? 3\sAM GMT-8'),
      ),
    );
    testWithFormatting(
      'longOffset',
      () => expect(
        ymdt.withTimeZoneLongOffset().format(dateTime, timeZone),
        matches(r'12/17/2021[,]? 3\sAM GMT-08:00'),
      ),
    );
    testWithFormatting(
      'shortGeneric',
      () => expect(
        ymdt.withTimeZoneShortGeneric().format(dateTime, timeZone),
        matches(r'12/17/2021[,]? 3\sAM PT'),
      ),
    );
    testWithFormatting(
      'longGeneric',
      () => expect(
        ymdt.withTimeZoneLongGeneric().format(dateTime, timeZone),
        matches(r'12/17/2021[,]? 3\sAM Pacific Time'),
      ),
    );
  });

  group('timezone time', () {
    final time = DateTimeFormat.time(locale: Locale.parse('en-US'));
    const timeZone = 'America/Cancun';

    testWithFormatting(
      'uses date for historical metazone names',
      // America/Cancun moved from Central Time to Eastern Time on 2015-02-01.
      () {
        final summer = DateTime(2014, 7, 15, 12, 0);
        expect(
          time.withTimeZoneShort().format(summer, timeZone),
          matches(r'^12:00:00\sPM CDT$'),
        );
        expect(
          time.withTimeZoneLong().format(summer, timeZone),
          matches(r'^12:00:00\sPM Central Daylight Time$'),
        );
        expect(
          time.withTimeZoneShortGeneric().format(summer, timeZone),
          matches(r'^12:00:00\sPM CT$'),
        );
        expect(
          time.withTimeZoneLongGeneric().format(summer, timeZone),
          matches(r'^12:00:00\sPM Central Time$'),
        );

        final winter = DateTime(2014, 1, 15, 12, 0);
        expect(
          time.withTimeZoneShort().format(winter, timeZone),
          matches(r'^12:00:00\sPM CST$'),
        );
        expect(
          time.withTimeZoneLong().format(winter, timeZone),
          matches(r'^12:00:00\sPM Central Standard Time$'),
        );
        expect(
          time.withTimeZoneShortGeneric().format(winter, timeZone),
          matches(r'^12:00:00\sPM CT$'),
        );
        expect(
          time.withTimeZoneLongGeneric().format(winter, timeZone),
          matches(r'^12:00:00\sPM Central Time$'),
        );
      },
    );

    testWithFormatting('uses date and time on a metazone transition day', () {
      expect(
        time.withTimeZoneShort().format(DateTime(2015, 2, 1, 1, 30), timeZone),
        matches(r'^1:30:00\sAM CST$'),
      );
      expect(
        time.withTimeZoneShort().format(DateTime(2015, 2, 1, 3, 0), timeZone),
        matches(r'^3:00:00\sAM EST$'),
      );
    });
  });

  group('date style', () {
    final dateTime = DateTime(2021, 12, 17, 4, 0, 42);
    testWithFormatting(
      'short',
      () => expect(
        DateTimeFormat.yearMonthDay(
          locale: Locale.parse('en-US'),
          length: DateTimeLength.short,
        ).format(dateTime),
        '12/17/21',
      ),
    );
    testWithFormatting(
      'short with era',
      () => expect(
        DateTimeFormat.yearMonthDay(
          locale: Locale.parse('en-US'),
          length: DateTimeLength.short,
          yearStyle: YearStyle.withEra,
        ).format(dateTime),
        '12/17/2021 AD',
      ),
    );
    testWithFormatting(
      'medium',
      () => expect(
        DateTimeFormat.yearMonthDay(
          locale: Locale.parse('en-US'),
          length: DateTimeLength.medium,
        ).format(dateTime),
        'Dec 17, 2021',
      ),
    );
    testWithFormatting(
      'long',
      () => expect(
        DateTimeFormat.yearMonthDay(
          locale: Locale.parse('en-US'),
          length: DateTimeLength.long,
        ).format(dateTime),
        'December 17, 2021',
      ),
    );
  });

  group('year disambiguation', () {
    String ymd(DateTime dateTime, DateTimeLength length, YearStyle yearStyle) =>
        DateTimeFormat.yearMonthDay(
          locale: Locale.parse('en-US'),
          length: length,
          yearStyle: yearStyle,
        ).format(dateTime);

    // Two-digit years are only used for 1950 to 2049.
    for (final (year, expected) in [
      (1900, '7/4/1900'),
      (1949, '7/4/1949'),
      (1950, '7/4/50'),
      (2049, '7/4/49'),
      (2050, '7/4/2050'),
      (2100, '7/4/2100'),
    ]) {
      testWithFormatting(
        'short auto $year',
        () => expect(
          ymd(DateTime.utc(year, 7, 4), DateTimeLength.short, YearStyle.auto),
          expected,
        ),
      );
    }
    testWithFormatting(
      'short full 1900',
      () => expect(
        ymd(DateTime.utc(1900, 7, 4), DateTimeLength.short, YearStyle.full),
        '7/4/1900',
      ),
    );

    // The era is shown for years below 1000, including BC years.
    testWithFormatting(
      'short auto year 1',
      () => expect(
        ymd(DateTime.utc(1, 3, 1), DateTimeLength.short, YearStyle.auto),
        '3/1/1 AD',
      ),
    );
    for (final yearStyle in [YearStyle.auto, YearStyle.full]) {
      testWithFormatting(
        'medium $yearStyle year 1',
        () => expect(
          ymd(DateTime.utc(1, 3, 1), DateTimeLength.medium, yearStyle),
          'Mar 1, 1 AD',
        ),
      );
      testWithFormatting(
        'medium $yearStyle year 0',
        () => expect(
          ymd(DateTime.utc(0, 2, 29), DateTimeLength.medium, yearStyle),
          'Feb 29, 1 BC',
        ),
      );
      testWithFormatting(
        'medium $yearStyle year -1',
        () => expect(
          ymd(DateTime.utc(-1, 12, 31), DateTimeLength.medium, yearStyle),
          'Dec 31, 2 BC',
        ),
      );
    }
    testWithFormatting(
      'medium auto 999',
      () => expect(
        ymd(DateTime.utc(999, 7, 4), DateTimeLength.medium, YearStyle.auto),
        'Jul 4, 999 AD',
      ),
    );
    testWithFormatting(
      'medium auto 1000',
      () => expect(
        ymd(DateTime.utc(1000, 7, 4), DateTimeLength.medium, YearStyle.auto),
        'Jul 4, 1000',
      ),
    );
    testWithFormatting(
      'short withEra year 1',
      () => expect(
        ymd(DateTime.utc(1, 3, 1), DateTimeLength.short, YearStyle.withEra),
        '3/1/1 AD',
      ),
    );

    testWithFormatting(
      'standalone year short auto 1900',
      () => expect(
        DateTimeFormat.year(
          locale: Locale.parse('en-US'),
          length: DateTimeLength.short,
          yearStyle: YearStyle.auto,
        ).format(DateTime.utc(1900, 7, 4)),
        '1900',
      ),
    );
    testWithFormatting(
      'standalone year medium auto year 1',
      () => expect(
        DateTimeFormat.year(
          locale: Locale.parse('en-US'),
          length: DateTimeLength.medium,
          yearStyle: YearStyle.auto,
        ).format(DateTime.utc(1, 3, 1)),
        '1 AD',
      ),
    );

    // A range uses the variant that disambiguates both endpoints.
    testWithFormatting(
      'range short auto 2049 to 2050',
      () => expect(
        DateTimeFormat.yearMonthDay(
          locale: Locale.parse('en-US'),
          length: DateTimeLength.short,
          yearStyle: YearStyle.auto,
        ).formatRange(DateTime.utc(2049, 7, 4), DateTime.utc(2050, 7, 4)),
        allOf(contains('2049'), contains('2050')),
      ),
    );
    testWithFormatting(
      'range medium auto 999 to 1000',
      () => expect(
        DateTimeFormat.yearMonthDay(
          locale: Locale.parse('en-US'),
          length: DateTimeLength.medium,
          yearStyle: YearStyle.auto,
        ).formatRange(DateTime.utc(999, 7, 4), DateTime.utc(1000, 7, 4)),
        // The era disambiguates the range; ICU4X shows it once at the end,
        // ECMA may show it on both ends.
        allOf(contains('999'), contains('1000'), contains('AD')),
      ),
    );

    // One formatter instance reused across variants.
    testWithFormatting('same formatter across variants', () {
      final formatter = DateTimeFormat.yearMonthDay(
        locale: Locale.parse('en-US'),
        length: DateTimeLength.short,
        yearStyle: YearStyle.auto,
      );
      expect(formatter.format(DateTime.utc(2025, 7, 4)), '7/4/25');
      expect(formatter.format(DateTime.utc(1900, 7, 4)), '7/4/1900');
      expect(formatter.format(DateTime.utc(1, 7, 4)), '7/4/1 AD');
      expect(formatter.format(DateTime.utc(0, 7, 4)), '7/4/1 BC');
      expect(formatter.format(DateTime.utc(2025, 7, 4)), '7/4/25');
    });

    // Omitting yearStyle behaves like YearStyle.auto.
    testWithFormatting(
      'short omitted yearStyle 1900',
      () => expect(
        DateTimeFormat.yearMonthDay(
          locale: Locale.parse('en-US'),
          length: DateTimeLength.short,
        ).format(DateTime.utc(1900, 7, 4)),
        '7/4/1900',
      ),
    );
    testWithFormatting(
      'short omitted yearStyle year 1',
      () => expect(
        DateTimeFormat.yearMonthDay(
          locale: Locale.parse('en-US'),
          length: DateTimeLength.short,
        ).format(DateTime.utc(1, 7, 4)),
        '7/4/1 AD',
      ),
    );

    // Zoned formatters disambiguate too. Only the date and era prefix is
    // matched, as ICU4X and Chrome differ on historical time zone suffixes.
    for (final (year, expected) in [(1900, '7/4/1900'), (1, '7/4/1 AD')]) {
      testWithFormatting(
        'zoned short auto $year',
        () => expect(
          DateTimeFormat.yearMonthDay(
            locale: Locale.parse('en-US'),
            length: DateTimeLength.short,
            yearStyle: YearStyle.auto,
          ).withTimeZoneShort().format(
            DateTime(year, 7, 4),
            'America/Los_Angeles',
          ),
          startsWith(expected),
        ),
      );
    }

    testWithFormatting(
      'yearMonthDayTime minuteOptional short auto 1900',
      () => expect(
        DateTimeFormat.yearMonthDayTime(
          locale: Locale.parse('en-US'),
          length: DateTimeLength.short,
          timePrecision: TimePrecision.minuteOptional,
          yearStyle: YearStyle.auto,
        ).format(DateTime.utc(1900, 7, 4, 4)),
        matches(r'^7/4/1900, 4\sAM$'),
      ),
    );
  });

  group('time style', () {
    final dateTime = DateTime(2021, 12, 17, 4, 0, 0);

    testWithFormatting(
      'short',
      () => expect(
        DateTimeFormat.time(
          locale: Locale.parse('en-US'),
          timePrecision: TimePrecision.minute,
        ).format(dateTime),
        matches(r'^4:00\sAM$'),
      ),
    );
    testWithFormatting(
      'minuteOptional with zero minutes (12-hour)',
      () => expect(
        DateTimeFormat.time(
          locale: Locale.parse('en-US'),
          timePrecision: TimePrecision.minuteOptional,
        ).format(dateTime),
        matches(r'^4\sAM$'),
      ),
    );
    testWithFormatting(
      'minuteOptional with non-zero minutes (12-hour)',
      () => expect(
        DateTimeFormat.time(
          locale: Locale.parse('en-US'),
          timePrecision: TimePrecision.minuteOptional,
        ).format(DateTime(2021, 12, 17, 4, 30, 0)),
        matches(r'^4:30\sAM$'),
      ),
    );
    testWithFormatting(
      'minuteOptional with zero minutes (24-hour)',
      () => expect(
        DateTimeFormat.time(
          locale: Locale.parse('de-DE'),
          timePrecision: TimePrecision.minuteOptional,
        ).format(DateTime(2021, 12, 17, 14, 0, 0)),
        '14:00',
      ),
    );
    testWithFormatting(
      'minuteOptional zoned with zero minutes',
      () => expect(
        DateTimeFormat.yearMonthDayTime(
          locale: Locale.parse('en-US'),
          timePrecision: TimePrecision.minuteOptional,
          yearStyle: YearStyle.full,
        ).withTimeZoneShort().format(dateTime, 'America/Los_Angeles'),
        matches(r'^12/17/2021[,]? 4\sAM PST$'),
      ),
    );
    testWithFormatting(
      'medium',
      () => expect(
        DateTimeFormat.time(locale: Locale.parse('en-US')).format(dateTime),
        matches(r'^4:00:00\sAM$'),
      ),
    );
  });

  group('datetime style', () {
    final dateTime = DateTime(2021, 12, 17, 4, 0, 42);
    testWithFormatting(
      'medium short',
      () => expect(
        DateTimeFormat.yearMonthDayTime(locale: Locale.parse('en-US'))
            .format(dateTime),
        matches(r'^12/17/21, 4:00:42\sAM$'),
      ),
    );
    testWithFormatting(
      'doc examples',
      doc_examples.main,
      tags: ['ecmaUnsupported'],
    );
  });

  group('individual options', () {
    final dateTime = DateTime(2025, 6, 18, 10, 30, 45, 123);

    group('calendar', () {
      testWithFormatting(
        'default uses Gregorian calendar even if locale sets another',
        () => expect(
          DateTimeFormat.yearMonthDay(
            locale: Locale.parse('en-US-u-ca-japanese'),
          ).format(dateTime),
          '6/18/25',
        ),
      );

      testWithFormatting(
        'calendar - chinese via locale extension',
        () => expect(
          DateTimeFormat.yearMonthDay(
            locale: Locale.parse('en-US-u-ca-chinese'),
          ).withCalendar().format(dateTime),
          '5/23/2025',
        ),
      );

      testWithFormatting(
        'calendar - chinese via withCalendar',
        () => expect(
          DateTimeFormat.yearMonthDay(locale: Locale.parse('en-US'))
              .withCalendar(Calendar.traditionalChinese)
              .format(dateTime),
          '5/23/2025',
        ),
      );

      testWithFormatting(
        'calendar - japanese',
        () => expect(
          DateTimeFormat.yearMonthDay(
            locale: Locale.parse('en-US-u-ca-japanese'),
          ).withCalendar().format(dateTime),
          '6/18/7 R',
        ),
        tags: ['ecmaUnsupported'],
      );

      testWithFormatting(
        'calendar - islamic',
        () => expect(
          DateTimeFormat.yearMonthDay(locale: Locale.parse('ar'))
              .withCalendar(Calendar.hijriCivil)
              .format(dateTime),
          // Dhu al-Hijjah 12, 1446 AH
          '21‏/12‏/1446 هـ', // 12/11/1446 AH
        ),
        tags: ['ecmaUnsupported'],
      );

      testWithFormatting(
        'calendar - zoned formatter with non-Gregorian calendar',
        () => expect(
          DateTimeFormat.yearMonthDay(locale: Locale.parse('en-US'))
              .withCalendar(Calendar.japanese)
              .withTimeZoneShortOffset()
              .format(dateTime, 'Asia/Tokyo'),
          '6/18/7 R GMT+9',
        ),
        tags: ['ecmaUnsupported'],
      );

      testWithFormatting(
        'calendar - zoned formatter with chinese calendar',
        () => expect(
          DateTimeFormat.yearMonthDay(locale: Locale.parse('en-US'))
              .withCalendar(Calendar.traditionalChinese)
              .withTimeZoneShortOffset()
              .format(dateTime, 'Asia/Tokyo'),
          matches(r'^5/23/2025[,]?\sGMT\+9$'),
        ),
      );

      testWithFormatting(
        'calendar - chained withCalendar() resets to locale calendar',
        () {
          expect(
            DateTimeFormat.yearMonthDay(locale: Locale.parse('en-US'))
                .withCalendar(Calendar.japanese)
                .withCalendar()
                .format(dateTime),
            '6/18/25',
          );
          expect(
            DateTimeFormat.yearMonthDay(
              locale: Locale.parse('en-US-u-ca-chinese'),
            ).withCalendar(Calendar.japanese).withCalendar().format(dateTime),
            '5/23/2025',
          );
        },
      );

      testWithFormatting(
        'calendar - formatRange with non-Gregorian calendar',
        () {
          final end = DateTime(2025, 6, 20, 16, 45);
          expect(
            DateTimeFormat.yearMonthDay(locale: Locale.parse('en-US'))
                .withCalendar(Calendar.traditionalChinese)
                .formatRange(dateTime, end),
            matches(r'^5/23/2025\s*[–-]\s*5/25/2025$'),
          );
          // Multi-day time formatRange must not leak the locale's non-Gregorian
          // calendar on web without calling `.withCalendar()`.
          expect(
            DateTimeFormat.time(locale: Locale.parse('en-US-u-ca-japanese'))
                .formatRange(dateTime, end),
            isNot(contains('R')),
          );
        },
      );

      testWithFormatting(
        'default ignores the calendar preferred by the locale',
        () {
          // th-TH prefers the Buddhist calendar, fa-IR the Persian calendar.
          final thai = DateTimeFormat.yearMonthDay(
            locale: Locale.parse('th-TH'),
            yearStyle: YearStyle.full,
          );
          expect(thai.format(dateTime), contains('2025'));
          expect(thai.withCalendar().format(dateTime), contains('2568'));
          expect(
            thai.withCalendar(Calendar.gregorian).format(dateTime),
            contains('2025'),
          );

          final persian = DateTimeFormat.yearMonthDay(
            locale: Locale.parse('fa-IR'),
            yearStyle: YearStyle.full,
          );
          expect(persian.format(dateTime), contains('۲۰۲۵'));
          expect(persian.withCalendar().format(dateTime), contains('۱۴۰۴'));
        },
      );

      testWithFormatting('withCalendar works for all formatters', () {
        final locale = Locale.parse('en-US');
        final withYear = <DateTimeFormatterStandalone>[
          DateTimeFormat.year(locale: locale, yearStyle: YearStyle.full),
          DateTimeFormat.yearMonth(locale: locale, yearStyle: YearStyle.full),
          DateTimeFormat.yearMonthDay(
            locale: locale,
            yearStyle: YearStyle.full,
          ),
          DateTimeFormat.yearMonthDayWeekday(
            locale: locale,
            yearStyle: YearStyle.full,
          ),
          DateTimeFormat.yearMonthDayTime(
            locale: locale,
            yearStyle: YearStyle.full,
          ),
          DateTimeFormat.yearMonthDayWeekdayTime(
            locale: locale,
            yearStyle: YearStyle.full,
          ),
        ];
        for (final formatter in withYear) {
          expect(formatter.format(dateTime), contains('2025'));
          expect(
            formatter.withCalendar(Calendar.buddhist).format(dateTime),
            allOf(contains('2568'), isNot(contains('2025'))),
          );
        }

        // The Buddhist calendar only differs from the Gregorian one in the
        // year, so the output of these does not change.
        final withoutYear = <DateTimeFormatterStandalone>[
          DateTimeFormat.day(locale: locale),
          DateTimeFormat.weekday(locale: locale),
          DateTimeFormat.month(locale: locale),
          DateTimeFormat.monthDay(locale: locale),
          DateTimeFormat.monthDayWeekday(locale: locale),
          DateTimeFormat.monthDayTime(locale: locale),
          DateTimeFormat.time(locale: locale),
        ];
        for (final formatter in withoutYear) {
          expect(
            formatter.withCalendar(Calendar.buddhist).format(dateTime),
            formatter.format(dateTime),
          );
        }
      });

      testWithFormatting('withCalendar is kept by all time zone styles', () {
        final locale = Locale.parse('en-US');
        final formatters = [
          DateTimeFormat.yearMonthDay(
            locale: locale,
            yearStyle: YearStyle.full,
          ),
          DateTimeFormat.yearMonthDayTime(
            locale: locale,
            yearStyle: YearStyle.full,
          ),
        ];
        for (final formatter in formatters) {
          final buddhist = formatter.withCalendar(Calendar.buddhist);
          final zoned = [
            buddhist.withTimeZoneShort(),
            buddhist.withTimeZoneLong(),
            buddhist.withTimeZoneShortOffset(),
            buddhist.withTimeZoneLongOffset(),
            buddhist.withTimeZoneShortGeneric(),
            buddhist.withTimeZoneLongGeneric(),
          ];
          for (final zonedFormatter in zoned) {
            expect(
              zonedFormatter.format(dateTime, 'Europe/Berlin'),
              allOf(contains('2568'), isNot(contains('2025'))),
            );
          }
        }
      });

      testWithFormatting('formatRange uses the calendar', () {
        final locale = Locale.parse('en-US');
        final end = DateTime(2025, 6, 20, 16, 45);
        final formatters = <DateTimeFormatterStandalone>[
          DateTimeFormat.year(locale: locale, yearStyle: YearStyle.full),
          DateTimeFormat.yearMonthDay(
            locale: locale,
            yearStyle: YearStyle.full,
          ),
          DateTimeFormat.yearMonthDayTime(
            locale: locale,
            yearStyle: YearStyle.full,
          ),
        ];
        for (final formatter in formatters) {
          expect(formatter.formatRange(dateTime, end), contains('2025'));
          expect(
            formatter
                .withCalendar(Calendar.buddhist)
                .formatRange(dateTime, end),
            allOf(contains('2568'), isNot(contains('2025'))),
          );
        }
      });

      testWithFormatting(
        'year disambiguation is kept for Gregorian and skipped for other '
        'calendars',
        () {
          final en = Locale.parse('en-US');
          final shortAuto = DateTimeFormat.yearMonthDay(
            locale: en,
            length: DateTimeLength.short,
            yearStyle: YearStyle.auto,
          );
          for (final gregorian in [
            shortAuto.withCalendar(Calendar.gregorian),
            shortAuto.withCalendar(),
          ]) {
            expect(gregorian.format(DateTime.utc(1900, 7, 4)), '7/4/1900');
            expect(gregorian.format(DateTime.utc(1, 7, 4)), '7/4/1 AD');
          }
          expect(
            shortAuto
                .withCalendar(Calendar.traditionalChinese)
                .format(DateTime.utc(500, 7, 4)),
            '5/20/500',
          );
          expect(
            DateTimeFormat.yearMonthDay(
              locale: en,
              length: DateTimeLength.medium,
              yearStyle: YearStyle.full,
            ).withCalendar(Calendar.hebrew).format(DateTime.utc(500, 7, 4)),
            '20 Tamuz 4260',
          );
        },
      );
    });

    group('numberingSystem', () {
      testWithFormatting(
        'numberingSystem - arab',
        () => expect(
          DateTimeFormat.yearMonthDay(
            locale: Locale.parse('en-US')
                .withNumberingSystem(NumberingSystem.arabic),
          ).format(DateTime(2025, 6, 18)),
          '٦/١٨/٢٥', // 18/6/25 in Arabic numerals
        ),
      );

      testWithFormatting(
        'numberingSystem - devanagari in locale',
        () => expect(
          DateTimeFormat.yearMonthDay(
            locale: Locale.parse('en-US')
                .withNumberingSystem(NumberingSystem.devanagari),
          ).format(DateTime(2025, 6, 18)),
          '६/१८/२५', // 18/6/25 in Devanagari numerals
        ),
      );

      testWithFormatting(
        'numberingSystem - thai',
        () => expect(
          DateTimeFormat.yearMonthDay(
            locale: Locale.parse('en-US')
                .withNumberingSystem(NumberingSystem.thai),
          ).format(DateTime(2025, 6, 18)),
          '๖/๑๘/๒๕', // 18/6/25 in Thai numerals
        ),
      );
    });

    group('clockstyle', () {
      testWithFormatting(
        'clockstyle - 24-hour',
        () => expect(
          DateTimeFormat.time(
            locale: Locale.parse('en-US')
                .withClockStyle(ClockStyle.zeroToTwentyThree),
            timePrecision: TimePrecision.minute,
          ).format(DateTime(2025, 6, 18, 15, 30, 0)),
          '15:30',
        ),
      );

      testWithFormatting(
        'clockstyle - 12-hour',
        () => expect(
          DateTimeFormat.time(
            locale: Locale.parse('en-US'),
            timePrecision: TimePrecision.minute,
            length: DateTimeLength.medium,
            alignment: DateTimeAlignment.column,
          ).format(DateTime(2025, 6, 18, 15, 30, 0)),
          matches(r'03:30\sPM'),
        ),
      );
    });

    group('year, month, day, hour, minute, second', () {
      testWithFormatting(
        'year - numeric',
        () => expect(
          DateTimeFormat.year(
            locale: Locale.parse('en-US'),
            yearStyle: YearStyle.full,
          ).format(dateTime),
          '2025',
        ),
      );

      testWithFormatting(
        'month - twodigit',
        () => expect(
          DateTimeFormat.monthDay(locale: Locale.parse('en-US'))
              .format(DateTime(2025, 6, 18)),
          '6/18',
        ),
      );

      testWithFormatting(
        'month - narrow',
        () => expect(
          DateTimeFormat.monthDay(locale: Locale.parse('en-US'))
              .format(DateTime(2025, 1, 18)), // January
          '1/18',
        ),
      );

      testWithFormatting(
        'day - twodigit',
        () => expect(
          DateTimeFormat.monthDay(
            locale: Locale.parse('en-US'),
            alignment: DateTimeAlignment.column,
          ).format(DateTime(2025, 6, 8)),
          '06/08',
        ),
      );

      testWithFormatting(
        'hour - twodigit',
        () => expect(
          DateTimeFormat.time(
            locale: Locale.parse('en-US'),
            timePrecision: TimePrecision.minute,
          ).format(DateTime(2025, 6, 18, 7, 30, 0)),
          matches(r'7:30\sAM'),
        ),
      );

      testWithFormatting(
        'minute - twodigit',
        () => expect(
          DateTimeFormat.time(
            locale: Locale.parse('en-US'),
            timePrecision: TimePrecision.minute,
          ).format(DateTime(2025, 6, 18, 7, 5, 0)),
          matches(r'7:05\sAM'),
        ),
      );
    });

    group('fractionalSecondDigits', () {
      testWithFormatting(
        'fractionalSecondDigits - 1 digit',
        () => expect(
          DateTimeFormat.time(
            locale: Locale.parse('en-US'),
            timePrecision: TimePrecision.subsecond1,
          ).format(DateTime(2025, 6, 18, 10, 30, 45, 123)),
          matches(r'10:30:45.1\sAM'),
        ),
      );

      testWithFormatting(
        'fractionalSecondDigits - 3 digits',
        () => expect(
          DateTimeFormat.time(
            locale: Locale.parse('en-US'),
            timePrecision: TimePrecision.subsecond3,
          ).format(DateTime(2025, 6, 18, 10, 30, 45, 123)),
          matches(r'10:30:45.123\sAM'),
        ),
      );
    });

    group('formatMatcher', () {
      testWithFormatting(
        'formatMatcher - basic',
        () => expect(
          DateTimeFormat.yearMonthDay(locale: Locale.parse('en-US'))
              .format(DateTime(2025, 6, 18)),
          '6/18/25',
        ),
      );
    });
  });

  group('combinations of options', () {
    final dateTime = DateTime(2025, 6, 18, 10, 30, 45, 123);

    group('Locale Specific Behavior', () {
      testWithFormatting(
        'French locale - long date, short time',
        () => expect(
          DateTimeFormat.yearMonthDayTime(
            locale: Locale.parse('fr-FR'),
            length: DateTimeLength.long,
            timePrecision: TimePrecision.minute,
          ).format(dateTime),
          matches(r'^18 juin 2025 à 10:30$'),
        ),
      );

      testWithFormatting(
        'German locale - full date, medium time, 24-hour clock ECMA',
        () => expect(
          DateTimeFormat.yearMonthDayWeekdayTime(
            locale: Locale.parse('de-DE'),
            length: DateTimeLength.long,
          ).format(dateTime),
          'Mittwoch, 18. Juni 2025 um 10:30:45',
        ),
      );

      testWithFormatting(
        'German locale - full date, medium time, 24-hour clock ICU4X',
        () => expect(
          DateTimeFormat.yearMonthDayWeekdayTime(
            locale: Locale.parse('de-DE'),
            length: DateTimeLength.long,
          ).format(dateTime),
          'Mittwoch, 18. Juni 2025 um 10:30:45',
        ),
      );
      testWithFormatting(
        'German locale - full date, medium time, 24-hour clock ICU4X2',
        () => expect(
          DateTimeFormat.yearMonthDayWeekdayTime(
            locale: Locale.parse('de-DE'),
            length: DateTimeLength.long,
            timePrecision: TimePrecision.hour,
          ).format(dateTime),
          'Mittwoch, 18. Juni 2025 um 10 Uhr',
        ),
      );

      testWithFormatting(
        'German locale - full date, medium time, 24-hour clock ICU4X3',
        () => expect(
          DateTimeFormat.yearMonthDayWeekdayTime(
            locale: Locale.parse('de-DE'),
            length: DateTimeLength.short,
          ).format(dateTime),
          'Mi., 18.06.25, 10:30:45',
        ),
        tags: ['ecmaUnsupported'],
      );
    });
  });

  group('wall-clock fields', () {
    final enUS = Locale.parse('en-US');

    testWithFormatting(
      'UTC time in a local DST gap',
      // 02:30 does not exist on 2026-03-08 in US time zones. When run in such
      // a time zone, the web implementation used to shift this to 03:30.
      () => expect(
        DateTimeFormat.yearMonthDayTime(
          locale: enUS,
          timePrecision: TimePrecision.minute,
          yearStyle: YearStyle.full,
        ).format(DateTime.utc(2026, 3, 8, 2, 30)),
        matches(r'^3/8/2026[,]?\s2:30\sAM$'),
      ),
    );

    testWithFormatting(
      'February 29 in year 0',
      // JS maps the years 0 to 99 to 1900 to 1999, and 1900 is no leap year.
      () => expect(
        DateTimeFormat.monthDay(
          locale: enUS,
          length: DateTimeLength.medium,
        ).format(DateTime.utc(0, 2, 29)),
        'Feb 29',
      ),
    );

    testWithFormatting(
      'time zone offset right before a transition',
      // Berlin switches to summer time at 01:00 UTC on 2026-03-29, so 01:30
      // local time is still at +1.
      () => expect(
        DateTimeFormat.time(locale: enUS, timePrecision: TimePrecision.minute)
            .withTimeZoneShortOffset()
            .format(DateTime(2026, 3, 29, 1, 30), 'Europe/Berlin'),
        matches(r'^1:30\sAM\sGMT\+1$'),
      ),
    );

    testWithFormatting(
      'formatRange preserves UTC DST gap and year 0 leap day',
      () {
        expect(
          DateTimeFormat.time(
            locale: enUS,
            timePrecision: TimePrecision.minute,
          ).formatRange(
            DateTime.utc(2026, 3, 8, 2, 15),
            DateTime.utc(2026, 3, 8, 2, 45),
          ),
          matches(r'^2:15\s*[–-]\s*2:45\sAM$'),
        );
        expect(
          DateTimeFormat.monthDay(
            locale: enUS,
            length: DateTimeLength.medium,
          ).formatRange(DateTime.utc(0, 2, 28), DateTime.utc(0, 2, 29)),
          matches(r'^Feb\s28\s*[–-]\s*29$'),
        );
      },
    );
  });

  group('formatRange', () {
    final start = DateTime(2023, 1, 10, 10, 0);
    final end = DateTime(2023, 1, 20, 16, 30);
    final enUS = Locale.parse('en-US');

    testWithFormatting(
      'yearMonthDay range',
      () => expect(
        DateTimeFormat.yearMonthDay(
          locale: enUS,
          yearStyle: YearStyle.full,
        ).formatRange(start, end),
        matches(r'1/10/2023\s–\s1/20/2023'),
      ),
    );

    testWithFormatting(
      'monthDay range',
      () => expect(
        DateTimeFormat.monthDay(locale: enUS).formatRange(start, end),
        matches(r'1/10\s–\s1/20'),
      ),
    );

    testWithFormatting(
      'monthDay range with medium length',
      () => expect(
        DateTimeFormat.monthDay(
          locale: enUS,
          length: DateTimeLength.medium,
        ).formatRange(start, end),
        matches(r'Jan 10\s–\s20'),
      ),
    );

    testWithFormatting('time range on same day', () {
      final sameDayEnd = DateTime(2023, 1, 10, 16, 30);
      final formatter = DateTimeFormat.time(
        locale: enUS,
        timePrecision: TimePrecision.minute,
      );
      expect(
        formatter.formatRange(start, sameDayEnd),
        matches(r'10:00\sAM\s–\s4:30\sPM'),
      );
    });

    testWithFormatting('year range', () {
      final startYear = DateTime(2020, 1, 1);
      final endYear = DateTime(2025, 1, 1);
      final formatter = DateTimeFormat.year(
        locale: enUS,
        yearStyle: YearStyle.full,
      );
      expect(
        formatter.formatRange(startYear, endYear),
        matches(r'2020\s–\s2025'),
      );
    });
  });
}
