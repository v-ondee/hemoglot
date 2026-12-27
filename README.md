![Hemoglot: Project Fluent localization for Blood](visuals/banner.png)

# Hemoglot

[Project Fluent](https://projectfluent.org/) localization for [Blood](https://github.com/anomalyco/blood).

> **Early.** Hemoglot is at 0.1.0 and Blood is pre-alpha: expect changes in both.

```ftl
unread = { $count ->
    [one] You have { $count } unread message.
   *[other] You have { $count } unread messages.
}
```

```blood
let bundle = hemoglot.Bundle.new("en")
let problems = bundle.add_resource(hemoglot.parse(source))
let args: Map<str, hemoglot.Value> = Map.new()
args.insert("count", hemoglot.Value.int(3))
let errors: Vec<hemoglot.Error> = []
let text = bundle.format("unread", args, mut errors)
```

`source` is the FTL text: the packages read no files and declare `caps: []`.

![One message formatted in five languages, then numbers and dates](visuals/hemoglot.gif)

[How these visuals are built](visuals/README.md)

## Packages

| Package | What it does |
|---|---|
| [`hemoglot`](pkg/hemoglot/README.md) | Fluent 1.0 parser and resolver, plural rules and numbers for all CLDR locales, locale negotiation and fallback |
| [`hemoglot_dates`](pkg/hemoglot_dates/README.md) | localized dates and times |
| [`hemoglot_zones`](pkg/hemoglot_zones/README.md) | dates with time zone names |

Dates are optional because their tables are large. In a small macOS arm64
program, `hemoglot` builds to about 0.4 MB, 1.1 MB with `hemoglot_dates` and
4.1 MB with `hemoglot_zones`.

## Use it

Add to `package.blood`, keeping only the packages you need, then run
`blood pkg lock`:

```blood
deps: [
    Dep { name: "hemoglot", source: .Git { url: "https://github.com/v-ondee/hemoglot.git", tag: "v0.1.0", path: "pkg/hemoglot" } }
    Dep { name: "hemoglot_dates", source: .Git { url: "https://github.com/v-ondee/hemoglot.git", tag: "v0.1.0", path: "pkg/hemoglot_dates" } }
]
```

## Work on it

Needs Blood 0.0.24. Run from the repository root:

```sh
blood check
blood test
blood lint
blood bench benches                  # benchmarks
blood run greet.main -- "fr-CA, en;q=0.8"   # examples/greet
blood run cldr_gen.main                     # regenerate the CLDR tables
```

Specifications, including where Hemoglot differs from the JavaScript
implementation and from browsers, are in [docs/spec](docs/spec/README.md).

## License

[Apache-2.0](LICENSE); see [NOTICE](NOTICE). The CLDR data is under the
[Unicode License V3](UNICODE-LICENSE.txt).
[THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md) lists what comes from where.
