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

/// Wraps an [icu.DateFormatterGregorian].
abstract class DateFormatterGregorianX extends FormatterImpl {
  final DateTimeFormatImpl impl;
  final icu.Locale localeX;

  DateFormatterGregorianX._(this.impl, this.localeX) : super(impl);

  factory DateFormatterGregorianX.d(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
  ) = _DateFormatterGregorianD;

  factory DateFormatterGregorianX.e(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeLength? length,
  ) = _DateFormatterGregorianE;

  factory DateFormatterGregorianX.md(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
  ) = _DateFormatterGregorianMd;

  factory DateFormatterGregorianX.mde(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
  ) = _DateFormatterGregorianMde;

  factory DateFormatterGregorianX.ym(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
    icu.YearStyle? yearStyle,
  ) = _DateFormatterGregorianYm;

  factory DateFormatterGregorianX.ymd(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
    icu.YearStyle? yearStyle,
  ) = _DateFormatterGregorianYmd;

  factory DateFormatterGregorianX.ymde(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
    icu.YearStyle? yearStyle,
  ) = _DateFormatterGregorianYmde;

  icu.DateFormatterGregorian get formatter;
  icu.DateRangeFormatterGregorian get rangeFormatter;

  @override
  String formatInternal(DateTime datetime) =>
      formatter.formatIso(datetime.toX.$1);

  @override
  String formatRangeInternal(DateTime start, DateTime end) =>
      rangeFormatter.formatIso(start.toX.$1, end.toX.$1);

  @override
  ZonedDateTimeFormatter withTimeZoneShort() =>
      DateFormatterGregorianZonedX.short(this);

  @override
  ZonedDateTimeFormatter withTimeZoneLong() =>
      DateFormatterGregorianZonedX.long(this);

  @override
  ZonedDateTimeFormatter withTimeZoneShortOffset() =>
      DateFormatterGregorianZonedX.shortOffset(this);

  @override
  ZonedDateTimeFormatter withTimeZoneLongOffset() =>
      DateFormatterGregorianZonedX.longOffset(this);

  @override
  ZonedDateTimeFormatter withTimeZoneShortGeneric() =>
      DateFormatterGregorianZonedX.shortGeneric(this);

  @override
  ZonedDateTimeFormatter withTimeZoneLongGeneric() =>
      DateFormatterGregorianZonedX.longGeneric(this);
}

final class _DateFormatterGregorianD extends DateFormatterGregorianX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;

  _DateFormatterGregorianD(
    super.impl,
    super.localeX,
    this.alignment,
    this.length,
  ) : super._();

  @override
  late final icu.DateFormatterGregorian formatter =
      icu.DateFormatterGregorian.d(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      );

  @override
  late final icu.DateRangeFormatterGregorian rangeFormatter =
      icu.DateRangeFormatterGregorian.d(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      );

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) => DateFormatterX.d(
    impl,
    _localeWithCalendar(impl, localeX, calendar),
    alignment,
    length,
  );
}

final class _DateFormatterGregorianE extends DateFormatterGregorianX {
  final icu.DateTimeLength? length;

  _DateFormatterGregorianE(super.impl, super.localeX, this.length) : super._();

  @override
  late final icu.DateFormatterGregorian formatter =
      icu.DateFormatterGregorian.e(localeX, length);

  @override
  late final icu.DateRangeFormatterGregorian rangeFormatter =
      icu.DateRangeFormatterGregorian.e(localeX, length);

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) => DateFormatterX.e(
    impl,
    _localeWithCalendar(impl, localeX, calendar),
    length,
  );
}

final class _DateFormatterGregorianMd extends DateFormatterGregorianX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;

  _DateFormatterGregorianMd(
    super.impl,
    super.localeX,
    this.alignment,
    this.length,
  ) : super._();

  @override
  late final icu.DateFormatterGregorian formatter =
      icu.DateFormatterGregorian.md(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      );

  @override
  late final icu.DateRangeFormatterGregorian rangeFormatter =
      icu.DateRangeFormatterGregorian.md(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      );

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) => DateFormatterX.md(
    impl,
    _localeWithCalendar(impl, localeX, calendar),
    alignment,
    length,
  );
}

