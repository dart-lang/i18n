// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:collection/collection.dart' show IterableExtension;

import '../locale/locale.dart';
import 'datetime_format_impl.dart';
import 'datetime_format_options.dart';

DateTimeFormatImpl getDateTimeFormatterECMA(Locale locale, Null options) =>
    _DateTimeFormatECMA.tryToBuild(locale);

extension type _DateTimeJSOptions(JSObject _options) {
  _DateTimeJSOptions.from({
    String? calendar,
    YearStyle? yearStyle,
    _YearVariant yearVariant = _YearVariant.standard,
    _TimeStyle? year,
    _MonthStyle? month,
    _TimeStyle? day,
    _TimeStyle? hour,
    _TimeStyle? minute,
    _TimeStyle? second,
    Style? weekday,
    int? fractionalSecondDigits,
  }) : _options = _optionsFrom(
         calendar: calendar,
         yearStyle: yearStyle,
         yearVariant: yearVariant,
         year: year,
         month: month,
         day: day,
         hour: hour,
         minute: minute,
         second: second,
         weekday: weekday,
         fractionalSecondDigits: fractionalSecondDigits,
       );

  _DateTimeJSOptions withTimeZone(TimeZoneType timeZoneType, String timeZone) =>
      _DateTimeJSOptions(
        _options
          ..setProperty('timeZone'.toJS, timeZone.toJS)
          ..setProperty('timeZoneName'.toJS, timeZoneType.name.toJS),
      );

  static JSObject _optionsFrom({
    String? calendar,
    YearStyle? yearStyle,
    _YearVariant yearVariant = _YearVariant.standard,
    _TimeStyle? year,
    _MonthStyle? month,
    _TimeStyle? day,
    _TimeStyle? hour,
    _TimeStyle? minute,
    _TimeStyle? second,
    Style? weekday,
    int? fractionalSecondDigits,
  }) =>
      {
            // Without a time zone, `Intl.DateTimeFormat` formats in the
            // browser's local time zone. We pass the wall-clock fields of the
            // `DateTime` as a UTC instant (see `jsUtc`) and format it in UTC,
            // so the output is exactly those fields, independent of the local
            // time zone and its DST transitions. `withTimeZone` overrides this.
            'timeZone': 'UTC',
            'calendar': ?calendar,
            if (weekday != null) 'weekday': weekday.name,
            if (year != null &&
                (yearStyle == YearStyle.withEra ||
                    yearVariant == _YearVariant.fullYearWithEra))
              'era': Style.short.name,
            if (year != null)
              'year': yearVariant == _YearVariant.standard
                  ? year.jsName
                  : _TimeStyle.numeric.jsName,
            if (month != null) 'month': month.jsName,
            if (day != null) 'day': day.jsName,
            if (hour != null) 'hour': hour.jsName,
            if (minute != null) 'minute': minute.jsName,
            if (second != null) 'second': second.jsName,
            'fractionalSecondDigits': ?fractionalSecondDigits,
          }.jsify()!
          as JSObject;
}

enum _TimeStyle {
  numeric,
  twodigit('2-digit');

  String get jsName => _jsName ?? name;

  final String? _jsName;

  const _TimeStyle([this._jsName]);
}

enum _MonthStyle {
  numeric,
  twodigit('2-digit'),
  // this is unused
  // narrow,
  short,
  long;

  String get jsName => _jsName ?? name;

  final String? _jsName;

  const _MonthStyle([this._jsName]);
}

/// How explicitly the year is shown, beyond the formatter's base options.
///
/// ICU4X disambiguates the year for [YearStyle.auto] and [YearStyle.full]:
/// two-digit years are only used for 1950 to 2049, and the era is shown for
/// years below 1000, including all BC years. `Intl.DateTimeFormat` options
/// are fixed at construction, so formatters lazily build and cache a variant
/// per value of this enum and pick one based on the year being formatted.
enum _YearVariant {
  /// The base options, as constructed.
  standard,

  /// A full (numeric) year instead of a two-digit year.
  fullYear,

  /// A full year with era, for years below 1000.
  fullYearWithEra,
}

