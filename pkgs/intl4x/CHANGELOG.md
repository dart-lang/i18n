## 2.0.0-wip

- **Breaking**: `DateTimeFormat` now uses the Gregorian calendar by default, so
  that the non-Gregorian calendars can be tree-shaken on native platforms. This
  changes the output for locales which prefer another calendar, such as
  `th-TH`, `fa-IR`, or a locale with a `-u-ca-` extension like
  `en-US-u-ca-japanese`, which `Locale.system` can also return. Chain
  `.withCalendar()` on a formatter to use the calendar of the locale, or
  `.withCalendar(calendar)` to use a specific one.
- **Breaking**: Remove `Locale.withCalendar`; pass the calendar to
  `DateTimeFormatter.withCalendar` instead.
- Fix `YearStyle.auto` and `YearStyle.full` on web (ECMA) not disambiguating
  years like ICU4X: two-digit years are now only used for 1950 to 2049, and
  the era is shown for years below 1000, including BC years.
- **Breaking**: Split `DisplayNames` into typed `DisplayNames.locale(...)` and
  `DisplayNames.region(...)` constructors returning `DisplayNames<T>` with a
  single `.of(T)` method. This avoids eagerly instantiating both ICU4X
  formatters (improving native tree-shaking), caches `Intl.DisplayNames`
  instances on web, fixes region fallback on native platforms returning an
  empty string instead of the region code, and removes unused `DisplayType` and
  unsupported `Fallback` from the public API.
- Fix zoned `DateTimeFormat.time` and date-only formatters on native platforms
  ignoring the date or time of day when resolving time zone names.
- Create the ICU4X range formatters lazily, so that they can be tree-shaken on
  native platforms if `formatRange` is not used.

## 1.1.0

- Allow underscore separators (e.g. `en_US`) in `Locale.parse`, throw
  `FormatException` on invalid locale identifiers, and add `Locale.tryParse`.
- Update `package:icu4x` to `>=2.4.0 <2.5.0` (CLDR 49)
- Export `NumberingSystem` from `package:intl4x/number_format.dart`.
- Fix `YearStyle.withEra` on web (ECMA) formatting a 2-digit year instead of a
  full year when `length` is `DateTimeLength.short` or omitted.
- Fix doc comment examples across the package and verify them in tests using
  `{@example}`.
- Fix `NumberFormat.percent` ignoring the `digits` argument.
- Fix currency formatting throwing on web when `digits` sets a maximum number
  of fraction digits below 2 without a minimum.
- Fix `TimePrecision.minuteOptional` on web (ECMA) to omit zero minutes in
  12-hour clock formats, matching ICU4X.
- Fix `SignDisplay.negative` and `SignDisplay.exceptZero` on native platforms
  formatting numbers that round to zero (e.g. `-0.4` with no fraction digits)
  as `-0` or `+0`. The sign display is now applied after rounding, matching
  ECMA-402.
- Fix `Collation` on web (ECMA) overriding the locale's `-u-kn` extension when
  `numeric` is `null`.
- Fix `NumberFormat` ignoring the `numberingSystem` option on native platforms.
- Add experimental `formatRange` method to `DateTimeFormat`.
- Fix `DateTimeFormat` on web (ECMA) shifting wall-clock times that fall into
  a DST gap of the browser's time zone (e.g. `DateTime.utc(2026, 3, 8, 2, 30)`
  formatted as `3:30 AM` in US time zones), and formatting February 29 of the
  years 0 to 99 as March 1. The fields of the `DateTime` are now formatted
  as-is, matching ICU4X.
- Fix time zone formatters on web (ECMA) using the wrong offset for wall-clock
  times near a time zone transition.
- Add `Locale.maximized`, `Locale.minimized`, and `Locale.canonicalized` getters.
- Add optional `exact` parameter to `PluralRules.select` for explicit numeric overrides such as `=0`.
- Fix `Locale.system` returning `und` on Linux, and for some Windows and Apple
  locale names, by converting `Platform.localeName` to a BCP47 tag. Handles
  POSIX names such as `en_US.UTF-8` and `sr_RS@latin`, Windows sort orders
  such as `de-DE_phoneb`, and Apple identifiers such as
  `en_US@calendar=japanese`. Preferences are kept as Unicode extensions, for
  example `en-US-u-ca-japanese` or `de-DE-u-co-phonebk`.
