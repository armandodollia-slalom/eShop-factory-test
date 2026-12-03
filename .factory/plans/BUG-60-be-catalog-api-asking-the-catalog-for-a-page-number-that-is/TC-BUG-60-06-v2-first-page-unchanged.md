---
id: TC-BUG-60-06
type: happy
layer: functional
covers: ["AC4"]
priority: P2
---

# TC-BUG-60-06: v2 list with pageIndex 0 still answers the first page

## Why

- AC4 says "on either version": the validation added to the version 2 handler must not break its happy path.

## Preconditions

- Catalog API in-process on the functional fixture (`tests/Catalog.FunctionalTests`) with the demo catalog seeded. The fixture is shared with other tests in the class that add and delete items, so the total item count is not fixed; the case reads it from a baseline request in the same test. Anonymous caller (no token).

## Steps

1. `GET /api/catalog/items?api-version=2.0&pageSize=10&pageIndex=0`.

## Expected result

- Status `200`.
- Body `pageIndex` is `0`, `pageSize` is `10`, `data` has 10 items.
- Body `count` is greater than `0` and equal to `count` from a second `GET /api/catalog/items?api-version=2.0&pageSize=10&pageIndex=0` made right after in the same test (no fixed total is asserted).
