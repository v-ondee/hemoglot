# Syntax

The grammar is [upstream/fluent.ebnf](upstream/fluent.ebnf). This file adds what the
EBNF leaves out. The AST mirrors upstream node names.

## Input

- UTF-8 (`str`). Every Unicode scalar value is allowed in content.
- A line ends at `\n` or `\r\n`; `\r\n` becomes `\n` in patterns and comments.
  `Junk.content` is the source slice, unchanged. A lone `\r` is an ordinary character.
- Only U+0020 is inline blank. A tab is not.
- Parsing never fails and never traps. Bad input becomes `Junk`.

## AST

| Node | Fields |
|---|---|
| `Resource` | `body: Vec<Entry>` |
| `Entry` | `Message`, `Term`, `Comment`, `GroupComment`, `ResourceComment`, `Junk` |
| `Message` | `id`, `value: Option<Pattern>`, `attributes`, `comment: Option<str>` |
| `Term` | `id` (without `-`), `value: Pattern`, `attributes`, `comment: Option<str>` |
| `Attribute` | `id`, `value: Pattern` |
| `Pattern` | `elements`: `Text(str)` or `Placeable(Expression)` |
| `Expression` | `StringLiteral`, `NumberLiteral`, `MessageReference`, `TermReference`, `VariableReference`, `FunctionReference`, `SelectExpression`, nested `Placeable` |
| `Variant` | `key` (identifier or number literal), `value: Pattern`, `is_default: bool` |
| `CallArguments` | `positional`, `named` |
| `Junk` | `content: str`, `annotations` |

Literals keep their source text. `"\u0041"` is stored as written and unescaped by
the resolver.

## Building patterns

A *block line* is a continuation line of a pattern.

1. The common indent is the smallest indent among block lines. A `{` that starts a
   line with no indent counts as 0. Blank lines and the text on the `=` line do not
   count.
2. Remove the common indent from every block line. Indent beyond it is text.
3. Blank lines inside a pattern are kept as `\n`.
4. Join adjacent text elements.
5. Remove leading `\n` from the first element and trailing spaces from the last.
   Drop empty text elements.

A block line may not start with `.`, `*` or `[`. It may start with `{`.

## Comments

- `#`, `##` and `###` need a space or a line end after them. `#x` is junk.
- Adjacent lines of the same level join with `\n`.
- A `#` comment directly above a message or term, with no blank line, becomes its
  `comment`. `##` and `###` never attach.

## Junk

A broken entry consumes its first line, then every following line until one that
starts with an ASCII letter, `-` or `#`.

## Validation

The parser rejects these, although the EBNF accepts them. The entry becomes `Junk`.

| Rule | Example |
|---|---|
| A function name is `[A-Z][A-Z0-9_-]*` | `{ Foo() }` |
| A selector is a string or number literal, variable, function call or term attribute | `{ msg -> ... }` |
| A term attribute is not a placeable | `{ -brand.gender }` |
| Named argument names are unique | `F(a: 1, a: 2)` |
| Positional arguments come before named ones | `F(a: 1, $x)` |
| A named argument value is a string or number literal | `F(a: $x)` |
| A select expression has exactly one default variant | |
| A message has a value or at least one attribute; a term has a value | `key =` |

## Errors

Each `Junk` carries at least one annotation: a `code`, its `arguments`, a `message`
and a byte offset. A `line_column(source, offset)` helper gives 0-based positions.

Codes follow `@fluent/syntax` (`E0003` expected token, and so on) so that tooling
can share documentation. `E0001` means nesting is too deep. A validation error is
reported in preference to the syntax errors that follow from it. Columns count bytes. The fixtures contain empty `annotations`, so codes need
their own tests. See [upstream/errors.md](upstream/errors.md).

## Limits

Nesting of placeables and call arguments is capped at `MAX_NESTING` (100). Deeper input is junk, so hostile
files cannot exhaust the stack.
