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

/// The fields of a date formatter, named after the ICU4X date field sets.
enum DateFields { d, e, m, md, mde, y, ym, ymd, ymde }

/// Creates the Gregorian range formatter for [fields].
icu.DateRangeFormatterGregorian _rangeFormatter(
  DateFields fields,
  icu.Locale locale,
  icu.DateTimeAlignment? alignment,
  icu.DateTimeLength? length,
  icu.YearStyle? yearStyle,
) {
  final lengthOrShort = length ?? icu.DateTimeLength.short;
  return switch (fields) {
    DateFields.d => icu.DateRangeFormatterGregorian.d(
      locale,
      alignment: alignment,
      length: lengthOrShort,
    ),
    DateFields.e => icu.DateRangeFormatterGregorian.e(locale, length),
    DateFields.m => icu.DateRangeFormatterGregorian.m(
      locale,
      alignment: alignment,
      length: lengthOrShort,
    ),
    DateFields.md => icu.DateRangeFormatterGregorian.md(
      locale,
      alignment: alignment,
      length: lengthOrShort,
    ),
    DateFields.mde => icu.DateRangeFormatterGregorian.mde(
      locale,
      alignment: alignment,
      length: lengthOrShort,
    ),
    DateFields.y => icu.DateRangeFormatterGregorian.y(
      locale,
      alignment: alignment,
      length: lengthOrShort,
      yearStyle: yearStyle,
    ),
    DateFields.ym => icu.DateRangeFormatterGregorian.ym(
      locale,
      alignment: alignment,
      length: lengthOrShort,
      yearStyle: yearStyle,
    ),
    DateFields.ymd => icu.DateRangeFormatterGregorian.ymd(
      locale,
      alignment: alignment,
      length: lengthOrShort,
      yearStyle: yearStyle,
    ),
    DateFields.ymde => icu.DateRangeFormatterGregorian.ymde(
      locale,
      alignment: alignment,
      length: lengthOrShort,
      yearStyle: yearStyle,
    ),
  };
}

/// Creates the formatter for [fields] in the calendar of [locale].
icu.DateFormatter _calendarFormatter(
  DateFields fields,
  icu.Locale locale,
  icu.DateTimeAlignment? alignment,
  icu.DateTimeLength? length,
  icu.YearStyle? yearStyle,
) {
  final lengthOrShort = length ?? icu.DateTimeLength.short;
  return switch (fields) {
    DateFields.d => icu.DateFormatter.d(
      locale,
      alignment: alignment,
      length: lengthOrShort,
    ),
    DateFields.e => icu.DateFormatter.e(locale, length),
    DateFields.m => icu.DateFormatter.m(
      locale,
      alignment: alignment,
      length: lengthOrShort,
    ),
    DateFields.md => icu.DateFormatter.md(
      locale,
      alignment: alignment,
      length: lengthOrShort,
    ),
    DateFields.mde => icu.DateFormatter.mde(
      locale,
      alignment: alignment,
      length: lengthOrShort,
    ),
    DateFields.y => icu.DateFormatter.y(
      locale,
      alignment: alignment,
      length: lengthOrShort,
      yearStyle: yearStyle,
    ),
    DateFields.ym => icu.DateFormatter.ym(
      locale,
      alignment: alignment,
      length: lengthOrShort,
      yearStyle: yearStyle,
    ),
    DateFields.ymd => icu.DateFormatter.ymd(
      locale,
      alignment: alignment,
      length: lengthOrShort,
      yearStyle: yearStyle,
    ),
    DateFields.ymde => icu.DateFormatter.ymde(
      locale,
      alignment: alignment,
      length: lengthOrShort,
      yearStyle: yearStyle,
    ),
  };
}

