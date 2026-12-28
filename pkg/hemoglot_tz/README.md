# hemoglot_tz

A time zone by its name. It turns an instant into the local date, offset and
daylight saving there:

```blood
let paris = hemoglot_tz.TimeZone.load("Europe/Paris")?
let text = hemoglot.msg("meeting").value("when", paris.from_utc(instant)).text()
```

`load` reads the system's zone database through `pkg/time`, so this package
declares `caps: [.Fs]`; the other packages stay at `caps: []`. A system without
the database, such as Windows, passes its own rules to `TimeZone.new`.

An app that depends on it needs `.Fs` in its `caps` and a grant for `time`: see
[Use it](../../README.md#use-it).

Zone names in a language come from
[`hemoglot_zones`](../hemoglot_zones/README.md).
