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

/// Wraps an [icu.DateTimeFormatterGregorian].
///
/// Formatting in another calendar goes through [withCalendar], so that the
/// non-Gregorian calendars can be tree-shaken if it is never called.
class DateTimeFormatterX extends FormatterImpl {
  final icu.DateTimeFormatterGregorian formatter;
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
      formatter = icu.DateTimeFormatterGregorian.mdt(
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
      formatter = icu.DateTimeFormatterGregorian.ymdt(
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
      formatter = icu.DateTimeFormatterGregorian.ymdet(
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
  DateTimeFormatter withCalendar([Calendar? calendar]) =>
      DateTimeFormatterCalendarX(
        impl,
        localeWithCalendar(impl, calendar),
        fields,
        alignment,
        length,
        timePrecision,
        yearStyle,
      );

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

/// Wraps an [icu.ZonedDateTimeFormatterGregorian].
class DateTimeFormatterZonedX extends FormatterZonedImpl {
  final DateTimeFormatterX dateFormatter;
  final icu.ZonedDateTimeFormatterGregorian formatter;

  DateTimeFormatterZonedX.short(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatterGregorian.specificShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.short);

  DateTimeFormatterZonedX.long(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatterGregorian.specificLong(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.long);

  DateTimeFormatterZonedX.shortOffset(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatterGregorian.localizedOffsetShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.shortOffset);

  DateTimeFormatterZonedX.longOffset(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatterGregorian.localizedOffsetLong(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.longOffset);

  DateTimeFormatterZonedX.shortGeneric(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatterGregorian.genericShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.shortGeneric);

  DateTimeFormatterZonedX.longGeneric(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatterGregorian.genericLong(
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

/// Wraps an [icu.DateTimeFormatter], which formats in the calendar of its
/// locale.
///
/// Only created by `withCalendar`.
class DateTimeFormatterCalendarX extends FormatterImpl {
  final DateTimeFormatImpl impl;
  final icu.Locale localeX;
  final DateTimeFields fields;
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.TimePrecision? timePrecision;
  final icu.YearStyle? yearStyle;

  DateTimeFormatterCalendarX(
    this.impl,
    this.localeX,
    this.fields,
    this.alignment,
    this.length,
    this.timePrecision,
    this.yearStyle,
  ) : super(impl);

  late final icu.DateTimeFormatter formatter = switch (fields) {
    DateTimeFields.mdt => icu.DateTimeFormatter.mdt(
      localeX,
      alignment: alignment,
      length: length ?? icu.DateTimeLength.short,
      timePrecision: timePrecision,
    ),
    DateTimeFields.ymdt => icu.DateTimeFormatter.ymdt(
      localeX,
      alignment: alignment,
      length: length ?? icu.DateTimeLength.short,
      timePrecision: timePrecision,
      yearStyle: yearStyle,
    ),
    DateTimeFields.ymdet => icu.DateTimeFormatter.ymdet(
      localeX,
      alignment: alignment,
      length: length ?? icu.DateTimeLength.short,
      timePrecision: timePrecision,
      yearStyle: yearStyle,
    ),
  };

  late final icu.DateTimeRangeFormatter rangeFormatter = switch (fields) {
    DateTimeFields.mdt => icu.DateTimeRangeFormatter.mdt(
      localeX,
      alignment: alignment,
      length: length ?? icu.DateTimeLength.short,
      timePrecision: timePrecision,
    ),
    DateTimeFields.ymdt => icu.DateTimeRangeFormatter.ymdt(
      localeX,
      alignment: alignment,
      length: length ?? icu.DateTimeLength.short,
      timePrecision: timePrecision,
      yearStyle: yearStyle,
    ),
    DateTimeFields.ymdet => icu.DateTimeRangeFormatter.ymdet(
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
  DateTimeFormatter withCalendar([Calendar? calendar]) =>
      DateTimeFormatterCalendarX(
        impl,
        localeWithCalendar(impl, calendar),
        fields,
        alignment,
        length,
        timePrecision,
        yearStyle,
      );

  @override
  ZonedDateTimeFormatter withTimeZoneShort() =>
      DateTimeFormatterCalendarZonedX.short(this);

  @override
  ZonedDateTimeFormatter withTimeZoneLong() =>
      DateTimeFormatterCalendarZonedX.long(this);

  @override
  ZonedDateTimeFormatter withTimeZoneShortOffset() =>
      DateTimeFormatterCalendarZonedX.shortOffset(this);

  @override
  ZonedDateTimeFormatter withTimeZoneLongOffset() =>
      DateTimeFormatterCalendarZonedX.longOffset(this);

  @override
  ZonedDateTimeFormatter withTimeZoneShortGeneric() =>
      DateTimeFormatterCalendarZonedX.shortGeneric(this);

  @override
  ZonedDateTimeFormatter withTimeZoneLongGeneric() =>
      DateTimeFormatterCalendarZonedX.longGeneric(this);
}

/// Wraps an [icu.ZonedDateTimeFormatter].
class DateTimeFormatterCalendarZonedX extends FormatterZonedImpl {
  final DateTimeFormatterCalendarX dateFormatter;
  final icu.ZonedDateTimeFormatter formatter;

  DateTimeFormatterCalendarZonedX.short(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatter.specificShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.short);

  DateTimeFormatterCalendarZonedX.long(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatter.specificLong(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.long);

  DateTimeFormatterCalendarZonedX.shortOffset(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatter.localizedOffsetShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.shortOffset);

  DateTimeFormatterCalendarZonedX.longOffset(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatter.localizedOffsetLong(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.longOffset);

  DateTimeFormatterCalendarZonedX.shortGeneric(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatter.genericShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.shortGeneric);

  DateTimeFormatterCalendarZonedX.longGeneric(this.dateFormatter)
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
