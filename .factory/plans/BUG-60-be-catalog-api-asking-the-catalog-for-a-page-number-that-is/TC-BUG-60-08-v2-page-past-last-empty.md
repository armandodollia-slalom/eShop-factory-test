---
id: TC-BUG-60-08
type: happy
layer: functional
covers: ["AC4"]
priority: P2
---

# TC-BUG-60-08: v2 list with pageIndex 1000 answers 200 with an empty page and the real count

## Why

- AC4 says "on either version"; version 2 has its own handler, so the past-the-end page is checked there too.

## Preconditions

- Catalog API in-process on the functional fixture (`tests/Catalog.FunctionalTests`) with the demo catalog seeded. The fixture is shared with other tests in the class that add and delete items, so the total item count is not fixed; the case reads it from a baseline request in the same test. Anonymous caller (no token).

## Steps

1. Baseline: `GET /api/catalog/items?api-version=2.0&pageSize=10&pageIndex=0`; read its `count` as `baselineCount`.
2. `GET /api/catalog/items?api-version=2.0&pageSize=10&pageIndex=1000`.

## Expected result

- Status `200`.
- Body `pageIndex` is `1000`, `data` is an empty list.
- Body `count` is greater than `0` and equal to `baselineCount`.
