---
id: TC-BUG-60-09
type: happy
layer: functional
covers: ["AC5", "What should happen: pageSize * pageIndex at most 2147483647 (inclusive)"]
priority: P1
---

# TC-BUG-60-09: pageSize 1 with pageIndex 2147483647 answers 200 with an empty page

## Why

- AC5: a product equal to 2147483647 is the boundary just inside the limit; an exclusive comparison, or a check done in `int` arithmetic, would wrongly reject or mis-handle it.

## Preconditions

- Catalog API in-process on the functional fixture (`tests/Catalog.FunctionalTests`) with the demo catalog seeded. The fixture is shared with other tests in the class that add and delete items, so the total item count is not fixed; the case reads it from a baseline request in the same test. Anonymous caller (no token).

## Steps

1. Baseline: `GET /api/catalog/items?api-version=1.0&pageSize=10&pageIndex=0`; read its `count` as `baselineCount`.
2. `GET /api/catalog/items?api-version=1.0&pageSize=1&pageIndex=2147483647`.

## Expected result

- Status `200`.
- Body `data` is an empty list.
- Body `count` is greater than `0` and equal to `baselineCount`.
