// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

part of 'datetime_format_impl.dart';

/// `DateTime` formatting.
///
/// Most factories return a [ZoneableDateTimeFormat] that can also attach time
/// zone formatting via `withTimeZone*` methods. Only [DateTimeFormat.year] and
/// [DateTimeFormat.month] do not support time zones and return a
/// [DateTimeFormat].
///
/// Example:
/// {@example ../../../example/docs/datetime_format.dart#time_fr}
abstract final class DateTimeFormat {
  DateTimeFormat._();

  /// Formats the given [datetime] into a string according to the formatter's
  /// configured locale and options.
  String format(DateTime datetime);

  /// Formats the given date range from [start] to [end] into a string according
  /// to the formatter's configured locale and options.
  @experimental
  String formatRange(DateTime start, DateTime end);

  /// Formatting just the day.
  ///
  /// Example:
  /// {@example ../../../example/docs/datetime_format.dart#day}
  static ZoneableDateTimeFormat day({
    Locale? locale,
    DateTimeAlignment? alignment,
    DateTimeLength? length,
  }) =>
      DateTimeFormatImpl.build(locale ?? findSystemLocale())
          .d(alignment: alignment, length: length);

  /// Formatting just the weekday.
  ///
  /// Example:
  /// {@example ../../../example/docs/datetime_format.dart#weekday}
  static ZoneableDateTimeFormat weekday({
    Locale? locale,
    DateTimeLength? length,
  }) =>
      DateTimeFormatImpl.build(locale ?? findSystemLocale()).e(length: length);

  /// Formatting just the month.
  ///
  /// Example:
  /// {@example ../../../example/docs/datetime_format.dart#month}
  static DateTimeFormat month({
    Locale? locale,
    DateTimeAlignment? alignment,
    DateTimeLength? length,
  }) =>
      DateTimeFormatImpl.build(locale ?? findSystemLocale())
          .m(alignment: alignment, length: length);

  /// Formatting the month and day.
  ///
  /// Example:
  /// {@example ../../../example/docs/datetime_format.dart#month_day}
  static ZoneableDateTimeFormat monthDay({
    Locale? locale,
    DateTimeAlignment? alignment,
    DateTimeLength? length,
  }) =>
      DateTimeFormatImpl.build(locale ?? findSystemLocale())
          .md(alignment: alignment, length: length);

  /// Formatting the month, day, and weekday.
  ///
  /// Example:
  /// {@example ../../../example/docs/datetime_format.dart#month_day_weekday}
  static ZoneableDateTimeFormat monthDayWeekday({
    Locale? locale,
    DateTimeAlignment? alignment,
    DateTimeLength? length,
  }) =>
      DateTimeFormatImpl.build(locale ?? findSystemLocale())
          .mde(alignment: alignment, length: length);

  /// Formatting just the year.
  ///
  /// Example:
  /// {@example ../../../example/docs/datetime_format.dart#year}
  static DateTimeFormat year({
    Locale? locale,
    DateTimeAlignment? alignment,
    DateTimeLength? length,
    YearStyle? yearStyle,
  }) =>
      DateTimeFormatImpl.build(locale ?? findSystemLocale())
          .y(alignment: alignment, length: length, yearStyle: yearStyle);

  /// Formatting the year and month.
  ///
  /// Example:
  /// {@example ../../../example/docs/datetime_format.dart#year_month}
  static ZoneableDateTimeFormat yearMonth({
    Locale? locale,
    DateTimeAlignment? alignment,
    DateTimeLength? length,
    YearStyle? yearStyle,
  }) =>
      DateTimeFormatImpl.build(locale ?? findSystemLocale())
          .ym(alignment: alignment, length: length, yearStyle: yearStyle);

  /// Formatting the year, month, and day.
  ///
  /// Example:
  /// {@example ../../../example/docs/datetime_format.dart#year_month_day}
  static ZoneableDateTimeFormat yearMonthDay({
    Locale? locale,
    DateTimeAlignment? alignment,
    DateTimeLength? length,
    YearStyle? yearStyle,
  }) =>
      DateTimeFormatImpl.build(locale ?? findSystemLocale())
          .ymd(alignment: alignment, length: length, yearStyle: yearStyle);