/// The [_YearVariant] needed to disambiguate [year] when [disambiguateYear] is
/// true (a Gregorian-calendar formatter with a year and without
/// [YearStyle.withEra]), whose base year style is two-digit if [twoDigitYear]
/// is true. For a range, pass [endYear] as well so the more explicit variant
/// disambiguates both ends.
_YearVariant _yearVariantFor(
  bool disambiguateYear,
  bool twoDigitYear,
  int year, [
  int? endYear,
]) {
  if (!disambiguateYear) {
    return _YearVariant.standard;
  }
  if (year < 1000 || (endYear != null && endYear < 1000)) {
    return _YearVariant.fullYearWithEra;
  }
  bool outsideTwoDigitRange(int y) => y < 1950 || y > 2049;
  if (twoDigitYear &&
      (outsideTwoDigitRange(year) ||
          (endYear != null && outsideTwoDigitRange(endYear)))) {
    return _YearVariant.fullYear;
  }
  return _YearVariant.standard;
}

class _FormatterStandaloneECMA extends FormatterStandaloneImpl {
  final Locale locale;
  final DateTimeFormatImpl impl;
  final _DateTimeJSOptions Function(String? calendar, _YearVariant yearVariant)
  _optionsJS;
  final bool hasYear;
  final YearStyle? yearStyle;
  final bool twoDigitYear;
  final String? calendar;

  _FormatterStandaloneECMA._(
    this.impl,
    this._optionsJS,
    this.locale, {
    this.hasYear = false,
    this.yearStyle,
    this.twoDigitYear = false,
    this.calendar = 'gregory',
  }) : super(impl);

  final _dateTimeFormats = <_YearVariant, _DateTimeFormat>{};

  late final bool _disambiguateYear =
      hasYear &&
      yearStyle != YearStyle.withEra &&
      (calendar == 'gregory' ||
          (calendar == null &&
              _formatForVariant(_YearVariant.standard)
                      .resolvedOptions()
                      .calendar ==
                  'gregory'));

  _DateTimeFormat _formatFor(int year, [int? endYear]) => _formatForVariant(
    _yearVariantFor(_disambiguateYear, twoDigitYear, year, endYear),
  );

  _DateTimeFormat _formatForVariant(_YearVariant variant) =>
      _dateTimeFormats.putIfAbsent(
        variant,
        () => _DateTimeFormat(
          [locale.toLanguageTag().toJS].toJS,
          _optionsJS(calendar, variant),
        ),
      );

  @override
  String formatInternal(DateTime datetime) =>
      _formatFor(datetime.year).format(datetime.jsUtc);

  @override
  String formatRangeInternal(DateTime start, DateTime end) =>
      _formatFor(start.year, end.year).formatRange(start.jsUtc, end.jsUtc);

  @override
  DateTimeFormatterStandalone withCalendar([Calendar? calendar]) =>
      _FormatterStandaloneECMA._(
        impl,
        _optionsJS,
        locale,
        hasYear: hasYear,
        yearStyle: yearStyle,
        twoDigitYear: twoDigitYear,
        calendar: calendar?.jsName,
      );
}

class _FormatterECMA extends FormatterImpl {
  final Locale locale;
  final _DateTimeJSOptions Function(
    bool omitMinute,
    String? calendar,
    _YearVariant yearVariant,
  )
  _optionsJS;
  final DateTimeFormatImpl impl;
  final bool minuteOptional;
  final bool hasYear;
  final YearStyle? yearStyle;
  final bool twoDigitYear;
  final String? calendar;

  _FormatterECMA._(
    this.impl,
    this._optionsJS,
    this.locale, {
    this.minuteOptional = false,
    this.hasYear = false,
    this.yearStyle,
    this.twoDigitYear = false,
    this.calendar = 'gregory',
  }) : super(impl);

  final _dateTimeFormats = <(bool, _YearVariant), _DateTimeFormat>{};

  late final bool _disambiguateYear =
      hasYear &&
      yearStyle != YearStyle.withEra &&
      (calendar == 'gregory' ||
          (calendar == null &&
              _formatForVariant(
                    false,
                    _YearVariant.standard,
                  ).resolvedOptions().calendar ==
                  'gregory'));

