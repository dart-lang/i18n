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

/// Creates the range formatter for [fields].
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

/// Wraps an [icu.DateFormatter]
class DateFormatterX extends FormatterImpl {
  final icu.DateFormatter formatter;
  final DateTimeFormatImpl impl;
  final icu.Locale localeX;
  final DateFields fields;
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.YearStyle? yearStyle;

  DateFormatterX.d(this.impl, this.localeX, this.alignment, this.length)
    : fields = DateFields.d,
      yearStyle = null,
      formatter = icu.DateFormatter.d(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      ),
      super(impl);

  DateFormatterX.m(this.impl, this.localeX, this.alignment, this.length)
    : fields = DateFields.m,
      yearStyle = null,
      formatter = icu.DateFormatter.m(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      ),
      super(impl);

  DateFormatterX.md(this.impl, this.localeX, this.alignment, this.length)
    : fields = DateFields.md,
      yearStyle = null,
      formatter = icu.DateFormatter.md(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      ),
      super(impl);

  DateFormatterX.e(this.impl, this.localeX, this.length)
    : fields = DateFields.e,
      alignment = null,
      yearStyle = null,
      formatter = icu.DateFormatter.e(localeX, length),
      super(impl);

  DateFormatterX.mde(this.impl, this.localeX, this.alignment, this.length)
    : fields = DateFields.mde,
      yearStyle = null,
      formatter = icu.DateFormatter.mde(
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
      formatter = icu.DateFormatter.ym(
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
      formatter = icu.DateFormatter.y(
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
      formatter = icu.DateFormatter.ymd(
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
      formatter = icu.DateFormatter.ymde(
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
class DateFormatterUX extends FormatterStandaloneImpl {
  final icu.DateFormatter formatter;
  final DateTimeFormatImpl impl;
  final icu.Locale localeX;
  final DateFields fields;
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.YearStyle? yearStyle;

  DateFormatterUX.m(this.impl, this.localeX, this.alignment, this.length)
    : fields = DateFields.m,
      yearStyle = null,
      formatter = icu.DateFormatter.m(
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
      formatter = icu.DateFormatter.y(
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
}

/// Wraps an [icu.ZonedDateFormatter]
class DateFormatterZonedX extends FormatterZonedImpl {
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
