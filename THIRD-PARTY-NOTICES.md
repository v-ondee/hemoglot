# Third-party notices

## Unicode License V3

The CLDR data in `tools/cldr_gen/data/`, and the files generated from it
(`pkg/hemoglot/*_data.blood`, `pkg/hemoglot_dates/data.blood`,
`pkg/hemoglot_zones/data.blood`), are Copyright © 1991-2026 Unicode, Inc., under
the Unicode License V3: [UNICODE-LICENSE.txt](UNICODE-LICENSE.txt).

## Project Fluent, Apache License 2.0

Copyright 2013 (fluent.js) and 2019 (the specification) Mozilla Foundation and
others. Text of the license:
[LICENSE](LICENSE). Hemoglot's attribution notice is in [NOTICE](NOTICE).

- `docs/spec/upstream/`: the specification and parser fixtures, copied unchanged
  from <https://github.com/projectfluent/fluent>.
- `pkg/hemoglot/negotiation.blood` and `negotiation_tests.blood`: ported to Blood
  and changed from `fluent-langneg` in <https://github.com/projectfluent/fluent.js>.
- `pkg/hemoglot/errors.blood`: the error messages of `fluent-syntax` in the same
  repository.
- The parser and resolver are otherwise written for Blood, following the
  behaviour of `fluent.js` and `fluent-rs`.

Copyright of the Project Fluent material belongs to its contributors.
