---
id: TC-BUG-60-07
type: happy
layer: functional
covers: ["AC4", "What should happen: a page past the last one answers 200 with an empty data list"]
priority: P1
---

# TC-BUG-60-07: v1 list with pageIndex 1000 answers 200 with an empty page and the real count

## Why

- AC4 and the answered open question: a page past the end is a valid request, not an error; an over-eager fix that rejects it would break clients paging to the end.

## Preconditions

- Catalog API in-process on the functional fixture (`tests/Catalog.FunctionalTests`) with the demo catalog seeded. The fixture is shared with other tests in the class that add and delete items, so the total item count is not fixed; the case reads it from a baseline request in the same test. Anonymous caller (no token).

## Steps

1. Baseline: `GET /api/catalog/items?api-version=1.0&pageSize=10&pageIndex=0`; read its `count` as `baselineCount`.
2. `GET /api/catalog/items?api-version=1.0&pageSize=10&pageIndex=1000`.

## Expected result

- Status `200`.
- Body `pageIndex` is `1000`, `data` is an empty list.
- Body `count` is greater than `0` and equal to `baselineCount`.