  _DateTimeFormat _formatFor(bool omitMinute, int year, [int? endYear]) =>
      _formatForVariant(
        omitMinute,
        _yearVariantFor(_disambiguateYear, twoDigitYear, year, endYear),
      );

  _DateTimeFormat _formatForVariant(bool omitMinute, _YearVariant variant) =>
      _dateTimeFormats.putIfAbsent(
        (omitMinute, variant),
        () => _DateTimeFormat(
          [locale.toLanguageTag().toJS].toJS,
          _optionsJS(omitMinute, calendar, variant),
        ),
      );

  late final bool _is12Hour =
      _formatForVariant(
        false,
        _YearVariant.standard,
      ).resolvedOptions().hour12 ??
      false;

  bool _shouldOmitMinute(DateTime datetime) =>
      minuteOptional && datetime.minute == 0 && _is12Hour;

  @override
  String formatInternal(DateTime datetime) => _formatFor(
    _shouldOmitMinute(datetime),
    datetime.year,
  ).format(datetime.jsUtc);

  @override
  String formatRangeInternal(DateTime start, DateTime end) => _formatFor(
    _shouldOmitMinute(start) && _shouldOmitMinute(end),
    start.year,
    end.year,
  ).formatRange(start.jsUtc, end.jsUtc);

  @override
  DateTimeFormatter withCalendar([Calendar? calendar]) => _FormatterECMA._(
    impl,
    _optionsJS,
    locale,
    minuteOptional: minuteOptional,
    hasYear: hasYear,
    yearStyle: yearStyle,
    twoDigitYear: twoDigitYear,
    calendar: calendar?.jsName,
  );

  @override
  ZonedDateTimeFormatter withTimeZoneLong() =>
      _FormatterZonedECMA(TimeZoneType.long, this);

  @override
  ZonedDateTimeFormatter withTimeZoneLongGeneric() =>
      _FormatterZonedECMA(TimeZoneType.longGeneric, this);

  @override
  ZonedDateTimeFormatter withTimeZoneLongOffset() =>
      _FormatterZonedECMA(TimeZoneType.longOffset, this);

  @override
  ZonedDateTimeFormatter withTimeZoneShort() =>
      _FormatterZonedECMA(TimeZoneType.short, this);

  @override
  ZonedDateTimeFormatter withTimeZoneShortGeneric() =>
      _FormatterZonedECMA(TimeZoneType.shortGeneric, this);

  @override
  ZonedDateTimeFormatter withTimeZoneShortOffset() =>
      _FormatterZonedECMA(TimeZoneType.shortOffset, this);
}

class _FormatterZonedECMA extends FormatterZonedImpl {
  final _FormatterECMA _formatter;

  _FormatterZonedECMA(TimeZoneType timeZoneType, this._formatter)
    : super(_formatter.impl, timeZoneType);

  /// Construct a [_DateTimeFormat] instance using the set options for the
  /// [formatter] together with the [timeZoneType] and [timeZone], which are
  /// new information.
  static _DateTimeFormat _dateTimeFormatterJS(
    _FormatterECMA formatter,
    DateTime datetime,
    TimeZoneType timeZoneType,
    String timeZone,
  ) {
    final localeJS = [formatter.locale.toLanguageTag().toJS].toJS;
    return _DateTimeFormat(
      localeJS,
      formatter
          ._optionsJS(
            formatter._shouldOmitMinute(datetime),
            formatter.calendar,
            _yearVariantFor(
              formatter._disambiguateYear,
              formatter.twoDigitYear,
              datetime.year,
            ),
          )
          .withTimeZone(timeZoneType, timeZone),
    );
  }

