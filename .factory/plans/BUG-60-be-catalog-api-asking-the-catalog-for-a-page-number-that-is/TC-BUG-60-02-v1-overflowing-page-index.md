---
id: TC-BUG-60-02
type: sad
sad-path: boundary
layer: functional
covers: ["AC2", "What should happen: pageSize * pageIndex at most 2147483647"]
priority: P1
---

# TC-BUG-60-02: v1 list with pageIndex 300000000 answers 400 with the too-large message

## Why

- AC2: `10 * 300000000` overflows `int` into a negative skip and answered 500. Separate from TC-BUG-60-01 because it is a different rule with a different message.

## Preconditions

- Catalog API in-process on the functional fixture (`tests/Catalog.FunctionalTests`) with the demo catalog seeded (101 items). Anonymous caller (no token).

## Steps

1. `GET /api/catalog/items?api-version=1.0&pageSize=10&pageIndex=300000000`.

## Expected result

- Status `400` (not `500`), `Content-Type` `application/problem+json`.
- Body `errors.pageIndex` equals `["The page index is too large for the page size."]`.
