# Changelog

## 0.2.0

### Added

- `Translator`: the current language through `provide`, with
  `hemoglot.msg("id").value("name", x).text()` to show a message.
- `Translator.Switchable`, `Catalog` and `switch_to`: change the language while
  the program runs.
- `hemoglot_tz`: a time zone by its name, converting from UTC.
- `Zone.at`: a date and time read in a zone.
- `examples/switcher`: a window that changes language.

### Changed, and breaking

| 0.1.0 | 0.2.0 |
|---|---|
| `bundle.set_isolating`, `set_transform`, `add_function`, `set_date_formatter` | the same methods on `Hooks` |
| `hemoglot_dates.install(mut bundle)`, `hemoglot_zones.install(mut bundle)` | `install(mut hooks)` |
| `Localization.new(bundles)` | `Localization.new(bundles, hooks)` |
| `bundle.format(id, ..)`, `format_attribute(id, ..)` | `format(hooks, id, ..)` |
| a transform `fn(str) -> str` | `fn(str, str) -> str`: locale, then text |

Where an app set nothing up, pass `hemoglot.Hooks.new()`.