- Bump minimum Dart SDK to `3.13.0` so `record-use` tree-shaking is enabled by
  default.

## 1.0.1

- Mark `DisplayNames` API as `@experimental` to match `package:icu4x`.

## 1.0.0

- Update package status from experimental to preview.
- Update `package:icu4x` to `2.3.2`.
- Fix ECMA `supportedLocalesOf` implementation for WebAssembly compatibility.
- Expose `Locale` subtag getters (`language`, `region`, `script`) and equality.
- Add `calendar.dart` entrypoint exposing `Calendar` and `Weekday` with `Weekday.firstDayOfWeek` API.
- Add more `DateTimeFormat`s.
- Update `PluralRules.select` to select from plural form options.
- Add doc examples using dartdoc `{@example}` directive.
- Add `-Dintl4x.brittle_i18n_testing=true` environment define to opt into
  real i18n formatting in test environments (for golden tests).

## 1.0.0-alpha.2

- Add `locale.dart` entrypoint exposing only `Locale`.
- Update ICU4X to `2.2.0-dev.3`.

## 1.0.0-alpha.1

- Update ICU4X to `2.2.0-dev.2` and other small fixes.

## 1.0.0-alpha

- Publish alpha version!

## 0.17.0

- Make `year` and `month` not zoneable, as this is a runtime error in ICU4X.

## 0.16.0

- Add class modifiers.

## 0.15.0

- API overhaul:
  - Getting rid of the Intl object, as it only served as a wrapper of Locale. So the ...Format objects are now the top-level things.
  - Remove most ...Options objects from the public API, as they make it more verbose. Users now directly input the options to the top-level ...Format constructor.
  - Use => instead of block bodies for methods where possible.
  - Fix some imports
  - Add documentation to some classes.
  - Remove some methods which are not implemented in ICU4X

## 0.14.0

- Change timezone API, adding a dependency on package:timezone.

## 0.13.2

- Add `withEra`.

## 0.13.1

- Fix casemapping on the web.

## 0.13.0

- Add examples of extensions to `List` and `DateTime` formatting.
- Removing `EcmaPolicy`, fixing Locale printing, and other small clean-ups.
- Update to `native_toolchain_c` v0.16.7.
- Make package compatible to run on Windows again.
- Update to `native_toolchain_c` v0.17.1.
- Move logic to package:icu4x.
- Switch `DateTime` formatting API and more clean-ups.

## 0.12.2

- Add lower- and uppercasing.
- Use new artifacts from `intl4x-icu-v.0.12.2-artifacts`.

## 0.12.1

- Use new artifacts from `intl4x-icu-v.0.12.0-artifacts`.

## 0.12.0

- Update to ICU4X 2.0.

## 0.11.4

- Remove `native_assets_*` dependencies for `hooks` and `code_assets`.

## 0.11.3

- Use new artifacts from `intl4x-icu-v.0.11.2-artifacts` release.

## 0.11.2

- Use locally modified build_tools.dart for building icu4x libs.

## 0.11.1

- Fix fraction digits parsing and allow no hook options key in the pubspec.

## 0.11.0

- Remove dep on package:js.
- Introduce link hook.

## 0.10.1

- Upgrade to new artifacts.

## 0.10.0

- Upgrade minimum SDK to `3.6.0-0`.
- Move hook code to `lib/src/`.

## 0.9.2

- Copy files instead of symlinking, for easier upgrading.
- Get binaries from Github and check their hashes.

## 0.9.1

- Small fixes in imports.

## 0.9.0

- Update for `icu4x` and `build.dart` changes.
- Fix leaking API.

## 0.8.2

- Add ICU4X support for number formatting.
- Add resource identifier annotations.
- Add ICU4X support for plural rules.
- Add ICU4X support for display names.
- Add ICU4X support for list formatting.
- Add ICU4X support for datetime formatting.

## 0.8.1

- Add ICU4X support for collation.

## 0.7.1

- Export plural rules.

## 0.7.0

- Add conformance testing workflow.
- Add ECMA `PluralRules`.

## 0.6.0

- Add full ECMA locale.

## 0.5.1

- Add `copyWith` methods.

## 0.5.0

- Add `DateTime` formatting.

## 0.4.0

- Add a `Locale` class.
- Update the readme to add standard markdown badges.

## 0.3.0

- Add display names.

## 0.2.0

- Add list format.

## 0.1.0

- Initial version.
- Add list collation.