final class _DateFormatterGregorianMde extends DateFormatterGregorianX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;

  _DateFormatterGregorianMde(
    super.impl,
    super.localeX,
    this.alignment,
    this.length,
  ) : super._();

  @override
  late final icu.DateFormatterGregorian formatter =
      icu.DateFormatterGregorian.mde(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      );

  @override
  late final icu.DateRangeFormatterGregorian rangeFormatter =
      icu.DateRangeFormatterGregorian.mde(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      );

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) => DateFormatterX.mde(
    impl,
    _localeWithCalendar(impl, localeX, calendar),
    alignment,
    length,
  );
}

final class _DateFormatterGregorianYm extends DateFormatterGregorianX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.YearStyle? yearStyle;

  _DateFormatterGregorianYm(
    super.impl,
    super.localeX,
    this.alignment,
    this.length,
    this.yearStyle,
  ) : super._();

  @override
  late final icu.DateFormatterGregorian formatter =
      icu.DateFormatterGregorian.ym(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      );

  @override
  late final icu.DateRangeFormatterGregorian rangeFormatter =
      icu.DateRangeFormatterGregorian.ym(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      );

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) => DateFormatterX.ym(
    impl,
    _localeWithCalendar(impl, localeX, calendar),
    alignment,
    length,
    yearStyle,
  );
}

final class _DateFormatterGregorianYmd extends DateFormatterGregorianX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.YearStyle? yearStyle;

  _DateFormatterGregorianYmd(
    super.impl,
    super.localeX,
    this.alignment,
    this.length,
    this.yearStyle,
  ) : super._();

  @override
  late final icu.DateFormatterGregorian formatter =
      icu.DateFormatterGregorian.ymd(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      );

  @override
  late final icu.DateRangeFormatterGregorian rangeFormatter =
      icu.DateRangeFormatterGregorian.ymd(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      );

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) => DateFormatterX.ymd(
    impl,
    _localeWithCalendar(impl, localeX, calendar),
    alignment,
    length,
    yearStyle,
  );
}

final class _DateFormatterGregorianYmde extends DateFormatterGregorianX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.YearStyle? yearStyle;

  _DateFormatterGregorianYmde(
    super.impl,
    super.localeX,
    this.alignment,
    this.length,
    this.yearStyle,
  ) : super._();

  @override
  late final icu.DateFormatterGregorian formatter =
      icu.DateFormatterGregorian.ymde(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      );

  @override
  late final icu.DateRangeFormatterGregorian rangeFormatter =
      icu.DateRangeFormatterGregorian.ymde(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      );

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) => DateFormatterX.ymde(
    impl,
    _localeWithCalendar(impl, localeX, calendar),
    alignment,
    length,
    yearStyle,
  );
}

/// Wraps an [icu.DateFormatterGregorian] for standalone formatters.
abstract class DateFormatterGregorianUX extends FormatterStandaloneImpl {
  final DateTimeFormatImpl impl;
  final icu.Locale localeX;

  DateFormatterGregorianUX._(this.impl, this.localeX) : super(impl);

  factory DateFormatterGregorianUX.m(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
  ) = _DateFormatterGregorianM;

  factory DateFormatterGregorianUX.y(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
    icu.YearStyle? yearStyle,
  ) = _DateFormatterGregorianY;

  icu.DateFormatterGregorian get formatter;
  icu.DateRangeFormatterGregorian get rangeFormatter;

  @override
  String formatInternal(DateTime datetime) =>
      formatter.formatIso(datetime.toX.$1);

  @override
  String formatRangeInternal(DateTime start, DateTime end) =>
      rangeFormatter.formatIso(start.toX.$1, end.toX.$1);
}

final class _DateFormatterGregorianM extends DateFormatterGregorianUX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;

  _DateFormatterGregorianM(
    super.impl,
    super.localeX,
    this.alignment,
    this.length,
  ) : super._();

  @override
  late final icu.DateFormatterGregorian formatter =
      icu.DateFormatterGregorian.m(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      );

  @override
  late final icu.DateRangeFormatterGregorian rangeFormatter =
      icu.DateRangeFormatterGregorian.m(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
      );

  @override
  DateTimeFormatterStandalone withCalendar([Calendar? calendar]) =>
      DateFormatterUX.m(
        impl,
        _localeWithCalendar(impl, localeX, calendar),
        alignment,
        length,
      );
}

