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
        DateTimeFormat.yearMonthDayTime(
          locale: Locale.parse('en-US'),
        ).format(dateTime),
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
          DateTimeFormat.yearMonthDay(
            locale: Locale.parse('en-US'),
          ).withCalendar(Calendar.traditionalChinese).format(dateTime),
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
          DateTimeFormat.yearMonthDay(
            locale: Locale.parse('ar'),
          ).withCalendar(Calendar.hijriCivil).format(dateTime),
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
            DateTimeFormat.yearMonthDay(
              locale: Locale.parse('en-US'),
            ).withCalendar(Calendar.japanese).withCalendar().format(dateTime),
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
            DateTimeFormat.time(
              locale: Locale.parse('en-US-u-ca-japanese'),
            ).formatRange(dateTime, end),
            isNot(contains('R')),
          );
        },
      );
    });

    group('numberingSystem', () {
      testWithFormatting(
        'numberingSystem - arab',
        () => expect(
          DateTimeFormat.yearMonthDay(
            locale: Locale.parse(
              'en-US',
            ).withNumberingSystem(NumberingSystem.arabic),
          ).format(DateTime(2025, 6, 18)),
          '٦/١٨/٢٥', // 18/6/25 in Arabic numerals
        ),
      );

      testWithFormatting(
        'numberingSystem - devanagari in locale',
        () => expect(
          DateTimeFormat.yearMonthDay(
            locale: Locale.parse(
              'en-US',
            ).withNumberingSystem(NumberingSystem.devanagari),
          ).format(DateTime(2025, 6, 18)),
          '६/१८/२५', // 18/6/25 in Devanagari numerals
        ),
      );

      testWithFormatting(
        'numberingSystem - thai',
        () => expect(
          DateTimeFormat.yearMonthDay(
            locale: Locale.parse(
              'en-US',
            ).withNumberingSystem(NumberingSystem.thai),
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
            locale: Locale.parse(
              'en-US',
            ).withClockStyle(ClockStyle.zeroToTwentyThree),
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
          DateTimeFormat.monthDay(
            locale: Locale.parse('en-US'),
          ).format(DateTime(2025, 6, 18)),
          '6/18',
        ),
      );

      testWithFormatting(
        'month - narrow',
        () => expect(
          DateTimeFormat.monthDay(
            locale: Locale.parse('en-US'),
          ).format(DateTime(2025, 1, 18)), // January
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
          DateTimeFormat.yearMonthDay(
            locale: Locale.parse('en-US'),
          ).format(DateTime(2025, 6, 18)),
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
