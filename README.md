![Hemoglot: Project Fluent localization for Blood](visuals/banner.png)

# Hemoglot

[Project Fluent](https://projectfluent.org/) localization for [Blood](https://github.com/anomalyco/blood).

> **Early.** Hemoglot is at 0.2.0 and Blood is pre-alpha: expect changes in both.

```ftl
unread = { $count ->
    [one] You have { $count } unread message.
   *[other] You have { $count } unread messages.
}
```

```blood
let bundle = hemoglot.Bundle.new("en")
let problems = bundle.add_resource(hemoglot.parse(source))
let messages = hemoglot.Localization.new([move bundle], hemoglot.Hooks.new())

provide { hemoglot.Translator.Localized(messages) } {
    let text = hemoglot.msg("unread").int("count", 3).text()
}
```

`source` is the FTL text. The library reads no files: the app gets its strings
from wherever it likes. Only [`hemoglot_tz`](pkg/hemoglot_tz/README.md), which
reads the system's time zones, declares a capability.

To change the language while the program runs, give `Translator.Switchable` a
`Catalog` of your own and call `hemoglot.switch_to("fr")`: see
[docs/spec/api.md](docs/spec/api.md#changing-the-language-while-running), and
[examples/switcher](examples/switcher) for a window that does it.

Upgrading from 0.1.0: see the [changelog](CHANGELOG.md).

![One message formatted in five languages, then numbers and dates](visuals/hemoglot.webp)

[How these visuals are built](visuals/README.md)

## Packages

| Package | What it does |
|---|---|
| [`hemoglot`](pkg/hemoglot/README.md) | Fluent 1.0 parser and resolver, plural rules and numbers for all CLDR locales, locale negotiation and fallback |
| [`hemoglot_dates`](pkg/hemoglot_dates/README.md) | localized dates and times |
| [`hemoglot_zones`](pkg/hemoglot_zones/README.md) | dates with time zone names |
| [`hemoglot_tz`](pkg/hemoglot_tz/README.md) | a time zone by its name, from the system database; declares `caps: [.Fs]` |

Dates are optional because their tables are large. In a small macOS arm64
program, `hemoglot` builds to about 0.4 MB, 1.1 MB with `hemoglot_dates` and
4.1 MB with `hemoglot_zones`.

## Use it

Add to `package.blood`, keeping only the packages you need, then run
`blood pkg lock`:

```blood
deps: [
    Dep { name: "hemoglot", source: .Git { url: "https://github.com/v-ondee/hemoglot.git", tag: "v0.2.0", path: "pkg/hemoglot" } }
    Dep { name: "hemoglot_dates", source: .Git { url: "https://github.com/v-ondee/hemoglot.git", tag: "v0.2.0", path: "pkg/hemoglot_dates" } }
]
```

`hemoglot_zones` is added the same way. `hemoglot_tz` reads files, through
Blood's `time` package: your `caps` include `.Fs`, its `Dep` says so, and a
`Grant` passes it on to `time`:

```blood
caps: [.Fs]
grants: [Grant { via: ["hemoglot_tz", "time"], caps: [.Fs] }]
deps: [
    Dep { name: "hemoglot", source: .Git { url: "https://github.com/v-ondee/hemoglot.git", tag: "v0.2.0", path: "pkg/hemoglot" } }
    Dep { name: "hemoglot_tz", source: .Git { url: "https://github.com/v-ondee/hemoglot.git", tag: "v0.2.0", path: "pkg/hemoglot_tz" }, caps: [.Fs] }
]
```

In a workspace, `grants` go in `workspace.blood`.

## Work on it

Needs Blood 0.0.26. Run from the repository root:

```sh
blood check
blood test
blood lint
blood bench benches                  # benchmarks
blood run greet.main -- "fr-CA, en;q=0.8"   # examples/greet
blood run switcher.main                     # a window that changes language
blood run cldr_gen.main                     # regenerate the CLDR tables
```

Specifications, including where Hemoglot differs from the JavaScript
implementation and from browsers, are in [docs/spec](docs/spec/README.md).

## License

[Apache-2.0](LICENSE); see [NOTICE](NOTICE). The CLDR data is under the
[Unicode License V3](UNICODE-LICENSE.txt).
[THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md) lists what comes from where.