/// Creates the range formatter for [fields] in the calendar of [locale].
icu.DateRangeFormatter _calendarRangeFormatter(
  DateFields fields,
  icu.Locale locale,
  icu.DateTimeAlignment? alignment,
  icu.DateTimeLength? length,
  icu.YearStyle? yearStyle,
) {
  final lengthOrShort = length ?? icu.DateTimeLength.short;
  return switch (fields) {
    DateFields.d => icu.DateRangeFormatter.d(
      locale,
      alignment: alignment,
      length: lengthOrShort,
    ),
    DateFields.e => icu.DateRangeFormatter.e(locale, length),
    DateFields.m => icu.DateRangeFormatter.m(
      locale,
      alignment: alignment,
      length: lengthOrShort,
    ),
    DateFields.md => icu.DateRangeFormatter.md(
      locale,
      alignment: alignment,
      length: lengthOrShort,
    ),
    DateFields.mde => icu.DateRangeFormatter.mde(
      locale,
      alignment: alignment,
      length: lengthOrShort,
    ),
    DateFields.y => icu.DateRangeFormatter.y(
      locale,
      alignment: alignment,
      length: lengthOrShort,
      yearStyle: yearStyle,
    ),
    DateFields.ym => icu.DateRangeFormatter.ym(
      locale,
      alignment: alignment,
      length: lengthOrShort,
      yearStyle: yearStyle,
    ),
    DateFields.ymd => icu.DateRangeFormatter.ymd(
      locale,
      alignment: alignment,
      length: lengthOrShort,
      yearStyle: yearStyle,
    ),
    DateFields.ymde => icu.DateRangeFormatter.ymde(
      locale,
      alignment: alignment,
      length: lengthOrShort,
      yearStyle: yearStyle,
    ),
  };
}

/// Wraps an [icu.DateFormatterGregorian].
///
/// Formatting in another calendar goes through [withCalendar], so that the
/// non-Gregorian calendars can be tree-shaken if it is never called.
class DateFormatterX extends FormatterImpl {
  final icu.DateFormatterGregorian formatter;
  final DateTimeFormatImpl impl;
  final icu.Locale localeX;
  final DateFields fields;
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.YearStyle? yearStyle;

  DateFormatterX.d(this.impl, this.localeX, this.alignment, this.length)
    : fields = DateFields.d,
      yearStyle = null,
      formatter = icu.DateFormatterGregorian.d(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      ),
      super(impl);

  DateFormatterX.m(this.impl, this.localeX, this.alignment, this.length)
    : fields = DateFields.m,
      yearStyle = null,
      formatter = icu.DateFormatterGregorian.m(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      ),
      super(impl);

  DateFormatterX.md(this.impl, this.localeX, this.alignment, this.length)
    : fields = DateFields.md,
      yearStyle = null,
      formatter = icu.DateFormatterGregorian.md(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      ),
      super(impl);

  DateFormatterX.e(this.impl, this.localeX, this.length)
    : fields = DateFields.e,
      alignment = null,
      yearStyle = null,
      formatter = icu.DateFormatterGregorian.e(localeX, length),
      super(impl);

  DateFormatterX.mde(this.impl, this.localeX, this.alignment, this.length)
    : fields = DateFields.mde,
      yearStyle = null,
      formatter = icu.DateFormatterGregorian.mde(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      ),
      super(impl);

  DateFormatterX.ym(
    this.impl,
    this.localeX,
    this.alignment,
    this.length,
    this.yearStyle,
  ) : fields = DateFields.ym,
      formatter = icu.DateFormatterGregorian.ym(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      ),
      super(impl);

  DateFormatterX.y(
    this.impl,
    this.localeX,
    this.alignment,
    this.length,
    this.yearStyle,
  ) : fields = DateFields.y,
      formatter = icu.DateFormatterGregorian.y(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      ),
      super(impl);

  DateFormatterX.ymd(
    this.impl,
    this.localeX,
    this.alignment,
    this.length,
    this.yearStyle,
  ) : fields = DateFields.ymd,
      formatter = icu.DateFormatterGregorian.ymd(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      ),
      super(impl);

  DateFormatterX.ymde(
    this.impl,
    this.localeX,
    this.alignment,
    this.length,
    this.yearStyle,
  ) : fields = DateFields.ymde,
      formatter = icu.DateFormatterGregorian.ymde(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      ),
      super(impl);

