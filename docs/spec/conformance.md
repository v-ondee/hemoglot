# Conformance

| Layer | Test | Data |
|---|---|---|
| Parser | parse each fixture, compare AST as JSON | `upstream/fixtures/*.{ftl,json}` |
| Error codes | ours, one case per code | ported from `@fluent/syntax` |
| Resolver | our cases, expected outputs following upstream | `fluent-bundle/test/` in fluent.js |
| Plurals | every CLDR sample | `tools/cldr_gen/data/plurals.json`, `ordinals.json` |
| Numbers | expected strings per locale, taken from `Intl.NumberFormat` | `number_tests.blood` |
| Generator | checked-in tables match the data (`tools/cldr_gen`) | `tools/cldr_gen/data/` |
| Robustness | random input neither traps nor hangs | `pkg/hemoglot/parser_tests.blood` |

## Fixture comparison

- A test-only function converts our AST to the upstream JSON shape (`"type"`
  discriminators, `"default"` flags, empty `annotations`). The public API does not
  need it.
- Compare parsed JSON values, not text, as upstream does.
- Read fixtures as bytes. Several contain `\r`; `.gitattributes` keeps them intact.
- Milestone 1 is done when all 39 pass with no skips.