  @override
  String formatInternal(DateTime datetime, String timeZone) {
    try {
      // The fields of `datetime` are the wall-clock time in `timeZone`. ECMA
      // converts an instant into `timeZone`, so we pass the instant at which
      // the wall clock in `timeZone` shows these fields.
      final offset = offsetForTimeZone(datetime, timeZone);
      return _dateTimeFormatterJS(
        _formatter,
        datetime,
        timeZoneType,
        timeZone,
      ).format(Date.fromTimeStamp(datetime._utcMillis - offset.inMilliseconds));
    } catch (e) {
      // Unknown timezone. Format with UTC and append '+?'
      // to construct a localized 'UTC+?'
      final parts = _dateTimeFormatterJS(
        _formatter,
        datetime,
        TimeZoneType.shortOffset,
        'UTC',
      ).formatToParts(datetime.jsUtc).toDart;

      // Replace the timezone name, which will be UTC, with UTC+?
      final formattedDateTime = parts
          .map(Part._)
          .map(
            (part) => part.isTimezoneName
                ? '${part.value.split('+')[0]}+?'
                : part.value,
          )
          .join();
      return formattedDateTime;
    }
  }
}

class _DateTimeFormatECMA extends DateTimeFormatImpl {
  _DateTimeFormatECMA(super.locale);

  @override
  FormatterImpl d({DateTimeAlignment? alignment, DateTimeLength? length}) =>
      _FormatterECMA._(
        this,
        (_, calendar, _) => _DateTimeJSOptions.from(
          calendar: calendar,
          day: _dayStyleD(alignment),
        ),
        locale,
      );

  @override
  FormatterImpl e({DateTimeLength? length}) => _FormatterECMA._(
    this,
    (_, calendar, _) =>
        _DateTimeJSOptions.from(calendar: calendar, weekday: _weekday(length)),
    locale,
  );

  @override
  FormatterStandaloneImpl m({
    DateTimeAlignment? alignment,
    DateTimeLength? length,
    bool standalone = true,
  }) => _FormatterStandaloneECMA._(
    this,
    (calendar, _) => _DateTimeJSOptions.from(
      calendar: calendar,
      month: _monthStyle(alignment, length),
    ),
    locale,
  );

  @override
  FormatterImpl md({DateTimeAlignment? alignment, DateTimeLength? length}) =>
      _FormatterECMA._(
        this,
        (_, calendar, _) => _DateTimeJSOptions.from(
          calendar: calendar,
          month: _monthStyle(alignment, length),
          day: _dayStyle(alignment, length),
        ),
        locale,
      );

  @override
  FormatterImpl mde({DateTimeAlignment? alignment, DateTimeLength? length}) =>
      _FormatterECMA._(
        this,
        (_, calendar, _) => _DateTimeJSOptions.from(
          calendar: calendar,
          month: _monthStyle(alignment, length),
          day: _dayStyle(alignment, length),
          weekday: _weekday(length),
        ),
        locale,
      );

  @override
  FormatterImpl t({
    DateTimeAlignment? alignment,
    DateTimeLength? length,
    TimePrecision? timePrecision,
  }) => _FormatterECMA._(
    this,
    (omitMinute, calendar, _) => _DateTimeJSOptions.from(
      calendar: calendar,
      hour: _dayStyleD(alignment),
      minute: _style(
        timePrecision,
        TimePrecision.minute,
        omitMinute: omitMinute,
      ),
      second: _style(timePrecision, TimePrecision.second),
      fractionalSecondDigits: _fractionalSeconds(timePrecision),
    ),
    locale,
    minuteOptional: timePrecision == TimePrecision.minuteOptional,
  );

  @override
  FormatterStandaloneImpl y({
    DateTimeAlignment? alignment,
    DateTimeLength? length,
    YearStyle? yearStyle,
  }) => _FormatterStandaloneECMA._(
    this,
    (calendar, yearVariant) => _DateTimeJSOptions.from(
      calendar: calendar,
      year: _yearStyle(length, alignment, yearStyle),
      yearStyle: yearStyle,
      yearVariant: yearVariant,
    ),
    locale,
    hasYear: true,
    yearStyle: yearStyle,
    twoDigitYear: _twoDigitYear(length, alignment, yearStyle),
  );

  @override
  FormatterImpl ym({
    DateTimeAlignment? alignment,
    DateTimeLength? length,
    YearStyle? yearStyle,
  }) => _FormatterECMA._(
    this,
    (_, calendar, yearVariant) => _DateTimeJSOptions.from(
      calendar: calendar,
      year: _yearStyle(length, alignment, yearStyle),
      yearStyle: yearStyle,
      yearVariant: yearVariant,
      month: _monthStyle(alignment, length),
    ),
    locale,
    hasYear: true,
    yearStyle: yearStyle,
    twoDigitYear: _twoDigitYear(length, alignment, yearStyle),
  );

