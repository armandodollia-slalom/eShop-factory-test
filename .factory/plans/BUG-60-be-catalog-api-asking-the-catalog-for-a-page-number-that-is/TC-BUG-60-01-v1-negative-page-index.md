---
id: TC-BUG-60-01
type: sad
sad-path: validation
layer: functional
covers: ["AC1", "What should happen: pageIndex 0 or more"]
priority: P1
---

# TC-BUG-60-01: v1 list with pageIndex -1 answers 400 with the page index message

## Why

- AC1: a negative page index reached `Skip(-10)` and answered 500. The functional layer runs the real endpoint against Postgres, the cheapest layer that proves the 500 is gone and the validation problem shape is right.

## Preconditions

- Catalog API in-process on the functional fixture (`tests/Catalog.FunctionalTests`) with the demo catalog seeded (101 items). Anonymous caller (no token).

## Steps

1. `GET /api/catalog/items?api-version=1.0&pageSize=10&pageIndex=-1`.

## Expected result

- Status `400` (not `500`), `Content-Type` `application/problem+json`.
- Body `errors.pageIndex` equals `["The page index must be 0 or more."]`.
