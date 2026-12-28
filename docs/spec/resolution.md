# Resolution

Formatting turns one pattern plus arguments into a `str`. It always returns a
string. Problems are appended to an error list and replaced by a fallback.

Reference behaviour: `fluent.js` commit `9a925d2` (`fluent-bundle/src/resolver.ts`)
and `fluent-rs` `fluent-bundle/src/resolver/` (read 2026-12-27).

## Values

A value is a string, a number with formatting options, a date-time with formatting
options, or *none*. Arguments from the app are converted to values. A number literal
carries `minimumFractionDigits` equal to its written decimals, so `1.50` prints as
`1.50`.

## Expressions

| Expression | Result |
|---|---|
| String literal | unescaped text |
| Number literal | number |
| `$var` | the argument |
| `msg`, `msg.attr` | that pattern, resolved with the current variables |
| `-term`, `-term.attr(k: v)` | that pattern, resolved with **only** the named arguments |
| `FN(a, k: v)` | the function's result |
| select | the chosen variant's pattern |

Escapes: `\\`, `\"`, `\uXXXX`, `\UXXXXXX`. A surrogate or out-of-range code point
becomes U+FFFD.

### Term scope

- Inside a term, `$var` reads the term's arguments. A missing one falls back to
  `{$var}` and records **no** error.
- Messages referenced from inside a term use the term's arguments too.
- Positional arguments to a term are ignored.
- After a nested term returns, the outer term's arguments are restored. fluent.js
  clears them instead; we treat that as a bug and do not copy it.

### Missing values

- A `Value.None` argument counts as an unknown variable.
- A function receives `Value.None` for an argument that did not resolve. The built-ins
  then show `{NUMBER($x)}` without a second error.
- A function that returns `Value.None` has failed.
- Of two attributes with one name, the first wins (fluent-rs).

## Select

Resolve the selector, then take the first matching variant in source order:

1. A string matches an identifier key with the same name.
2. A number matches a number key of equal value (`1` matches `1.0`).
3. A number matches an identifier key naming its plural category, computed from
   the value and its formatting options (see [formatting.md](formatting.md)).

With no match, or a selector that resolved to *none*, use the default variant. A
string never matches a number key.

## Errors and fallback

| Cause | Output | Error |
|---|---|---|
| Unknown variable | `{$name}` | `UnknownVariable` |
| Unknown message | `{name}` | `UnknownMessage` |
| Message without a value | `{name}` | `NoValue` |
| Unknown attribute | `{name.attr}` or `{-name.attr}` | `UnknownAttribute` |
| Unknown term | `{-name}` | `UnknownTerm` |
| Unknown function | `{NAME()}` | `UnknownFunction` |
| Function reports failure | `{NAME()}` | `FunctionFailed` |
| `NUMBER`/`DATETIME` of a missing value | `{NUMBER($x)}` | the original error only |
| Cyclic reference | `{???}` | `Cyclic` |
| Too many placeables | `{???}` | `TooManyPlaceables` |

## Limits

- One format call expands at most **100** placeables, counted across all references.
  Exceeding it abandons the whole call and returns `{???}` (billion laughs guard).
- A pattern already being resolved on the current path is a cycle. Using the same
  message twice side by side is not.

## Bidirectional isolation

On by default. In a pattern with more than one element, wrap each placeable in
U+2068 FSI and U+2069 PDI. Do not wrap message references, term references or
string literals. This follows fluent-rs; fluent.js wraps every placeable. Bundles
can turn isolation off.

## Transform

`Hooks` may set a `(locale, text) -> str` transform applied to text elements only, not to
arguments or literals (used for pseudolocalization).

## Negotiation

`negotiate` follows `fluent-langneg` (commit 9a925d2): for each requested locale,
in turn, an exact match, then available locales as ranges, then the likely
subtags, then other variants and regions. `Filtering` collects every match,
`Matching` one for each requested locale, `Lookup` one in all.

Its test cases are ported, and 20,000 random requests were compared with its
code: one differed. There, upstream's parser for variants misreads a tag whose
language code it has replaced (`cmn-FR`).

Differences: variants are sorted, as in their canonical form; only whole-language
aliases (`iw`, `sh`, `cmn`) are replaced.

## Fallback

As `@fluent/sequence`: a message comes from the first bundle that has its id. Each
bundle passed over records `UnknownMessage` with its locale. Errors inside a
message that was found, and a missing value or attribute, do not move on to the
next bundle.
