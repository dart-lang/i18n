// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Date range formatting in ICU4X is still an experimental component;
// package:intl4x forwards the @experimental annotation on its public
// formatRange API.
// ignore_for_file: experimental_member_use

import 'package:icu4x/icu4x.dart' as icu;

import '../../locale/locale_4x.dart';
import '../datetime_format_impl.dart';
import '../datetime_format_options.dart';
import 'datetime_format_4x.dart';

icu.Locale _localeWithCalendar(
  DateTimeFormatImpl impl,
  icu.Locale localeX,
  Calendar? calendar,
) => calendar == null
    ? localeX
    : (impl.locale.withCalendar(calendar) as Locale4x).get4X;

/// Wraps an [icu.DateTimeFormatterGregorian].
abstract class DateTimeFormatterGregorianX extends FormatterImpl {
  final DateTimeFormatImpl impl;
  final icu.Locale localeX;

  DateTimeFormatterGregorianX._(this.impl, this.localeX) : super(impl);

  factory DateTimeFormatterGregorianX.mdt(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
    icu.TimePrecision? timePrecision,
  ) = _DateTimeFormatterGregorianMdt;

  factory DateTimeFormatterGregorianX.ymdt(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
    icu.TimePrecision? timePrecision,
    icu.YearStyle? yearStyle,
  ) = _DateTimeFormatterGregorianYmdt;

  factory DateTimeFormatterGregorianX.ymdet(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
    icu.TimePrecision? timePrecision,
    icu.YearStyle? yearStyle,
  ) = _DateTimeFormatterGregorianYmdet;

  icu.DateTimeFormatterGregorian get formatter;
  icu.DateTimeRangeFormatterGregorian get rangeFormatter;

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
      DateTimeFormatterGregorianZonedX.short(this);

  @override
  ZonedDateTimeFormatter withTimeZoneLong() =>
      DateTimeFormatterGregorianZonedX.long(this);

  @override
  ZonedDateTimeFormatter withTimeZoneShortOffset() =>
      DateTimeFormatterGregorianZonedX.shortOffset(this);

  @override
  ZonedDateTimeFormatter withTimeZoneLongOffset() =>
      DateTimeFormatterGregorianZonedX.longOffset(this);

  @override
  ZonedDateTimeFormatter withTimeZoneShortGeneric() =>
      DateTimeFormatterGregorianZonedX.shortGeneric(this);

  @override
  ZonedDateTimeFormatter withTimeZoneLongGeneric() =>
      DateTimeFormatterGregorianZonedX.longGeneric(this);
}

final class _DateTimeFormatterGregorianMdt extends DateTimeFormatterGregorianX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.TimePrecision? timePrecision;

  _DateTimeFormatterGregorianMdt(
    super.impl,
    super.localeX,
    this.alignment,
    this.length,
    this.timePrecision,
  ) : super._();

  @override
  late final icu.DateTimeFormatterGregorian formatter =
      icu.DateTimeFormatterGregorian.mdt(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        timePrecision: timePrecision,
      );

  @override
  late final icu.DateTimeRangeFormatterGregorian rangeFormatter =
      icu.DateTimeRangeFormatterGregorian.mdt(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        timePrecision: timePrecision,
      );

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) =>
      DateTimeFormatterX.mdt(
        impl,
        _localeWithCalendar(impl, localeX, calendar),
        alignment,
        length,
        timePrecision,
      );
}

final class _DateTimeFormatterGregorianYmdt
    extends DateTimeFormatterGregorianX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.TimePrecision? timePrecision;
  final icu.YearStyle? yearStyle;

  _DateTimeFormatterGregorianYmdt(
    super.impl,
    super.localeX,
    this.alignment,
    this.length,
    this.timePrecision,
    this.yearStyle,
  ) : super._();

  @override
  late final icu.DateTimeFormatterGregorian formatter =
      icu.DateTimeFormatterGregorian.ymdt(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        timePrecision: timePrecision,
        yearStyle: yearStyle,
      );

  @override
  late final icu.DateTimeRangeFormatterGregorian rangeFormatter =
      icu.DateTimeRangeFormatterGregorian.ymdt(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        timePrecision: timePrecision,
        yearStyle: yearStyle,
      );

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) =>
      DateTimeFormatterX.ymdt(
        impl,
        _localeWithCalendar(impl, localeX, calendar),
        alignment,
        length,
        timePrecision,
        yearStyle,
      );
}

final class _DateTimeFormatterGregorianYmdet
    extends DateTimeFormatterGregorianX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.TimePrecision? timePrecision;
  final icu.YearStyle? yearStyle;

  _DateTimeFormatterGregorianYmdet(
    super.impl,
    super.localeX,
    this.alignment,
    this.length,
    this.timePrecision,
    this.yearStyle,
  ) : super._();

  @override
  late final icu.DateTimeFormatterGregorian formatter =
      icu.DateTimeFormatterGregorian.ymdet(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        timePrecision: timePrecision,
        yearStyle: yearStyle,
      );

  @override
  late final icu.DateTimeRangeFormatterGregorian rangeFormatter =
      icu.DateTimeRangeFormatterGregorian.ymdet(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        timePrecision: timePrecision,
        yearStyle: yearStyle,
      );

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) =>
      DateTimeFormatterX.ymdet(
        impl,
        _localeWithCalendar(impl, localeX, calendar),
        alignment,
        length,
        timePrecision,
        yearStyle,
      );
}

