<!-- head: 80e504a6ffe459cef03acd791c8ecc5f2ecab024 -->
## API changes

HTTP endpoints this PR adds, changes or removes (read by the `aspnet-minimal-api` route extractor), documented from OpenAPI and illustrated with the calls its e2e specs made (commit 80e504a).

| Change | Method | Endpoint | Service | Request | Responses | Recorded calls |
| --- | --- | --- | --- | --- | --- | --- |
| ✏️ Changed | `GET` | `/api/catalog/items` | catalog-api |  | 200, 400 | 1 (400) |
| ✏️ Changed | `GET` | `/api/catalog/items/by/{name}` | catalog-api |  | 200, 400 |  |
| ✏️ Changed | `GET` | `/api/catalog/items/type/{typeId}/brand/{brandId?}` | catalog-api |  | 200, 400 |  |
| ✏️ Changed | `GET` | `/api/catalog/items/type/all/brand/{brandId?}` | catalog-api |  | 200, 400 |  |
| ✏️ Changed | `GET` | `/api/catalog/items/withsemanticrelevance` | catalog-api |  |  |  |
| ✏️ Changed | `GET` | `/api/catalog/items/withsemanticrelevance/{text}` | catalog-api |  | 200, 400 |  |

### `GET /api/catalog/items`

✏️ Changed in `src/Catalog.API/Apis/CatalogApi.cs:23` · API versions 1.0, 2.0

List catalog items

**Parameters:** `PageSize` (query, integer | string(int32)), `PageIndex` (query, integer | string(int32)), `api-version` (query, string, required)

**Responses:** `200` `PaginatedItemsOfCatalogItem` OK · `400` `HttpValidationProblemDetails` Bad Request

<details><summary>Example: <code>400</code> · TC-BUG-60-11 on the test stack, the catalog list with pageIndex -1 answers 400 instead of 500</summary>

**Request**

```http
GET /api/catalog/items?api-version=1.0&pageSize=10&pageIndex=-1
```

**Response** `400` `application/problem+json`

```json
{"type":"https://tools.ietf.org/html/rfc9110#section-15.5.1","title":"One or more validation errors occurred.","status":400,"errors":{"pageIndex":["The page index must be 0 or more."]},"traceId":"00-86241a78bec7fb55c830bb3ada42ea14-938078cbdd452940-01"}
```

</details>

### `GET /api/catalog/items/by/{name}`

✏️ Changed in `src/Catalog.API/Apis/CatalogApi.cs:43` · API versions 1.0

Get catalog items by name

**Parameters:** `PageSize` (query, integer | string(int32)), `PageIndex` (query, integer | string(int32)), `name` (path, string, required), `api-version` (query, string, required)

**Responses:** `200` `PaginatedItemsOfCatalogItem` OK · `400` `HttpValidationProblemDetails` Bad Request

### `GET /api/catalog/items/type/{typeId}/brand/{brandId?}`

✏️ Changed in `src/Catalog.API/Apis/CatalogApi.cs:80` · API versions 1.0

Get catalog items by type and brand

**Parameters:** `PageSize` (query, integer | string(int32)), `PageIndex` (query, integer | string(int32)), `typeId` (path, integer | string(int32), required), `brandId` (path, integer | string(int32), required), `api-version` (query, string, required)

**Responses:** `200` `PaginatedItemsOfCatalogItem` OK · `400` `HttpValidationProblemDetails` Bad Request

### `GET /api/catalog/items/type/all/brand/{brandId?}`

✏️ Changed in `src/Catalog.API/Apis/CatalogApi.cs:85` · API versions 1.0

List catalog items by brand

**Parameters:** `PageSize` (query, integer | string(int32)), `PageIndex` (query, integer | string(int32)), `brandId` (path, integer | string(int32), required), `api-version` (query, string, required)

**Responses:** `200` `PaginatedItemsOfCatalogItem` OK · `400` `HttpValidationProblemDetails` Bad Request

### `GET /api/catalog/items/withsemanticrelevance`

✏️ Changed in `src/Catalog.API/Apis/CatalogApi.cs:73` · API versions 2.0

_Not in the OpenAPI documents._

### `GET /api/catalog/items/withsemanticrelevance/{text}`

✏️ Changed in `src/Catalog.API/Apis/CatalogApi.cs:66` · API versions 1.0

Search catalog for relevant items

**Parameters:** `PageSize` (query, integer | string(int32)), `PageIndex` (query, integer | string(int32)), `text` (path, string, required), `api-version` (query, string, required)

**Responses:** `200` `PaginatedItemsOfCatalogItem` OK · `400` `HttpValidationProblemDetails` Bad Request

<sub>Updated by `.github/workflows/factory-pr-demo-video.yml` on every push; edits inside this section are overwritten. Secrets in recorded calls are redacted and long bodies truncated.</sub>
