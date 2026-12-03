---
id: TC-BUG-60-03
type: sad
sad-path: validation
layer: functional
covers: ["AC3", "What happens 5"]
priority: P1
---

# TC-BUG-60-03: v2 list with pageIndex -1 answers 400 with the page index message

## Why

- AC3 and reproduction step 5: the version 2 list is reached through its own handler and failed on its own; a fix applied only to version 1 would leave this 500.

## Preconditions

- Catalog API in-process on the functional fixture (`tests/Catalog.FunctionalTests`) with the demo catalog seeded (101 items). Anonymous caller (no token).

## Steps

1. `GET /api/catalog/items?api-version=2.0&pageSize=10&pageIndex=-1`.

## Expected result

- Status `400` (not `500`), `Content-Type` `application/problem+json`.
- Body `errors.pageIndex` equals `["The page index must be 0 or more."]`.
