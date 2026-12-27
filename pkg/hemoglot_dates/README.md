# hemoglot_dates

Localized dates and times for [`hemoglot`](../hemoglot/README.md), following
`Intl.DateTimeFormat` options. Gregorian calendar only. Time zones are written
as offsets, such as `GMT+1`.

```blood
hemoglot_dates.install(mut bundle)
```

The app converts an instant to the reader's zone (see Blood's `pkg/time`) and
passes it with `hemoglot.Value.zoned`. Options and known differences from
browsers: [docs/spec/formatting.md](../../docs/spec/formatting.md).
