import { test, expect } from '../demo';
import { reproduction } from '../fixtures';
import { url } from './ports';
import { loadScenario } from './scenario';

// BUG-60: GET /api/catalog/items answers 400 with a validation problem for a negative page index instead of 500.
// The other cases (TC-BUG-60-01 to -10) are in tests/Catalog.FunctionalTests/CatalogApiTests.cs, which also pin the exact error text.

test.beforeAll(() => {
  loadScenario('bug-60');
});

test('TC-BUG-60-11 on the test stack, the v1 catalog list with pageIndex -1 answers 400 instead of 500', async ({ request }) => {
  await reproduction('List the catalog with page index -1 on API version 1.0', async () => {
    const response = await request.get(`${url('catalog')}/api/catalog/items?api-version=1.0&pageSize=10&pageIndex=-1`);
    expect(response.status()).toBe(400);
    expect(response.headers()['content-type']?.split(';')[0].trim()).toBe('application/problem+json');
    const problem = await response.json();

    const v2Response = await request.get(`${url('catalog')}/api/catalog/items?api-version=2.0&pageSize=10&pageIndex=-1`);
    expect(v2Response.status()).toBe(400);
    const v2Problem = await v2Response.json();
    expect(v2Problem.errors.pageIndex).toHaveLength(1);
    expect(typeof v2Problem.errors.pageIndex[0]).toBe('string');
    expect(v2Problem.errors.pageIndex[0]).not.toBe('');
    expect(problem.errors.pageIndex).toEqual(v2Problem.errors.pageIndex);
  });
});