/// Wraps an [icu.ZonedDateTimeFormatterGregorian].
class DateTimeFormatterGregorianZonedX extends FormatterZonedImpl {
  final DateTimeFormatterGregorianX dateFormatter;
  final icu.ZonedDateTimeFormatterGregorian formatter;

  DateTimeFormatterGregorianZonedX.short(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatterGregorian.specificShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.short);

  DateTimeFormatterGregorianZonedX.long(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatterGregorian.specificLong(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.long);

  DateTimeFormatterGregorianZonedX.shortOffset(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatterGregorian.localizedOffsetShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.shortOffset);

  DateTimeFormatterGregorianZonedX.longOffset(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatterGregorian.localizedOffsetLong(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.longOffset);

  DateTimeFormatterGregorianZonedX.shortGeneric(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatterGregorian.genericShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.shortGeneric);

  DateTimeFormatterGregorianZonedX.longGeneric(this.dateFormatter)
    : formatter = icu.ZonedDateTimeFormatterGregorian.genericLong(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.longGeneric);

  @override
  String formatInternal(DateTime datetime, String timeZone) {
    final timeZoneX = timeZoneToX(timeZone, datetime);
    final (isoDate, time) = datetime.toX;

    return formatter.formatIso(isoDate, time, timeZoneX);
  }
}

/// Wraps an [icu.DateTimeFormatter] for non-Gregorian calendars.
abstract class DateTimeFormatterX extends FormatterImpl {
  final DateTimeFormatImpl impl;
  final icu.Locale localeX;

  DateTimeFormatterX._(this.impl, this.localeX) : super(impl);

  factory DateTimeFormatterX.mdt(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
    icu.TimePrecision? timePrecision,
  ) = _DateTimeFormatterMdt;

  factory DateTimeFormatterX.ymdt(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
    icu.TimePrecision? timePrecision,
    icu.YearStyle? yearStyle,
  ) = _DateTimeFormatterYmdt;

  factory DateTimeFormatterX.ymdet(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
    icu.TimePrecision? timePrecision,
    icu.YearStyle? yearStyle,
  ) = _DateTimeFormatterYmdet;

  icu.DateTimeFormatter get formatter;
  icu.DateTimeRangeFormatter get rangeFormatter;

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

final class _DateTimeFormatterMdt extends DateTimeFormatterX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.TimePrecision? timePrecision;

  _DateTimeFormatterMdt(
    super.impl,
    super.localeX,
    this.alignment,
    this.length,
    this.timePrecision,
  ) : super._();

  @override
  late final icu.DateTimeFormatter formatter = icu.DateTimeFormatter.mdt(
    localeX,
    alignment: alignment,
    length: length ?? icu.DateTimeLength.short,
    timePrecision: timePrecision,
  );

  @override
  late final icu.DateTimeRangeFormatter rangeFormatter =
      icu.DateTimeRangeFormatter.mdt(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        timePrecision: timePrecision,
      );

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) => calendar == null
      ? this
      : _DateTimeFormatterMdt(
          impl,
          _localeWithCalendar(impl, localeX, calendar),
          alignment,
          length,
          timePrecision,
        );
}

final class _DateTimeFormatterYmdt extends DateTimeFormatterX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.TimePrecision? timePrecision;
  final icu.YearStyle? yearStyle;

  _DateTimeFormatterYmdt(
    super.impl,
    super.localeX,
    this.alignment,
    this.length,
    this.timePrecision,
    this.yearStyle,
  ) : super._();

  @override
  late final icu.DateTimeFormatter formatter = icu.DateTimeFormatter.ymdt(
    localeX,
    alignment: alignment,
    length: length ?? icu.DateTimeLength.short,
    timePrecision: timePrecision,
    yearStyle: yearStyle,
  );

  @override
  late final icu.DateTimeRangeFormatter rangeFormatter =
      icu.DateTimeRangeFormatter.ymdt(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        timePrecision: timePrecision,
        yearStyle: yearStyle,
      );

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) => calendar == null
      ? this
      : _DateTimeFormatterYmdt(
          impl,
          _localeWithCalendar(impl, localeX, calendar),
          alignment,
          length,
          timePrecision,
          yearStyle,
        );
}

final class _DateTimeFormatterYmdet extends DateTimeFormatterX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.TimePrecision? timePrecision;
  final icu.YearStyle? yearStyle;

  _DateTimeFormatterYmdet(
    super.impl,
    super.localeX,
    this.alignment,
    this.length,
    this.timePrecision,
    this.yearStyle,
  ) : super._();

  @override
  late final icu.DateTimeFormatter formatter = icu.DateTimeFormatter.ymdet(
    localeX,
    alignment: alignment,
    length: length ?? icu.DateTimeLength.short,
    timePrecision: timePrecision,
    yearStyle: yearStyle,
  );

  @override
  late final icu.DateTimeRangeFormatter rangeFormatter =
      icu.DateTimeRangeFormatter.ymdet(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        timePrecision: timePrecision,
        yearStyle: yearStyle,
      );

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) => calendar == null
      ? this
      : _DateTimeFormatterYmdet(
          impl,
          _localeWithCalendar(impl, localeX, calendar),
          alignment,
          length,
          timePrecision,
          yearStyle,
        );
}

/// Wraps an [icu.ZonedDateTimeFormatter].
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
    final timeZoneX = timeZoneToX(timeZone, datetime);
    final (isoDate, time) = datetime.toX;

    return formatter.formatIso(isoDate, time, timeZoneX);
  }
}
