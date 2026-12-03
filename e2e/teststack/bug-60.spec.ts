import { execFileSync } from 'child_process';
import { test, expect } from '../demo';
import { reproduction } from '../fixtures';
import { url } from './ports';
import { loadScenario } from './scenario';

// BUG-60: GET /api/catalog/items answers 400 with a validation problem for a negative page index instead of 500.
// The other cases (TC-BUG-60-01 to -10) are in tests/Catalog.FunctionalTests/CatalogApiTests.cs.

const LIST_V1_NEGATIVE_PAGE = `${url('catalog')}/api/catalog/items?api-version=1.0&pageSize=10&pageIndex=-1`;

/** The compiled value of a CatalogApi constant, read from the built Catalog.API assembly by catalog-api-constant.cs. */
function catalogApiConstant(name: string): string {
  return execFileSync('dotnet', ['run', `${__dirname}/catalog-api-constant.cs`, '--', name], {
    encoding: 'utf8',
    stdio: ['ignore', 'pipe', 'inherit'],
    windowsHide: true,
  });
}

test.beforeAll(() => {
  loadScenario('bug-60');
});

test('TC-BUG-60-11 on the test stack, the catalog list with pageIndex -1 answers 400 instead of 500', async ({ request }) => {
  const pageIndexBelowZeroMessage = catalogApiConstant('PageIndexBelowZeroMessage');
  await reproduction('List the catalog with page index -1 on API version 1.0', async () => {
    const response = await request.get(LIST_V1_NEGATIVE_PAGE);
    expect(response.status()).toBe(400);
    expect(response.headers()['content-type']?.split(';')[0].trim()).toBe('application/problem+json');
    const problem = await response.json();
    expect(problem.errors.pageIndex).toEqual([pageIndexBelowZeroMessage]);
  });
});
