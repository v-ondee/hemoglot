Hemoglot: Project Fluent localization for Blood. A Blood workspace; run
everything from the repository root.

| Path | Holds |
|---|---|
| `pkg/hemoglot` | parser, resolver, plurals, numbers, negotiation |
| `pkg/hemoglot_dates` | localized dates |
| `pkg/hemoglot_zones` | time zone names |
| `pkg/hemoglot_tz` | time zone rules by name; the one package with a capability |
| `docs/spec` | specifications; `upstream/` is copied from Project Fluent, unedited |
| `tools/cldr_gen` | generates every `*data.blood` file; never edit those by hand |
| `examples` | programs that use the packages |
| `benches` | benchmarks; `blood bench benches` |

Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check` and `blood test` after edits, and `blood lint` before finishing.
Tests read files by paths relative to the root.