  @override
  FormatterImpl ymd({
    DateTimeAlignment? alignment,
    DateTimeLength? length,
    YearStyle? yearStyle,
  }) => _FormatterECMA._(
    this,
    (_, calendar, yearVariant) => _DateTimeJSOptions.from(
      calendar: calendar,
      year: _yearStyle(length, alignment, yearStyle),
      yearStyle: yearStyle,
      yearVariant: yearVariant,
      month: _monthStyle(alignment, length),
      day: _dayStyle(alignment, length),
    ),
    locale,
    hasYear: true,
    yearStyle: yearStyle,
    twoDigitYear: _twoDigitYear(length, alignment, yearStyle),
  );

  @override
  FormatterImpl ymde({
    DateTimeAlignment? alignment,
    DateTimeLength? length,
    YearStyle? yearStyle,
  }) => _FormatterECMA._(
    this,
    (_, calendar, yearVariant) => _DateTimeJSOptions.from(
      calendar: calendar,
      year: _yearStyle(length, alignment, yearStyle),
      yearStyle: yearStyle,
      yearVariant: yearVariant,
      month: _monthStyle(alignment, length),
      day: _dayStyle(alignment, length),
      weekday: _weekday(length),
    ),
    locale,
    hasYear: true,
    yearStyle: yearStyle,
    twoDigitYear: _twoDigitYear(length, alignment, yearStyle),
  );

  @override
  FormatterImpl mdt({
    DateTimeAlignment? alignment,
    DateTimeLength? length,
    TimePrecision? timePrecision,
  }) => _FormatterECMA._(
    this,
    (omitMinute, calendar, _) => _DateTimeJSOptions.from(
      calendar: calendar,
      hour: _dayStyleD(alignment),
      minute: _style(
        timePrecision,
        TimePrecision.minute,
        omitMinute: omitMinute,
      ),
      second: _style(timePrecision, TimePrecision.second),
      fractionalSecondDigits: _fractionalSeconds(timePrecision),
      month: _monthStyle(alignment, length),
      day: _dayStyle(alignment, length),
    ),
    locale,
    minuteOptional: timePrecision == TimePrecision.minuteOptional,
  );

  @override
  FormatterImpl ymdt({
    DateTimeAlignment? alignment,
    DateTimeLength? length,
    TimePrecision? timePrecision,
    YearStyle? yearStyle,
  }) => _FormatterECMA._(
    this,
    (omitMinute, calendar, yearVariant) => _DateTimeJSOptions.from(
      calendar: calendar,
      hour: _dayStyleD(alignment),
      minute: _style(
        timePrecision,
        TimePrecision.minute,
        omitMinute: omitMinute,
      ),
      second: _style(timePrecision, TimePrecision.second),
      year: _yearStyle(length, alignment, yearStyle),
      fractionalSecondDigits: _fractionalSeconds(timePrecision),
      yearStyle: yearStyle,
      yearVariant: yearVariant,
      month: _monthStyle(alignment, length),
      day: _dayStyle(alignment, length),
    ),
    locale,
    minuteOptional: timePrecision == TimePrecision.minuteOptional,
    hasYear: true,
    yearStyle: yearStyle,
    twoDigitYear: _twoDigitYear(length, alignment, yearStyle),
  );

  @override
  FormatterImpl ymdet({
    DateTimeAlignment? alignment,
    DateTimeLength? length,
    TimePrecision? timePrecision,
    YearStyle? yearStyle,
  }) => _FormatterECMA._(
    this,
    (omitMinute, calendar, yearVariant) => _DateTimeJSOptions.from(
      calendar: calendar,
      hour: _dayStyleD(alignment),
      minute: _style(
        timePrecision,
        TimePrecision.minute,
        omitMinute: omitMinute,
      ),
      second: _style(timePrecision, TimePrecision.second),
      year: _yearStyle(length, alignment, yearStyle),
      fractionalSecondDigits: _fractionalSeconds(timePrecision),
      yearStyle: yearStyle,
      yearVariant: yearVariant,
      month: _monthStyle(alignment, length),
      day: _dayStyle(alignment, length),
      weekday: _weekday(length),
    ),
    locale,
    minuteOptional: timePrecision == TimePrecision.minuteOptional,
    hasYear: true,
    yearStyle: yearStyle,
    twoDigitYear: _twoDigitYear(length, alignment, yearStyle),
  );

