# hemoglot

Project Fluent 1.0 for Blood: parse FTL, format messages.

- `parse`, `Bundle.new`, `add_resource`, `format`, `format_attribute`
- `Hooks`: isolation, dates, and `add_function` for functions of your own, beside `NUMBER` and `DATETIME`
- `Translator` and `msg`: the current language through `provide`
- `Translator.Switchable`, `Catalog` and `switch_to`: change it while running
- `negotiate`, `accepted_languages`, `Localization` for fallback across locales

Dates print as ISO 8601 unless `hemoglot_dates` or `hemoglot_zones` is installed.

Signatures and rules: [docs/spec/api.md](../../docs/spec/api.md). Declares `caps: []`.
