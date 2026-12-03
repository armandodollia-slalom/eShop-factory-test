---
id: TC-BUG-60-04
type: sad
sad-path: boundary
layer: functional
covers: ["AC3", "What should happen: pageSize * pageIndex at most 2147483647"]
priority: P1
---

# TC-BUG-60-04: v2 list with pageIndex 300000000 answers 400 with the too-large message

## Why

- AC3: version 2 must reject the overflowing product the same way as version 1; a fix in only one handler would leave a 500 here.

## Preconditions

- Catalog API in-process on the functional fixture (`tests/Catalog.FunctionalTests`) with the demo catalog seeded (101 items). Anonymous caller (no token).

## Steps

1. `GET /api/catalog/items?api-version=2.0&pageSize=10&pageIndex=300000000`.

## Expected result

- Status `400` (not `500`), `Content-Type` `application/problem+json`.
- Body `errors.pageIndex` equals `["The page index is too large for the page size."]`.