  /// Created lazily, so that range formatting can be tree-shaken if
  /// `formatRange` is never called.
  late final icu.DateRangeFormatterGregorian rangeFormatter = _rangeFormatter(
    fields,
    localeX,
    alignment,
    length,
    yearStyle,
  );

  @override
  String formatInternal(DateTime datetime) =>
      formatter.formatIso(datetime.toX.$1);

  @override
  String formatRangeInternal(DateTime start, DateTime end) =>
      rangeFormatter.formatIso(start.toX.$1, end.toX.$1);

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) =>
      DateFormatterCalendarX(
        impl,
        localeWithCalendar(impl, calendar),
        fields,
        alignment,
        length,
        yearStyle,
      );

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

/// Wraps an [icu.DateFormatterGregorian] for standalone formatters.
class DateFormatterUX extends FormatterStandaloneImpl {
  final icu.DateFormatterGregorian formatter;
  final DateTimeFormatImpl impl;
  final icu.Locale localeX;
  final DateFields fields;
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.YearStyle? yearStyle;

  DateFormatterUX.m(this.impl, this.localeX, this.alignment, this.length)
    : fields = DateFields.m,
      yearStyle = null,
      formatter = icu.DateFormatterGregorian.m(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      ),
      super(impl);

  DateFormatterUX.y(
    this.impl,
    this.localeX,
    this.alignment,
    this.length,
    this.yearStyle,
  ) : fields = DateFields.y,
      formatter = icu.DateFormatterGregorian.y(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      ),
      super(impl);

  /// Created lazily, so that range formatting can be tree-shaken if
  /// `formatRange` is never called.
  late final icu.DateRangeFormatterGregorian rangeFormatter = _rangeFormatter(
    fields,
    localeX,
    alignment,
    length,
    yearStyle,
  );

  @override
  String formatInternal(DateTime datetime) =>
      formatter.formatIso(datetime.toX.$1);

  @override
  String formatRangeInternal(DateTime start, DateTime end) =>
      rangeFormatter.formatIso(start.toX.$1, end.toX.$1);

  @override
  DateTimeFormatterStandalone withCalendar([Calendar? calendar]) =>
      DateFormatterCalendarUX(
        impl,
        localeWithCalendar(impl, calendar),
        fields,
        alignment,
        length,
        yearStyle,
      );
}

/// Wraps an [icu.ZonedDateFormatterGregorian].
class DateFormatterZonedX extends FormatterZonedImpl {
  final DateFormatterX dateFormatter;
  final icu.ZonedDateFormatterGregorian formatter;

