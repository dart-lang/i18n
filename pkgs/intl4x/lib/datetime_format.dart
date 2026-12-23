// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// Locale-sensitive date and time formatting.
///
/// Use the [DateTimeFormat] class to format dates and times in a
/// locale-sensitive manner.
///
/// {@example ../example/docs/datetime_format.dart#datetime_format}
///
/// The formatters are
/// * [DateTimeFormat.day]
/// * [DateTimeFormat.weekday]
/// * [DateTimeFormat.month]
/// * [DateTimeFormat.monthDay]
/// * [DateTimeFormat.monthDayWeekday]
/// * [DateTimeFormat.monthDayTime]
/// * [DateTimeFormat.year]
/// * [DateTimeFormat.yearMonth]
/// * [DateTimeFormat.yearMonthDay]
/// * [DateTimeFormat.yearMonthDayTime]
/// * [DateTimeFormat.yearMonthDayWeekday]
/// * [DateTimeFormat.yearMonthDayWeekdayTime]
/// * [DateTimeFormat.time]
///
/// and the zoned variants through
/// * [DateTimeFormatter.withTimeZoneShort]
/// * [DateTimeFormatter.withTimeZoneLong]
/// * [DateTimeFormatter.withTimeZoneShortOffset]
/// * [DateTimeFormatter.withTimeZoneLongOffset]
/// * [DateTimeFormatter.withTimeZoneShortGeneric]
/// * [DateTimeFormatter.withTimeZoneLongGeneric]
///
/// Formatters use the Gregorian calendar by default. Use
/// [DateTimeFormatter.withCalendar] to format in another calendar.
library;

import 'src/datetime_format/datetime_format.dart' show DateTimeFormat;
import 'src/datetime_format/datetime_format_impl.dart' show DateTimeFormatter;

export 'src/datetime_format/datetime_format.dart' show DateTimeFormat;
export 'src/datetime_format/datetime_format_impl.dart'
    show DateTimeFormatter, DateTimeFormatterStandalone, ZonedDateTimeFormatter;
export 'src/datetime_format/datetime_format_options.dart'
    show
        Calendar,
        ClockStyle,
        DateTimeAlignment,
        DateTimeLength,
        EnumComparisonOperators,
        NumberingSystem,
        TimePrecision,
        TimeZoneType,
        YearStyle;
export 'src/locale/locale.dart' show Locale;