final class _DateFormatterGregorianY extends DateFormatterGregorianUX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.YearStyle? yearStyle;

  _DateFormatterGregorianY(
    super.impl,
    super.localeX,
    this.alignment,
    this.length,
    this.yearStyle,
  ) : super._();

  @override
  late final icu.DateFormatterGregorian formatter =
      icu.DateFormatterGregorian.y(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      );

  @override
  late final icu.DateRangeFormatterGregorian rangeFormatter =
      icu.DateRangeFormatterGregorian.y(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      );

  @override
  DateTimeFormatterStandalone withCalendar([Calendar? calendar]) =>
      DateFormatterUX.y(
        impl,
        _localeWithCalendar(impl, localeX, calendar),
        alignment,
        length,
        yearStyle,
      );
}

/// Wraps an [icu.ZonedDateFormatterGregorian].
class DateFormatterGregorianZonedX extends FormatterZonedImpl {
  final DateFormatterGregorianX dateFormatter;
  final icu.ZonedDateFormatterGregorian formatter;

  DateFormatterGregorianZonedX.short(this.dateFormatter)
    : formatter = icu.ZonedDateFormatterGregorian.specificShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.short);

  DateFormatterGregorianZonedX.long(this.dateFormatter)
    : formatter = icu.ZonedDateFormatterGregorian.specificLong(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.long);

  DateFormatterGregorianZonedX.shortOffset(this.dateFormatter)
    : formatter = icu.ZonedDateFormatterGregorian.localizedOffsetShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.shortOffset);

  DateFormatterGregorianZonedX.longOffset(this.dateFormatter)
    : formatter = icu.ZonedDateFormatterGregorian.localizedOffsetLong(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.longOffset);

  DateFormatterGregorianZonedX.shortGeneric(this.dateFormatter)
    : formatter = icu.ZonedDateFormatterGregorian.genericShort(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.shortGeneric);

  DateFormatterGregorianZonedX.longGeneric(this.dateFormatter)
    : formatter = icu.ZonedDateFormatterGregorian.genericLong(
        dateFormatter.localeX,
        dateFormatter.formatter,
      ),
      super(dateFormatter.impl, TimeZoneType.longGeneric);

  @override
  String formatInternal(DateTime datetime, String timeZone) {
    final timeZoneX = timeZoneToX(timeZone, datetime);
    final (isoDate, _) = datetime.toX;

    return formatter.formatIso(isoDate, timeZoneX);
  }
}

/// Wraps an [icu.DateFormatter] for non-Gregorian calendars.
abstract class DateFormatterX extends FormatterImpl {
  final DateTimeFormatImpl impl;
  final icu.Locale localeX;

  DateFormatterX._(this.impl, this.localeX) : super(impl);

  factory DateFormatterX.d(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
  ) = _DateFormatterD;

  factory DateFormatterX.e(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeLength? length,
  ) = _DateFormatterE;

  factory DateFormatterX.md(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
  ) = _DateFormatterMd;

  factory DateFormatterX.mde(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
  ) = _DateFormatterMde;

  factory DateFormatterX.ym(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
    icu.YearStyle? yearStyle,
  ) = _DateFormatterYm;

  factory DateFormatterX.ymd(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
    icu.YearStyle? yearStyle,
  ) = _DateFormatterYmd;

  factory DateFormatterX.ymde(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
    icu.YearStyle? yearStyle,
  ) = _DateFormatterYmde;

  icu.DateFormatter get formatter;
  icu.DateRangeFormatter get rangeFormatter;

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

final class _DateFormatterD extends DateFormatterX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;

  _DateFormatterD(super.impl, super.localeX, this.alignment, this.length)
    : super._();

  @override
  late final icu.DateFormatter formatter = icu.DateFormatter.d(
    localeX,
    alignment: alignment,
    length: length ?? icu.DateTimeLength.short,
  );