  /// Formatting the year, month, day, and weekday.
  ///
  /// Example:
  /// {@example ../../../example/docs/datetime_format.dart#year_month_day_weekday}
  static ZoneableDateTimeFormat yearMonthDayWeekday({
    Locale? locale,
    DateTimeAlignment? alignment,
    DateTimeLength? length,
    YearStyle? yearStyle,
  }) =>
      DateTimeFormatImpl.build(locale ?? findSystemLocale())
          .ymde(alignment: alignment, length: length, yearStyle: yearStyle);

  /// Formatting the month, day, and time.
  ///
  /// Example:
  /// {@example ../../../example/docs/datetime_format.dart#month_day_time}
  static ZoneableDateTimeFormat monthDayTime({
    Locale? locale,
    DateTimeAlignment? alignment,
    DateTimeLength? length,
    TimePrecision? timePrecision,
  }) => DateTimeFormatImpl.build(locale ?? findSystemLocale())
      .mdt(alignment: alignment, length: length, timePrecision: timePrecision);

  /// Formatting the year, month, day, and time.
  ///
  /// Example:
  /// {@example ../../../example/docs/datetime_format.dart#year_month_day_time}
  static ZoneableDateTimeFormat yearMonthDayTime({
    Locale? locale,
    DateTimeAlignment? alignment,
    DateTimeLength? length,
    TimePrecision? timePrecision,
    YearStyle? yearStyle,
  }) => DateTimeFormatImpl.build(locale ?? findSystemLocale()).ymdt(
    alignment: alignment,
    length: length,
    timePrecision: timePrecision,
    yearStyle: yearStyle,
  );

  /// Formatting the year, month, day, weekday, and time.
  ///
  /// Example:
  /// {@example ../../../example/docs/datetime_format.dart#year_month_day_weekday_time}
  static ZoneableDateTimeFormat yearMonthDayWeekdayTime({
    Locale? locale,
    DateTimeAlignment? alignment,
    DateTimeLength? length,
    TimePrecision? timePrecision,
    YearStyle? yearStyle,
  }) => DateTimeFormatImpl.build(locale ?? findSystemLocale()).ymdet(
    alignment: alignment,
    length: length,
    timePrecision: timePrecision,
    yearStyle: yearStyle,
  );

  /// Formatting just the time.
  ///
  /// Example:
  /// {@example ../../../example/docs/datetime_format.dart#time}
  static ZoneableDateTimeFormat time({
    Locale? locale,
    DateTimeAlignment? alignment,
    DateTimeLength? length,
    TimePrecision? timePrecision,
  }) => DateTimeFormatImpl.build(locale ?? findSystemLocale())
      .t(alignment: alignment, length: length, timePrecision: timePrecision);
}

/// A [DateTimeFormat] that can also format with time zone information.
///
/// This class extends [DateTimeFormat] and provides methods to create a
/// [ZonedDateTimeFormat] with a specific time zone style.
///
/// Example:
/// {@example ../../../example/docs/datetime_format.dart#year_month_day}
abstract final class ZoneableDateTimeFormat extends DateTimeFormat {
  ZoneableDateTimeFormat._() : super._();

  /// Returns a [ZonedDateTimeFormat] that formats the datetime with a
  /// short time zone name.
  ZonedDateTimeFormat withTimeZoneShort();

  /// Returns a [ZonedDateTimeFormat] that formats the datetime with a
  /// long time zone name.
  ZonedDateTimeFormat withTimeZoneLong();

  /// Returns a [ZonedDateTimeFormat] that formats the datetime with a
  /// short localized GMT format (e.g. "GMT-8").
  ZonedDateTimeFormat withTimeZoneShortOffset();

  /// Returns a [ZonedDateTimeFormat] that formats the datetime with a
  /// long localized GMT format (e.g. "GMT-08:00").
  ZonedDateTimeFormat withTimeZoneLongOffset();

  /// Returns a [ZonedDateTimeFormat] that formats the datetime with a
  /// short generic non-location format (e.g. "PT").
  ZonedDateTimeFormat withTimeZoneShortGeneric();

  /// Returns a [ZonedDateTimeFormat] that formats the datetime with a
  /// long generic non-location format (e.g. "Pacific Time").
  ZonedDateTimeFormat withTimeZoneLongGeneric();
}

/// A formatter that formats a [DateTime] and an IANA time zone string.
///
/// Example:
/// {@example ../../../example/docs/datetime_format.dart#datetime_format}
abstract final class ZonedDateTimeFormat {
  ZonedDateTimeFormat._();

  /// Formats the given [datetime] and [timeZone] into a string according to the
  /// formatter's configured locale and options.
  String format(DateTime datetime, String timeZone);
}
