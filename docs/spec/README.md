# Hemoglot: specifications

Hemoglot is Project Fluent localization for Blood.

Status: **draft**. Milestones 1 (parser), 2 (resolver), 3 (plurals), 4 (number
formatting), 5 (dates) and 6 (fallback) are implemented.

The `hemoglot` package implements [Project Fluent](https://projectfluent.org/) 1.0: parse FTL
resources and format translated messages.

| Spec | Covers | Source of truth |
|---|---|---|
| [syntax.md](syntax.md) | Parser, AST, validation, errors | `upstream/fluent.ebnf`, upstream `abstract.js` |
| [resolution.md](resolution.md) | Turning a message into a string | fluent.js, fluent-rs |
| [formatting.md](formatting.md) | Numbers, plurals, dates | Unicode CLDR |
| [api.md](api.md) | Public Blood API | ours |
| [conformance.md](conformance.md) | How we prove the above | upstream fixtures |

Upstream's `spec/` defines syntax only. Runtime behaviour has no formal spec, so
`resolution.md` records what the reference implementations do and which one we
follow where they differ.

## Milestones

1. **Parser.** AST and all 39 upstream fixtures pass.
2. **Resolver.** Bundle, variables, references, terms, select, error fallback.
   Numbers print in plain form; plural rules for `en` only.
3. **Plurals.** CLDR cardinal and ordinal rules for all locales, generated.
4. **Number formatting.** Locale separators, grouping, digit options.
5. **Dates.** `DATETIME` with localized names and patterns, in the optional
   `hemoglot_dates` and `hemoglot_zones` packages.
6. **Fallback.** Locale negotiation and bundle chains. Negotiation data adds
   about 0.2 MB to apps that use it.

## Out of scope for 1.0

FTL serializer, AST visitor/transformer tooling, source spans on every node,
message extraction, compile-time code generation.

## Open decisions

Each spec states a default. These are the ones worth changing early.

| # | Question | Default | Where |
|---|---|---|---|
| 1 | Keep comments and junk in the only AST, or add a second lean runtime parser? | One parser | syntax.md |
| 2 | Isolate every placeable, or skip references and string literals? | Skip (fluent-rs) | resolution.md |
| 3 | Embed CLDR data for all locales, or let the app pick? | Decided: all locales; dates and zone names are optional packages | formatting.md |
| 4 | Custom functions as capture-free `fn` values, or a generic trait? | `fn` values | api.md |
