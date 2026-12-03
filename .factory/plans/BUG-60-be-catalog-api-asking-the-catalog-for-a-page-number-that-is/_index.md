---
story: BUG-60
story-issue: "https://github.com/armandodollia-slalom/eShop-factory-test/issues/379"
story-sha: f2f5fe39ae97
plan-sha: 76830ad141e4
verified-score: 10
verified-at: "2026-12-03T06:37:47.221Z"
verified-by: test-planner@7621e122/council
automation-sha: 30aa8e03a6d4
automation-plan-sha: 76830ad141e4
automation-score: 9.5
automation-verified-at: "2026-12-03T10:24:40.481Z"
---
# Test plan: BUG-60 [BE - Catalog API] - Asking the catalog for a page number that is negative or too large answers with a server error

Scope: `GET /api/catalog/items` on `api-version=1.0` and `2.0` must answer `400` with a validation problem (`application/problem+json`, `errors.pageIndex`) when `pageIndex` is below 0 or `pageSize * pageIndex` exceeds 2147483647, instead of `500`, while valid requests (first page, past-the-end page, product exactly 2147483647) still answer `200`. Every acceptance criterion is covered at the functional layer (`tests/Catalog.FunctionalTests`); one e2e request test reproduces the bug on the test stack.

| ID | Title | Type | Layer | Covers |
| --- | --- | --- | --- | --- |
| TC-BUG-60-01 | v1 list with pageIndex -1 answers 400 with the page index message | sad | functional | AC1 |
| TC-BUG-60-02 | v1 list with pageIndex 300000000 answers 400 with the too-large message | sad | functional | AC2 |
| TC-BUG-60-03 | v2 list with pageIndex -1 answers 400 with the page index message | sad | functional | AC3; What happens 5 |
| TC-BUG-60-04 | v2 list with pageIndex 300000000 answers 400 with the too-large message | sad | functional | AC3 |
| TC-BUG-60-05 | v1 list with pageIndex 0 still answers the first page | happy | functional | AC4; lower boundary |
| TC-BUG-60-06 | v2 list with pageIndex 0 still answers the first page | happy | functional | AC4 |
| TC-BUG-60-07 | v1 list with pageIndex 1000 answers 200 with an empty page and the real count | happy | functional | AC4 |
| TC-BUG-60-08 | v2 list with pageIndex 1000 answers 200 with an empty page and the real count | happy | functional | AC4 |
| TC-BUG-60-09 | pageSize 1 with pageIndex 2147483647 answers 200 with an empty page | happy | functional | AC5; upper boundary inside |
| TC-BUG-60-10 | pageSize 2 with pageIndex 1073741824 (product 2147483648) answers 400 | sad | functional | Upper boundary outside |
| TC-BUG-60-11 | On the test stack, v1 list with pageIndex -1 answers 400 instead of 500 | sad | e2e | Bug reproduction; AC1 |

## Out of scope

- `pageSize` rules (negative, zero or huge `pageSize`): the Test scope marks them out of scope.
- The semantic search endpoints (`/api/catalog/items/withsemanticrelevance`): the Implementation Notes say they validate too, but the ticket's behaviour and acceptance criteria name only the list endpoint.
- Other paged endpoints (by brand/type, by name): not named by the ticket.
- UI behaviour: the bug is API only.

## Open questions

- A `pageIndex` that is not a 32-bit integer (for example `2147483648` or `abc`) fails model binding before the new rule; the ticket does not state that outcome, so no case is written.
- Fields of the problem body beyond `errors.pageIndex` and the status (`title`, `type`) are not specified.
