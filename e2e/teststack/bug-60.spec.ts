import { readFileSync } from 'node:fs';
import path from 'node:path';
import { test, expect } from '../demo';
import { reproduction } from '../fixtures';
import { url } from './ports';
import { loadScenario } from './scenario';

// BUG-60: GET /api/catalog/items answers 400 with a validation problem for a negative page index instead of 500.
// The other cases (TC-BUG-60-01 to -10) are in tests/Catalog.FunctionalTests/CatalogApiTests.cs.
// The expected error text is read from its one definition, CatalogApi.PageIndexBelowZeroMessage.
function pageIndexBelowZeroMessage(): string {
  const source = readFileSync(path.join(__dirname, '..', '..', 'src', 'Catalog.API', 'Apis', 'CatalogApi.cs'), 'utf8');
  const match = source.match(/PageIndexBelowZeroMessage\s*=\s*"([^"]*)"/);
  if (!match) throw new Error('CatalogApi.PageIndexBelowZeroMessage not found in src/Catalog.API/Apis/CatalogApi.cs');
  return match[1];
}

test.beforeAll(() => {
  loadScenario('bug-60');
});

test('TC-BUG-60-11 on the test stack, the v1 catalog list with pageIndex -1 answers 400 instead of 500', async ({ request }) => {
  await reproduction('List the catalog with page index -1 on API version 1.0', async () => {
    const response = await request.get(`${url('catalog')}/api/catalog/items?api-version=1.0&pageSize=10&pageIndex=-1`);
    expect(response.status()).toBe(400);
    expect(response.headers()['content-type']?.split(';')[0].trim()).toBe('application/problem+json');
    const problem = await response.json();
    expect(problem.errors.pageIndex).toEqual([pageIndexBelowZeroMessage()]);
  });
});
