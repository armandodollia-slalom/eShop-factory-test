<!-- head: 80e504a6ffe459cef03acd791c8ecc5f2ecab024 -->
## Demo video

No demo video: this change has no browser-visible part (backend only). (commit 80e504a)

## Before the fix / After the fix

### BUG-60


**1.** Ask the Catalog API for the list of catalog items on API version 1.0, with ten items per page and a page index of -1, to see how it handles a page index below zero.

```
GET /api/catalog/items?api-version=1.0&pageSize=10&pageIndex=-1
```

Before the fix:

```
HTTP 500
```

After the fix:

```
HTTP 400
content-type: application/problem+json

{"type":"https://tools.ietf.org/html/rfc9110#section-15.5.1","title":"One or more validation errors occurred.","status":400,"errors":{"pageIndex":["The page index must be 0 or more."]},"traceId":"00-86241a78bec7fb55c830bb3ada42ea14-938078cbdd452940-01"}
```

**What changed:** Before the fix the request crashes with a 500 and no explanation; after the fix it answers 400 with a problem response saying under pageIndex that the page index must be 0 or more.
