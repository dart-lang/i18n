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

/// The fields of a datetime formatter, named after the ICU4X field sets.
enum DateTimeFields { mdt, ymdt, ymdet }

/// Wraps an [icu.DateTimeFormatter]
class DateTimeFormatterX extends FormatterImpl {
  final icu.DateTimeFormatter formatter;
  final DateTimeFormatImpl impl;
  final icu.Locale localeX;
  final DateTimeFields fields;
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.TimePrecision? timePrecision;
  final icu.YearStyle? yearStyle;

  DateTimeFormatterX.mdt(
    this.impl,
    this.localeX,
    this.alignment,
    this.length,
    this.timePrecision,
  ) : fields = DateTimeFields.mdt,
      yearStyle = null,
      formatter = icu.DateTimeFormatter.mdt(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        timePrecision: timePrecision,
      ),
      super(impl);

  DateTimeFormatterX.ymdt(
    this.impl,
    this.localeX,
    this.alignment,
    this.length,
    this.timePrecision,
    this.yearStyle,
  ) : fields = DateTimeFields.ymdt,
      formatter = icu.DateTimeFormatter.ymdt(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        timePrecision: timePrecision,
        yearStyle: yearStyle,
      ),
      super(impl);

  DateTimeFormatterX.ymdet(
    this.impl,
    this.localeX,
    this.alignment,
    this.length,
    this.timePrecision,
    this.yearStyle,
  ) : fields = DateTimeFields.ymdet,
      formatter = icu.DateTimeFormatter.ymdet(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        timePrecision: timePrecision,
        yearStyle: yearStyle,
      ),
      super(impl);

  /// Created lazily, so that range formatting can be tree-shaken if
  /// `formatRange` is never called.
  late final icu.DateTimeRangeFormatterGregorian rangeFormatter =
      switch (fields) {
        DateTimeFields.mdt => icu.DateTimeRangeFormatterGregorian.mdt(
          localeX,
          alignment: alignment,
          length: length ?? icu.DateTimeLength.short,
          timePrecision: timePrecision,
        ),
        DateTimeFields.ymdt => icu.DateTimeRangeFormatterGregorian.ymdt(
          localeX,
          alignment: alignment,
          length: length ?? icu.DateTimeLength.short,
          timePrecision: timePrecision,
          yearStyle: yearStyle,
        ),
        DateTimeFields.ymdet => icu.DateTimeRangeFormatterGregorian.ymdet(
          localeX,
          alignment: alignment,
          length: length ?? icu.DateTimeLength.short,
          timePrecision: timePrecision,
          yearStyle: yearStyle,
        ),
      };

  @override
  String formatInternal(DateTime datetime) {
    final (isoDate, time) = datetime.toX;
    return formatter.formatIso(isoDate, time);
  }

  @override
  String formatRangeInternal(DateTime start, DateTime end) {
    final (startIsoDate, startTime) = start.toX;
    final (endIsoDate, endTime) = end.toX;
    return rangeFormatter.formatIso(
      startIsoDate,
      startTime,
      endIsoDate,
      endTime,
    );
  }

  @override
  ZonedDateTimeFormatter withTimeZoneShort() =>
      DateTimeFormatterZonedX.short(this);

  @override
  ZonedDateTimeFormatter withTimeZoneLong() =>
      DateTimeFormatterZonedX.long(this);

  @override
  ZonedDateTimeFormatter withTimeZoneShortOffset() =>
      DateTimeFormatterZonedX.shortOffset(this);

  @override
  ZonedDateTimeFormatter withTimeZoneLongOffset() =>
      DateTimeFormatterZonedX.longOffset(this);

  @override
  ZonedDateTimeFormatter withTimeZoneShortGeneric() =>
      DateTimeFormatterZonedX.shortGeneric(this);

  @override
  ZonedDateTimeFormatter withTimeZoneLongGeneric() =>
      DateTimeFormatterZonedX.longGeneric(this);
}

/// Wraps an [icu.ZonedDateTimeFormatter]
class DateTimeFormatterZonedX extends FormatterZonedImpl {
  final DateTimeFormatterX dateFormatter;
  final icu.ZonedDateTimeFormatter formatter;

  DateTimeFormatterZonedX.short(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatter.specificShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.short);

  DateTimeFormatterZonedX.long(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatter.specificLong(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.long);

  DateTimeFormatterZonedX.shortOffset(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatter.localizedOffsetShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.shortOffset);

  DateTimeFormatterZonedX.longOffset(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatter.localizedOffsetLong(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.longOffset);

  DateTimeFormatterZonedX.shortGeneric(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatter.genericShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.shortGeneric);

  DateTimeFormatterZonedX.longGeneric(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatter.genericLong(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.longGeneric);

  @override
  String formatInternal(DateTime datetime, String timeZone) {
    final (isoDate, time) = datetime.toX;
    final timeZoneX = timeZoneToX(timeZone, datetime, isoDate, time);

    return formatter.formatIso(isoDate, time, timeZoneX);
  }
}
