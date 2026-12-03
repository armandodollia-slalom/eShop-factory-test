---
id: TC-BUG-60-11
type: sad
sad-path: validation
layer: e2e
covers: ["What happens 3", "AC1", "Test scope: e2e request test"]
priority: P1
---

# TC-BUG-60-11: On the test stack, v1 list with pageIndex -1 answers 400 instead of 500

## Why

- Bug reproduction through the service's public interface on the running stack, as the Test scope asks ("an e2e request test is enough"). On the unfixed code it fails at the status check (500).

## Preconditions

- Test stack up with scenario `default` (101 catalog items). Catalog API reachable at its test stack URL; no sign-in.

## Steps

1. As an anonymous client (Playwright `request`, no token), send `GET /api/catalog/items?api-version=1.0&pageSize=10&pageIndex=-1` to the Catalog API on the test stack.

## Expected result

- Status `400` (not `500`), `Content-Type` `application/problem+json`.
- Body `errors.pageIndex` equals `["The page index must be 0 or more."]`.