  @override
  late final icu.DateRangeFormatter rangeFormatter = icu.DateRangeFormatter.d(
    localeX,
    alignment: alignment,
    length: length ?? icu.DateTimeLength.short,
  );

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) => calendar == null
      ? this
      : _DateFormatterD(
          impl,
          _localeWithCalendar(impl, localeX, calendar),
          alignment,
          length,
        );
}

final class _DateFormatterE extends DateFormatterX {
  final icu.DateTimeLength? length;

  _DateFormatterE(super.impl, super.localeX, this.length) : super._();

  @override
  late final icu.DateFormatter formatter = icu.DateFormatter.e(localeX, length);

  @override
  late final icu.DateRangeFormatter rangeFormatter = icu.DateRangeFormatter.e(
    localeX,
    length,
  );

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) => calendar == null
      ? this
      : _DateFormatterE(
          impl,
          _localeWithCalendar(impl, localeX, calendar),
          length,
        );
}

final class _DateFormatterMd extends DateFormatterX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;

  _DateFormatterMd(super.impl, super.localeX, this.alignment, this.length)
    : super._();

  @override
  late final icu.DateFormatter formatter = icu.DateFormatter.md(
    localeX,
    alignment: alignment,
    length: length ?? icu.DateTimeLength.short,
  );

  @override
  late final icu.DateRangeFormatter rangeFormatter = icu.DateRangeFormatter.md(
    localeX,
    alignment: alignment,
    length: length ?? icu.DateTimeLength.short,
  );

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) => calendar == null
      ? this
      : _DateFormatterMd(
          impl,
          _localeWithCalendar(impl, localeX, calendar),
          alignment,
          length,
        );
}

final class _DateFormatterMde extends DateFormatterX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;

  _DateFormatterMde(super.impl, super.localeX, this.alignment, this.length)
    : super._();

  @override
  late final icu.DateFormatter formatter = icu.DateFormatter.mde(
    localeX,
    alignment: alignment,
    length: length ?? icu.DateTimeLength.short,
  );

  @override
  late final icu.DateRangeFormatter rangeFormatter = icu.DateRangeFormatter.mde(
    localeX,
    alignment: alignment,
    length: length ?? icu.DateTimeLength.short,
  );

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) => calendar == null
      ? this
      : _DateFormatterMde(
          impl,
          _localeWithCalendar(impl, localeX, calendar),
          alignment,
          length,
        );
}

final class _DateFormatterYm extends DateFormatterX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.YearStyle? yearStyle;

  _DateFormatterYm(
    super.impl,
    super.localeX,
    this.alignment,
    this.length,
    this.yearStyle,
  ) : super._();

  @override
  late final icu.DateFormatter formatter = icu.DateFormatter.ym(
    localeX,
    alignment: alignment,
    length: length ?? icu.DateTimeLength.short,
    yearStyle: yearStyle,
  );

  @override
  late final icu.DateRangeFormatter rangeFormatter = icu.DateRangeFormatter.ym(
    localeX,
    alignment: alignment,
    length: length ?? icu.DateTimeLength.short,
    yearStyle: yearStyle,
  );

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) => calendar == null
      ? this
      : _DateFormatterYm(
          impl,
          _localeWithCalendar(impl, localeX, calendar),
          alignment,
          length,
          yearStyle,
        );
}

final class _DateFormatterYmd extends DateFormatterX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.YearStyle? yearStyle;

  _DateFormatterYmd(
    super.impl,
    super.localeX,
    this.alignment,
    this.length,
    this.yearStyle,
  ) : super._();

  @override
  late final icu.DateFormatter formatter = icu.DateFormatter.ymd(
    localeX,
    alignment: alignment,
    length: length ?? icu.DateTimeLength.short,
    yearStyle: yearStyle,
  );

  @override
  late final icu.DateRangeFormatter rangeFormatter = icu.DateRangeFormatter.ymd(
    localeX,
    alignment: alignment,
    length: length ?? icu.DateTimeLength.short,
    yearStyle: yearStyle,
  );

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) => calendar == null
      ? this
      : _DateFormatterYmd(
          impl,
          _localeWithCalendar(impl, localeX, calendar),
          alignment,
          length,
          yearStyle,
        );
}