  DateFormatterZonedX.short(this.dateFormatter)
    : formatter = icu.ZonedDateFormatterGregorian.specificShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.short);

  DateFormatterZonedX.long(this.dateFormatter)
    : formatter = icu.ZonedDateFormatterGregorian.specificLong(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.long);

  DateFormatterZonedX.shortOffset(this.dateFormatter)
    : formatter = icu.ZonedDateFormatterGregorian.localizedOffsetShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.shortOffset);

  DateFormatterZonedX.longOffset(this.dateFormatter)
    : formatter = icu.ZonedDateFormatterGregorian.localizedOffsetLong(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.longOffset);

  DateFormatterZonedX.shortGeneric(this.dateFormatter)
    : formatter = icu.ZonedDateFormatterGregorian.genericShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.shortGeneric);

  DateFormatterZonedX.longGeneric(this.dateFormatter)
    : formatter = icu.ZonedDateFormatterGregorian.genericLong(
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

/// Wraps an [icu.DateFormatter], which formats in the calendar of its locale.
///
/// Only created by `withCalendar`.
class DateFormatterCalendarX extends FormatterImpl {
  final DateTimeFormatImpl impl;
  final icu.Locale localeX;
  final DateFields fields;
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.YearStyle? yearStyle;

  DateFormatterCalendarX(
    this.impl,
    this.localeX,
    this.fields,
    this.alignment,
    this.length,
    this.yearStyle,
  ) : super(impl);

  late final icu.DateFormatter formatter = _calendarFormatter(
    fields,
    localeX,
    alignment,
    length,
    yearStyle,
  );

  late final icu.DateRangeFormatter rangeFormatter = _calendarRangeFormatter(
    fields,
    localeX,
    alignment,
    length,
    yearStyle,
  );

  @override
  String formatInternal(DateTime datetime) =>
      formatter.formatIso(datetime.toX.$1);

  @override
  String formatRangeInternal(DateTime start, DateTime end) =>
      rangeFormatter.formatIso(start.toX.$1, end.toX.$1);

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) =>
      DateFormatterCalendarX(
        impl,
        localeWithCalendar(impl, calendar),
        fields,
        alignment,
        length,
        yearStyle,
      );

  @override
  ZonedDateTimeFormatter withTimeZoneShort() =>
      DateFormatterCalendarZonedX.short(this);

  @override
  ZonedDateTimeFormatter withTimeZoneLong() =>
      DateFormatterCalendarZonedX.long(this);

  @override
  ZonedDateTimeFormatter withTimeZoneShortOffset() =>
      DateFormatterCalendarZonedX.shortOffset(this);

  @override
  ZonedDateTimeFormatter withTimeZoneLongOffset() =>
      DateFormatterCalendarZonedX.longOffset(this);

  @override
  ZonedDateTimeFormatter withTimeZoneShortGeneric() =>
      DateFormatterCalendarZonedX.shortGeneric(this);

  @override
  ZonedDateTimeFormatter withTimeZoneLongGeneric() =>
      DateFormatterCalendarZonedX.longGeneric(this);
}

/// Wraps an [icu.DateFormatter] for standalone formatters.
///
/// Only created by `withCalendar`.
class DateFormatterCalendarUX extends FormatterStandaloneImpl {
  final DateTimeFormatImpl impl;
  final icu.Locale localeX;
  final DateFields fields;
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.YearStyle? yearStyle;

  DateFormatterCalendarUX(
    this.impl,
    this.localeX,
    this.fields,
    this.alignment,
    this.length,
    this.yearStyle,
  ) : super(impl);

  late final icu.DateFormatter formatter = _calendarFormatter(
    fields,
    localeX,
    alignment,
    length,
    yearStyle,
  );

  late final icu.DateRangeFormatter rangeFormatter = _calendarRangeFormatter(
    fields,
    localeX,
    alignment,
    length,
    yearStyle,
  );

  @override
  String formatInternal(DateTime datetime) =>
      formatter.formatIso(datetime.toX.$1);

  @override
  String formatRangeInternal(DateTime start, DateTime end) =>
      rangeFormatter.formatIso(start.toX.$1, end.toX.$1);

  @override
  DateTimeFormatterStandalone withCalendar([Calendar? calendar]) =>
      DateFormatterCalendarUX(
        impl,
        localeWithCalendar(impl, calendar),
        fields,
        alignment,
        length,
        yearStyle,
      );
}

/// Wraps an [icu.ZonedDateFormatter].
class DateFormatterCalendarZonedX extends FormatterZonedImpl {
  final DateFormatterCalendarX dateFormatter;
  final icu.ZonedDateFormatter formatter;

  DateFormatterCalendarZonedX.short(this.dateFormatter)
    : formatter = icu.ZonedDateFormatter.specificShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.short);

  DateFormatterCalendarZonedX.long(this.dateFormatter)
    : formatter = icu.ZonedDateFormatter.specificLong(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.long);

  DateFormatterCalendarZonedX.shortOffset(this.dateFormatter)
    : formatter = icu.ZonedDateFormatter.localizedOffsetShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.shortOffset);

  DateFormatterCalendarZonedX.longOffset(this.dateFormatter)
    : formatter = icu.ZonedDateFormatter.localizedOffsetLong(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.longOffset);

  DateFormatterCalendarZonedX.shortGeneric(this.dateFormatter)
    : formatter = icu.ZonedDateFormatter.genericShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.shortGeneric);

  DateFormatterCalendarZonedX.longGeneric(this.dateFormatter)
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
