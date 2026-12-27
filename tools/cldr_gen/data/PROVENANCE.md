# CLDR data

From <https://github.com/unicode-org/cldr-json>, tag `49.1.0`. Unicode License v3,
see [UNICODE-LICENSE.txt](../../../UNICODE-LICENSE.txt).

| File | Source |
|---|---|
| `plurals.json`, `ordinals.json` | copied unchanged from `cldr-json/cldr-core/supplemental/` |
| `numbers.json` | extracted from `cldr-numbers-full/main/*/numbers.json` and `cldr-core/supplemental/numberingSystems.json` |
| `dates.json` | extracted from `cldr-dates-full/main/*/{ca-gregorian,timeZoneNames}.json` and `cldr-core/supplemental/dayPeriods.json` |
| `zones.json` | extracted from `cldr-dates-full/main/*/timeZoneNames.json`, `cldr-core/supplemental/metaZones.json` and `cldr-bcp47/bcp47/timezone.json` |
| `locales.json` | extracted from `cldr-core/supplemental/{likelySubtags,aliases}.json` |

`plural_data.blood`, `number_data.blood` and `locale_data.blood` in `pkg/hemoglot`,
and `data.blood` in `pkg/hemoglot_dates` and `pkg/hemoglot_zones`, are generated
from these files.

## Updating

Check out the new tag of cldr-json, copy the two plural files here, change the tag
above, and run from the repository root:

```sh
blood run cldr_gen.main -- extract /path/to/cldr-json
blood run cldr_gen.main
blood test
```