final class _DateFormatterYmde extends DateFormatterX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.YearStyle? yearStyle;

  _DateFormatterYmde(
    super.impl,
    super.localeX,
    this.alignment,
    this.length,
    this.yearStyle,
  ) : super._();

  @override
  late final icu.DateFormatter formatter = icu.DateFormatter.ymde(
    localeX,
    alignment: alignment,
    length: length ?? icu.DateTimeLength.short,
    yearStyle: yearStyle,
  );

  @override
  late final icu.DateRangeFormatter rangeFormatter =
      icu.DateRangeFormatter.ymde(
        localeX,
        alignment: alignment,
        length: length ?? icu.DateTimeLength.short,
        yearStyle: yearStyle,
      );

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) => calendar == null
      ? this
      : _DateFormatterYmde(
          impl,
          _localeWithCalendar(impl, localeX, calendar),
          alignment,
          length,
          yearStyle,
        );
}

/// Wraps an [icu.DateFormatter] for standalone formatters.
abstract class DateFormatterUX extends FormatterStandaloneImpl {
  final DateTimeFormatImpl impl;
  final icu.Locale localeX;

  DateFormatterUX._(this.impl, this.localeX) : super(impl);

  factory DateFormatterUX.m(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
  ) = _DateFormatterM;

  factory DateFormatterUX.y(
    DateTimeFormatImpl impl,
    icu.Locale localeX,
    icu.DateTimeAlignment? alignment,
    icu.DateTimeLength? length,
    icu.YearStyle? yearStyle,
  ) = _DateFormatterY;

  icu.DateFormatter get formatter;
  icu.DateRangeFormatter get rangeFormatter;

  @override
  String formatInternal(DateTime datetime) =>
      formatter.formatIso(datetime.toX.$1);

  @override
  String formatRangeInternal(DateTime start, DateTime end) =>
      rangeFormatter.formatIso(start.toX.$1, end.toX.$1);
}

final class _DateFormatterM extends DateFormatterUX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;

  _DateFormatterM(super.impl, super.localeX, this.alignment, this.length)
    : super._();

  @override
  late final icu.DateFormatter formatter = icu.DateFormatter.m(
    localeX,
    alignment: alignment,
    length: length ?? icu.DateTimeLength.short,
  );

  @override
  late final icu.DateRangeFormatter rangeFormatter = icu.DateRangeFormatter.m(
    localeX,
    alignment: alignment,
    length: length ?? icu.DateTimeLength.short,
  );

  @override
  DateTimeFormatterStandalone withCalendar([Calendar? calendar]) =>
      calendar == null
      ? this
      : _DateFormatterM(
          impl,
          _localeWithCalendar(impl, localeX, calendar),
          alignment,
          length,
        );
}

final class _DateFormatterY extends DateFormatterUX {
  final icu.DateTimeAlignment? alignment;
  final icu.DateTimeLength? length;
  final icu.YearStyle? yearStyle;

  _DateFormatterY(
    super.impl,
    super.localeX,
    this.alignment,
    this.length,
    this.yearStyle,
  ) : super._();

  @override
  late final icu.DateFormatter formatter = icu.DateFormatter.y(
    localeX,
    alignment: alignment,
    length: length ?? icu.DateTimeLength.short,
    yearStyle: yearStyle,
  );

  @override
  late final icu.DateRangeFormatter rangeFormatter = icu.DateRangeFormatter.y(
    localeX,
    alignment: alignment,
    length: length ?? icu.DateTimeLength.short,
    yearStyle: yearStyle,
  );

  @override
  DateTimeFormatterStandalone withCalendar([Calendar? calendar]) =>
      calendar == null
      ? this
      : _DateFormatterY(
          impl,
          _localeWithCalendar(impl, localeX, calendar),
          alignment,
          length,
          yearStyle,
        );
}

/// Wraps an [icu.ZonedDateFormatter].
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
    final timeZoneX = timeZoneToX(timeZone, datetime);
    final (isoDate, _) = datetime.toX;

    return formatter.formatIso(isoDate, timeZoneX);
  }
}
