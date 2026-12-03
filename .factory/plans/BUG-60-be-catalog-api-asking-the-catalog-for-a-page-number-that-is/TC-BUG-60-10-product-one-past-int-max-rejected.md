---
id: TC-BUG-60-10
type: sad
sad-path: boundary
layer: functional
covers: ["What should happen: pageSize * pageIndex above 2147483647 is 400"]
priority: P1
---

# TC-BUG-60-10: pageSize 2 with pageIndex 1073741824 (product 2147483648) answers 400

## Why

- Boundary just outside the limit (one past 2147483647); paired with TC-BUG-60-09 it pins the comparison on both sides, which the far-out value 300000000 in TC-BUG-60-02 does not.

## Preconditions

- Catalog API in-process on the functional fixture (`tests/Catalog.FunctionalTests`) with the demo catalog seeded (101 items). Anonymous caller (no token).

## Steps

1. `GET /api/catalog/items?api-version=1.0&pageSize=2&pageIndex=1073741824`.

## Expected result

- Status `400` (not `500`), `Content-Type` `application/problem+json`.
- Body `errors.pageIndex` equals `["The page index is too large for the page size."]`.
