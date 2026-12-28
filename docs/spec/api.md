# Blood API

The public surface as implemented. Names and signatures may change before 1.0.

```blood
namespace hemoglot

pub fn parse(source: str) -> Resource
pub const CLDR_VERSION: str

pub enum Value {
    Str(str),
    Number(Number),
    DateTime(DateTime),
    None,
}
pub fn Value.int(n: i64) -> Value
pub fn Value.float(n: f64) -> Value
pub fn Value.date_time(at: std.time.DateTime) -> Value
pub fn Value.zoned(at: std.time.DateTime, move zone: Zone) -> Value
pub fn Zone.at(zone: Zone, at: std.time.DateTime) -> DateTime

pub struct DateTime { pub at: std.time.DateTime, pub zone: Option<Zone>, pub options: DateTimeOptions }
pub struct Zone { pub offset_minutes: i32, pub id: str, pub daylight: bool }

pub fn Bundle.new(locale: str) -> Bundle
pub fn Bundle.add_resource(mut b: Bundle, move r: Resource) -> Vec<Error>
pub fn Bundle.add_resource_overriding(mut b: Bundle, move r: Resource) -> Vec<Error>
pub fn Hooks.new() -> Hooks
pub fn Hooks.add_function(mut h: Hooks, move name: str, f: fn(Args) -> Result<Value, FunctionError>)
pub fn Hooks.set_isolating(mut h: Hooks, on: bool)
pub fn Hooks.set_transform(mut h: Hooks, f: fn(str, str) -> str)   // locale, text
pub fn Hooks.set_date_formatter(mut h: Hooks, f: fn(str, DateTime) -> str)
pub fn Bundle.has_message(b: Bundle, id: str) -> bool
pub fn Bundle.locale(b: Bundle) -> str

pub fn Bundle.format(b: Bundle, h: Hooks, id: str, args: Map<str, Value>, mut errors: Vec<Error>) -> str
pub fn Bundle.format_attribute(b: Bundle, h: Hooks, id: str, attr: str, args: Map<str, Value>, mut errors: Vec<Error>) -> str

pub struct Error {
    pub kind: ErrorKind
    pub name: str
    pub annotation: Option<Annotation>
    pub locale: str
}
```

Intended use:

```blood
let bundle = hemoglot.Bundle.new("en-US")
let errors = bundle.add_resource(hemoglot.parse(r"hello = Hello, { $name }!"))
let args: Map<str, hemoglot.Value> = Map.new()
args.insert("name", .Str("Ada"))
let text = bundle.format(hemoglot.Hooks.new(), "hello", args, mut errors)
```

`text` is `"Hello, \u2068Ada\u2069!"`.

FTL written inline needs a raw string (`r"..."`): in an ordinary string Blood
interpolates `$name`.

## Negotiation and fallback

```blood
pub enum Strategy { Filtering, Matching, Lookup }
pub fn negotiate(requested: Vec<str>, available: Vec<str>, strategy: Strategy, default_locale: Option<str>) -> Vec<str>
pub fn accepted_languages(header: str) -> Vec<str>

pub fn Localization.new(move bundles: Vec<Bundle>, move hooks: Hooks) -> Localization
pub fn Localization.has_message(l: Localization, id: str) -> bool
pub fn Localization.locale_of(l: Localization, id: str) -> Option<str>
pub fn Localization.format(l: Localization, id: str, args: Map<str, Value>, mut errors: Vec<Error>) -> str
pub fn Localization.format_attribute(l: Localization, id: str, attr: str, args: Map<str, Value>, mut errors: Vec<Error>) -> str
```

An app negotiates, then builds one bundle for each locale it got, in order:

```blood
let wanted = hemoglot.accepted_languages(header)
let chosen = hemoglot.negotiate(wanted, ["de", "en", "fr"], .Filtering, .Some("en"))
let bundles: Vec<hemoglot.Bundle> = []
for locale in chosen {
    let bundle = hemoglot.Bundle.new(locale)
    let problems = bundle.add_resource(hemoglot.parse(source_of(locale)))
    bundles.push(move bundle)
}
let text = hemoglot.Localization.new(move bundles, hemoglot.Hooks.new()).format("hello", args, mut errors)
```

`source_of` is the app's own: the package reads no files.

## The current language

`Translator` is a service, so the language is not passed from function to
function. `provide` chooses it and a function that shows text declares
`needs { hemoglot.Translator }`.

```blood
pub service Translator {
    fn message(id: str, args: Map<str, Value>, mut errors: Vec<Error>) -> str;
    fn attribute(id: str, attr: str, args: Map<str, Value>, mut errors: Vec<Error>) -> str;
    fn switch_to(locale: str, mut errors: Vec<Error>) -> bool { false }
    fn report(error: Error) {}
}
pub layer Translator.Localized(messages: view Localization): Translator

pub fn msg(id: str) -> Msg
pub fn Msg.attr(move m: Msg, attr: str) -> Msg
pub fn Msg.int(move m: Msg, name: str, n: i64) -> Msg
pub fn Msg.float(move m: Msg, name: str, n: f64) -> Msg
pub fn Msg.value<T: ToValue>(move m: Msg, name: str, x: T) -> Msg
pub trait ToValue { fn to_value(x: Self) -> Value; }   // str, i64, u64, f64, Value and both DateTime types
pub fn Msg.text(m: Msg) -> str needs { Translator }
```