  _TimeStyle _dayStyleD(DateTimeAlignment? alignment) => switch (alignment) {
    DateTimeAlignment.column => _TimeStyle.twodigit,
    _ => _TimeStyle.numeric,
  };

  _TimeStyle _dayStyle(
    DateTimeAlignment? alignment,
    DateTimeLength? length, {
    _TimeStyle defaultStyle = _TimeStyle.numeric,
  }) => switch ((alignment, length)) {
    (DateTimeAlignment.column, _) => _TimeStyle.twodigit,
    (_, DateTimeLength.long) => _TimeStyle.numeric,
    _ => defaultStyle,
  };
  _MonthStyle _monthStyle(
    DateTimeAlignment? alignment,
    DateTimeLength? length, {
    _MonthStyle defaultStyle = _MonthStyle.numeric,
  }) => switch ((alignment, length)) {
    (_, DateTimeLength.long) => _MonthStyle.long,
    (_, DateTimeLength.medium) => _MonthStyle.short,
    (DateTimeAlignment.column, _) => _MonthStyle.twodigit,
    _ => defaultStyle,
  };

  int? _fractionalSeconds(TimePrecision? timePrecision) =>
      switch (timePrecision) {
        TimePrecision.subsecond1 => 1,
        TimePrecision.subsecond2 => 2,
        TimePrecision.subsecond3 => 3,
        _ => null,
      };

  _TimeStyle _yearStyle(
    DateTimeLength? length,
    DateTimeAlignment? alignment,
    YearStyle? yearStyle,
  ) => switch ((length, alignment, yearStyle)) {
    (_, _, YearStyle.full || YearStyle.withEra) => _TimeStyle.numeric,
    (DateTimeLength.medium, _, _) => _TimeStyle.numeric,
    (DateTimeLength.long, _, _) => _TimeStyle.numeric,
    (_, _, _) => _TimeStyle.twodigit,
  };

  bool _twoDigitYear(
    DateTimeLength? length,
    DateTimeAlignment? alignment,
    YearStyle? yearStyle,
  ) => _yearStyle(length, alignment, yearStyle) == _TimeStyle.twodigit;

  _TimeStyle? _style(
    TimePrecision? timePrecision,
    TimePrecision standard, {
    bool omitMinute = false,
    _TimeStyle? defaultStyle = _TimeStyle.numeric,
  }) => switch ((timePrecision, standard)) {
    (null, _) => defaultStyle,
    (TimePrecision.minuteOptional, TimePrecision.minute) when omitMinute =>
      null,
    (final precision?, _) when precision >= standard => defaultStyle,
    _ => null,
  };

  static List<Locale> supportedLocalesOf(Locale locale) =>
      _DateTimeFormat.supportedLocalesOf([locale.toLanguageTag().toJS].toJS)
          .toDart
          .map((e) => Locale.parse(e.toDart))
          .toList();

  static DateTimeFormatImpl tryToBuild(Locale locale) {
    final supportedLocales = supportedLocalesOf(locale);
    return _DateTimeFormatECMA(
      supportedLocales.firstOrNull ?? Locale.parse('und'),
    );
  }

  Style? _weekday(DateTimeLength? length) => switch (length) {
    DateTimeLength.long => Style.long,
    DateTimeLength.medium => Style.short,
    DateTimeLength.short => Style.short,
    null => Style.short,
  };
}

extension type Date._(JSObject _) implements JSObject {
  external factory Date.fromTimeStamp(int timeStamp);
}

final _offsetFormatters = <String, _DateTimeFormat>{};

