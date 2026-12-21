// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Date range formatting in ICU4X is still an experimental component;
// package:intl4x forwards the @experimental annotation on its public
// formatRange API.
// ignore_for_file: experimental_member_use

import 'package:icu4x/icu4x.dart' as icu;

import '../datetime_format_impl.dart';
import '../datetime_format_options.dart';
import 'datetime_format_4x.dart';

/// Wraps an [icu.DateFormatter]
final class DateFormatterX extends FormatterImpl {
  final icu.DateFormatter formatter;
  final icu.DateRangeFormatterGregorian rangeFormatter;
  final DateTimeFormatImpl impl;
  final icu.Locale localeX;

  DateFormatterX.d(
    this.impl,
    this.localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
  ) : formatter = icu.DateFormatter.d(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      ),
      rangeFormatter = icu.DateRangeFormatterGregorian.d(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      ),
      super(impl);

  DateFormatterX.m(
    this.impl,
    this.localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
  ) : formatter = icu.DateFormatter.m(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      ),
      rangeFormatter = icu.DateRangeFormatterGregorian.m(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      ),
      super(impl);

  DateFormatterX.md(
    this.impl,
    this.localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
  ) : formatter = icu.DateFormatter.md(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      ),
      rangeFormatter = icu.DateRangeFormatterGregorian.md(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      ),
      super(impl);

  DateFormatterX.e(this.impl, this.localeX, icu.DateTimeLength? length)
    : formatter = icu.DateFormatter.e(localeX, length),
      rangeFormatter = icu.DateRangeFormatterGregorian.e(localeX, length),
      super(impl);

  DateFormatterX.mde(
    this.impl,
    this.localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
  ) : formatter = icu.DateFormatter.mde(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      ),
      rangeFormatter = icu.DateRangeFormatterGregorian.mde(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      ),
      super(impl);

  DateFormatterX.ym(
    this.impl,
    this.localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
    icu.YearStyle? yearStyle,
  ) : formatter = icu.DateFormatter.ym(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      ),
      rangeFormatter = icu.DateRangeFormatterGregorian.ym(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      ),
      super(impl);

  DateFormatterX.y(
    this.impl,
    this.localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
    icu.YearStyle? yearStyle,
  ) : formatter = icu.DateFormatter.y(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      ),
      rangeFormatter = icu.DateRangeFormatterGregorian.y(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      ),
      super(impl);

  DateFormatterX.ymd(
    this.impl,
    this.localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
    icu.YearStyle? yearStyle,
  ) : formatter = icu.DateFormatter.ymd(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      ),
      rangeFormatter = icu.DateRangeFormatterGregorian.ymd(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      ),
      super(impl);

  DateFormatterX.ymde(
    this.impl,
    this.localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
    icu.YearStyle? yearStyle,
  ) : formatter = icu.DateFormatter.ymde(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      ),
      rangeFormatter = icu.DateRangeFormatterGregorian.ymde(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      ),
      super(impl);

  @override
  String formatInternal(DateTime datetime) =>
      formatter.formatIso(datetime.toX.$1);

  @override
  String formatRangeInternal(DateTime start, DateTime end) =>
      rangeFormatter.formatIso(start.toX.$1, end.toX.$1);

  @override
  ZonedDateTimeFormatter withTimeZoneShort() => DateFormatterZonedX.short(this);

  @override
  ZonedDateTimeFormatter withTimeZoneLong() => DateFormatterZonedX.long(this);

  @override
  ZonedDateTimeFormatter withTimeZoneShortOffset() =>
      DateFormatterZonedX.shortOffset(this);

  @override
  ZonedDateTimeFormatter withTimeZoneLongOffset() =>
      DateFormatterZonedX.longOffset(this);

  @override
  ZonedDateTimeFormatter withTimeZoneShortGeneric() =>
      DateFormatterZonedX.shortGeneric(this);

  @override
  ZonedDateTimeFormatter withTimeZoneLongGeneric() =>
      DateFormatterZonedX.longGeneric(this);
}

/// Wraps an [icu.DateFormatter]
final class DateFormatterUX extends FormatterStandaloneImpl {
  final icu.DateFormatter formatter;
  final icu.DateRangeFormatterGregorian rangeFormatter;
  final DateTimeFormatImpl impl;
  final icu.Locale localeX;

  DateFormatterUX.m(
    this.impl,
    this.localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
  ) : formatter = icu.DateFormatter.m(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      ),
      rangeFormatter = icu.DateRangeFormatterGregorian.m(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      ),
      super(impl);

  DateFormatterUX.y(
    this.impl,
    this.localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
    icu.YearStyle? yearStyle,
  ) : formatter = icu.DateFormatter.y(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      ),
      rangeFormatter = icu.DateRangeFormatterGregorian.y(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      ),
      super(impl);

  @override
  String formatInternal(DateTime datetime) =>
      formatter.formatIso(datetime.toX.$1);

  @override
  String formatRangeInternal(DateTime start, DateTime end) =>
      rangeFormatter.formatIso(start.toX.$1, end.toX.$1);
}

/// Wraps an [icu.ZonedDateFormatter]
final class DateFormatterZonedX extends FormatterZonedImpl {
  final DateFormatterX dateFormatter;
  final icu.ZonedDateFormatter formatter;

  DateFormatterZonedX.short(this.dateFormatter)
    : formatter = icu.ZonedDateFormatter.specificShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.short);

  DateFormatterZonedX.long(this.dateFormatter)
    : formatter = icu.ZonedDateFormatter.specificLong(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),

      super(dateFormatter.impl, TimeZoneType.long);

  DateFormatterZonedX.shortOffset(this.dateFormatter)
    : formatter = icu.ZonedDateFormatter.localizedOffsetShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.shortOffset);

  DateFormatterZonedX.longOffset(this.dateFormatter)
    : formatter = icu.ZonedDateFormatter.localizedOffsetLong(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.longOffset);

  DateFormatterZonedX.shortGeneric(this.dateFormatter)
    : formatter = icu.ZonedDateFormatter.genericShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.shortGeneric);

  DateFormatterZonedX.longGeneric(this.dateFormatter)
    : formatter = icu.ZonedDateFormatter.genericLong(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.longGeneric);

  @override
  String formatInternal(DateTime datetime, String timeZone) {
    final (isoDate, time) = datetime.toX;
    final timeZoneX = timeZoneToX(timeZone, datetime, isoDate, time);

    return formatter.formatIso(isoDate, timeZoneX);
  }
}