```blood
provide { hemoglot.Translator.Localized(messages) } {
    let text = hemoglot.msg("unread").int("count", 3).text()
}
```

`value` takes any `ToValue`, so a date is passed as it is:
`.value("date", at)`. A number written in place has no type to go by, so it
takes `.int("count", 3)` or `.float(..)`.

A date with a time zone is best made by `hemoglot_tz`, which knows a zone by
its name:

```blood
let paris = hemoglot_tz.TimeZone.load("Europe/Paris")?   // needs std.sys.Fs
.value("when", paris.from_utc(instant))
```

An app that already knows the offset can use a `hemoglot.Zone`:
`.value("when", zone.at(local))`, where `local` is the time there.

Errors are dropped unless a layer over the translator takes them:

```blood
layer Printed: hemoglot.Translator needs { hemoglot.Translator, std.sys.Stdio } {
    fn report(error: hemoglot.Error) {
        std.sys.Stdio.eprintln("${error.locale}: ${error.kind} ${error.name}")
    }
    ..
}

provide { std.sys.Host, hemoglot.Translator.Localized(messages), Printed } { .. }
```

- A nested `provide` of `Translator.Localized` changes the language and leaves
  the handler behind: name the handler there too.
- A fallback reports `UnknownMessage` for each locale passed over.
- Errors of `add_resource` are returned by it and do not reach `report`.

### Changing the language while running

`Translator.Switchable` loads a language when it is switched to, so the code
that shows messages never knows which one is in use.

```blood
pub service Catalog {
    fn locales() -> Vec<str>;                  // what the app has strings for
    fn source(locale: str) -> Option<str>;     // the app reads its own files
    fn prepare(locale: str, mut h: Hooks) {}   // dates, functions, isolation
}
pub layer Translator.Switchable(fallback: str): Translator needs { Catalog }
pub fn switch_to(locale: str) -> bool needs { Translator }
```

```blood
provide { MyCatalog, hemoglot.Translator.Switchable("en") } {
    let _ = hemoglot.switch_to("fr")
    let text = hemoglot.msg("hello").text()
}
```

- `MyCatalog` is the app's own layer of `hemoglot.Catalog`. Name an app's
  layers in its own namespace: `layer MyCatalog: hemoglot.Catalog`.
- Until the first `switch_to`, every message is `{id}`.
- `switch_to` returns `false`, and changes nothing, when `source` has no strings
  for the locale, `locales` left it out, or the translator cannot switch (`Translator.Localized`).
- A switch reads the locale and `fallback` again, so it also picks up edited
  files. Parse errors go to `report`.
- Text already shown does not change: the app draws it again.
- `prepare` runs at `provide`, once for each of `locales` and the fallback, so
  languages can be set up differently. Strings are still read at `switch_to`.
- A message taken from the fallback is formatted as the fallback is.
- `Translator` is for an app that shows one language at a time. It is not
  shareable: parallel tasks cannot use it.
- For parallel work, such as a server answering each request in its own
  language, a task builds its own `Localization` and calls `format`. A
  `Localization` holds functions, so it cannot be passed into a task from
  outside.

## Dates

Localized dates come from a second package:

```blood
let bundle = hemoglot.Bundle.new("de")
let hooks = hemoglot.Hooks.new()
hemoglot_dates.install(mut hooks)    // or hemoglot_zones.install(mut hooks)
```

```blood
namespace hemoglot_dates
pub fn install(mut h: hemoglot.Hooks)
pub fn format(locale: str, value: hemoglot.DateTime) -> str

namespace hemoglot_zones
pub fn install(mut h: hemoglot.Hooks)
pub fn format(locale: str, value: hemoglot.DateTime) -> str
pub fn zone_name(locale: str, zone: hemoglot.Zone, style: hemoglot.ZoneStyle) -> Option<str>
```

See [formatting.md](formatting.md#datetime) for options and limits.

## Rules

- `format` has no `fails`: a caller always has something to show. An unknown `id`
  returns `{id}` and records `UnknownMessage`.
- `add_resource` keeps the first definition of an id and reports `Overriding` for
  later ones. `add_resource_overriding` replaces instead. Junk is reported as a
  `Parse` error; the other entries still load.
- Terms cannot be formatted directly.
- A bundle holds one locale. `Localization` falls back across several.
- Every `Error` names the locale of the bundle that reported it.
- No host access: apps read `.ftl` files themselves and pass text in.
- A `Number` is an integer or float plus its digit options, so options follow the
  value through `NUMBER` and into selection.

## Custom functions

Blood stores only functions that capture nothing, so a function receives all it
needs through `Args` (positional and named values, plus the locale). State that
comes from the app, such as the platform, is passed as a variable instead.