/// The UTC offset of the time zone [iana] when its wall clock shows the fields
/// of [datetime].
///
/// The fields are first read as UTC to get an approximate instant. The offset
/// at that instant can be on the wrong side of a transition in [iana], so the
/// offset is looked up a second time at the corrected instant.
Duration offsetForTimeZone(DateTime datetime, String iana) {
  final formatter = _offsetFormatters.putIfAbsent(
    iana,
    () => _DateTimeFormat(
      ['en'.toJS].toJS,
      _DateTimeJSOptions(
        {
              'timeZoneName': TimeZoneType.longOffset.name,
              'timeZone': iana,
            }.jsify()!
            as JSObject,
      ),
    ),
  );
  Duration offsetAt(int millis) =>
      parseTimeZoneOffset(formatter.timeZoneName(Date.fromTimeStamp(millis)));

  final wallClockMillis = datetime._utcMillis;
  final firstGuess = offsetAt(wallClockMillis);
  final secondGuess = offsetAt(wallClockMillis - firstGuess.inMilliseconds);
  if (secondGuess != firstGuess &&
      offsetAt(wallClockMillis - secondGuess.inMilliseconds) != secondGuess) {
    // Wall-clock time falls in a spring-forward DST gap; use the smaller
    // (pre-transition) offset so all time zones consistently shift forward.
    return firstGuess < secondGuess ? firstGuess : secondGuess;
  }
  return secondGuess;
}

@JS('Intl.DateTimeFormat')
extension type _DateTimeFormat._(JSObject _) implements JSObject {
  external factory _DateTimeFormat([
    JSArray<JSString> locale,
    _DateTimeJSOptions options,
  ]);
  external String format(Date num);
  external String formatRange(Date startDate, Date endDate);

  external _ResolvedDateTimeOptions resolvedOptions();

  external static JSArray<JSString> supportedLocalesOf(JSArray listOfLocales);

  external JSArray<JSObject> formatToParts(JSAny num);

  String? timeZoneName(Date date) {
    final timezoneNameObject = formatToParts(date).toDart
        .map(Part._)
        .firstWhereOrNull((part) => part.isTimezoneName);
    return timezoneNameObject?.value;
  }
}

extension type _ResolvedDateTimeOptions._(JSObject _) implements JSObject {
  external bool? get hour12;
  external String? get calendar;
}

@JS()
extension type Part._(JSObject _) implements JSObject {
  external String get type;
  external String get value;

  bool get isTimezoneName => type == 'timeZoneName';
}

final _offsetRegex = RegExp(
  r'([+\-\u2212])(\d{2}):?(\d{2})(?:(?::?)(\d{2}))?$',
);

Duration parseTimeZoneOffset(String? offsetString) {
  if (offsetString == null || offsetString == 'UTC' || offsetString == 'GMT') {
    return Duration.zero;
  }

  final Match? match = _offsetRegex.firstMatch(offsetString);

  if (match == null) {
    throw ArgumentError('Invalid time zone offset format: "$offsetString"');
  }

  final sign = (match.group(1)! == '-' || match.group(1)! == '\u2212') ? -1 : 1;
  final hours = int.parse(match.group(2)!);
  final minutes = int.parse(match.group(3)!);
  final seconds = int.parse(match.group(4) ?? '0');

  return Duration(hours: hours, minutes: minutes, seconds: seconds) * sign;
}

extension on DateTime {
  /// The wall-clock fields of this `DateTime`, read as a UTC instant.
  ///
  /// This avoids the browser-local `Date` constructor, which shifts wall-clock
  /// times that fall into a local DST gap, and the JS mapping of the years
  /// 0 to 99 to 1900 to 1999, which `Date.UTC` has as well.
  int get _utcMillis => isUtc
      ? millisecondsSinceEpoch
      : DateTime.utc(
          year,
          month,
          day,
          hour,
          minute,
          second,
          millisecond,
        ).millisecondsSinceEpoch;

  /// A JS `Date` to be formatted with `timeZone: 'UTC'`, showing exactly the
  /// wall-clock fields of this `DateTime`.
  Date get jsUtc => Date.fromTimeStamp(_utcMillis);
}
