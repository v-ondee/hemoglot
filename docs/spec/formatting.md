# Formatting

FTL relies on the host for locale data. Browsers use `Intl`; Blood has no
equivalent in `std` or `pkg/`, so this package provides it from Unicode CLDR.

The CLDR data is vendored in `tools/cldr_gen/data/` (release 49.1.0) and reported by
`CLDR_VERSION`.

## Plural rules

- Categories: `zero`, `one`, `two`, `few`, `many`, `other`.
- Cardinal by default; ordinal with `type: "ordinal"`.
- Rules use the CLDR operands `n i v w f t`, derived from the number **as
  formatted**. In English `1` is `one` but `1.0` is `other`.
- `tools/cldr_gen` generates `plural_data.blood` from `plurals.json` and
  `ordinals.json`. Every `@integer` and `@decimal` sample in that data is tested,
  except compact forms such as `1c6`.
- The compact exponent operand (`e`, `c`) is always 0.
- Unknown locales fall back by dropping subtags (`pt-AO` to `pt`), then to `other`.
  Tags are matched without regard to case, and `_` counts as `-`. Legacy aliases
  that CLDR does not list are not mapped.

## NUMBER

| Option | Meaning |
|---|---|
| `minimumIntegerDigits` | pad with zeros, up to 100 |
| `minimumFractionDigits`, `maximumFractionDigits` | decimals; default 0 to 3, up to 100 |
| `minimumSignificantDigits`, `maximumSignificantDigits` | 1 to 21; either one overrides the fraction options |
| `useGrouping` | `"false"` disables the group separator |
| `type` | `"cardinal"` or `"ordinal"`, for selection only |

Values above a limit are lowered to it. Rounding is half away from zero, on the
shortest decimal form of the number, so `1.005` becomes `1.01` as in
`Intl.NumberFormat`.

A call merges its options over those the value already has.

`style`, `currency`, `unitDisplay` and `currencyDisplay` are accepted and ignored
until currency and unit data exist. `style` and `currency` may only come from the
app, never from a translation. Other unknown options are ignored.

`type` is in the FTL guide and fluent-rs; fluent.js's builtin drops it. We keep it.

### Locale data

All locales are built in. Each takes from CLDR its default numbering system's
digits, the decimal and group separators, minus sign, `NaN` and infinity symbols,
the group sizes (`12,34,567` in `en-IN`) and the minimum grouping digits (`es`
writes `1000` but `10.000`).

Locale lookup drops subtags, as for plurals; an unknown locale gets the CLDR root
format. Likely-subtag resolution is not done (`pa-PK` reads as `pa`, not
`pa-Arab-PK`), and `-u-nu-` extensions are ignored.

Output was compared with `Intl.NumberFormat` in Node (CLDR 48) over four numbers
per locale: 632 of the 641 locales Node supports matched, and the other nine
follow changes in CLDR 49.

## DATETIME

Options: `dateStyle`, `timeStyle`, `weekday`, `era`, `year`, `month`, `day`, `hour`,
`minute`, `second`, `fractionalSecondDigits`, `hour12`, `timeZoneName`. Values are
those of `Intl.DateTimeFormat`; unknown ones are ignored. `dayPeriod` is not
supported. `timeZone` comes from the app only.

A call that sets `dateStyle` or `timeStyle` drops the value's single fields, and
one that sets fields drops its styles. With neither, the date is written as year,
month and day.

### The value

`hemoglot.DateTime` is a civil `std.time.DateTime`, an optional `Zone` (offset in
minutes, IANA id, daylight flag) and the options. The app converts an instant to
the reader's zone with `pkg/time`. No package here reads files or the clock, and
all declare `caps: []`.

### Packages

| Package | Adds | Stripped arm64 sample app |
|---|---|---|
| `hemoglot` | ISO 8601 dates (`2026-03-05T14:07:00+01:00`) | 0.42 MB |
| `hemoglot_dates` | names and patterns for all locales; zones as offsets | 1.06 MB |
| `hemoglot_zones` | time zone names | 4.07 MB |

An app picks one with `hemoglot_dates.install(mut bundle)` or
`hemoglot_zones.install(mut bundle)`. Both set
`Bundle.set_date_formatter`, which also serves a plain `{ $date }`.

### Patterns

A style uses the locale's pattern. Single fields are matched against the locale's
skeletons (Unicode TR35), and a date and a time are joined with the locale's "at"
pattern of the length the month calls for.

Zone names: the zone's own name, then its metazone's. A zone without daylight
time uses its standard name as its generic name. With no name, an offset such as
`GMT+1`.

### Differences from `Intl.DateTimeFormat`

Compared on 2026-12-27 with Node 26.5 (ICU 78.3), using CLDR 48.2 tables so the
data matched: 1,230 cases over 30 locales, 1,190 identical apart from the kind of
space. The other 40:

- 17: with `hour: "numeric"` and minutes, ICU writes `8:30` where the locale's
  pattern is `HH:mm`. Hemoglot follows the pattern: `08:30`.
- 8: ICU names a generic zone after its place ("United Kingdom Time").
  Hemoglot shows the offset.
- 15: small cases in `bg`, `cs`, `fa`, `fi`, `he`, `ru`, `th`, `zh-TW`.

With the shipped CLDR 49 tables, output differs from ICU 78 wherever CLDR changed.

Not supported: calendars other than Gregorian (the default for `fa`, `th` and
`ar-SA` in browsers), the `-u-` locale extensions, Roman month numerals in `haw`.
