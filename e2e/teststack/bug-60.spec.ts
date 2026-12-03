import { test, expect } from '../demo';
import { reproduction } from '../fixtures';
import { url } from './ports';
import { loadScenario } from './scenario';

// BUG-60: GET /api/catalog/items answers 400 with a validation problem for a negative page index instead of 500.
// The other cases (TC-BUG-60-01 to -10) are in tests/Catalog.FunctionalTests/CatalogApiTests.cs,
// which also check the exact message against CatalogApi.PageIndexBelowZeroMessage.

const LIST = (version: string) => `${url('catalog')}/api/catalog/items?api-version=${version}&pageSize=10&pageIndex=-1`;

test.beforeAll(() => {
  loadScenario('bug-60');
});

test('TC-BUG-60-11 on the test stack, the catalog list with pageIndex -1 answers 400 instead of 500', async ({ request }) => {
  await reproduction('List the catalog with page index -1 on API versions 1.0 and 2.0', async () => {
    const errors: unknown[] = [];
    for (const version of ['1.0', '2.0']) {
      const response = await request.get(LIST(version));
      expect(response.status()).toBe(400);
      expect(response.headers()['content-type']?.split(';')[0].trim()).toBe('application/problem+json');
      const problem = await response.json();
      expect(problem.errors.pageIndex).toHaveLength(1);
      expect(typeof problem.errors.pageIndex[0]).toBe('string');
      expect(problem.errors.pageIndex[0]).not.toBe('');
      errors.push(problem.errors.pageIndex);
    }
    expect(errors[1]).toEqual(errors[0]);
  });
});
