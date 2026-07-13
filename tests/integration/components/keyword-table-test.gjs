import { module, test } from 'qunit';
import { setupRenderingTest } from 'daybreak/tests/helpers';
import { render, click } from '@ember/test-helpers';
import KeywordTable from 'daybreak/components/keyword-table';

function makeRow(id, phrase, positions, volume) {
  const flat = positions;
  return {
    id,
    phrase,
    url: `/${id}`,
    volume,
    positions: flat,
    current: flat.at(-1),
    start: flat[0],
    delta: flat[0] - flat.at(-1),
    best: Math.min(...flat),
    aiCitations: {
      chatgpt: flat.map(() => 1),
      claude: flat.map(() => 0),
      gemini: flat.map(() => 0),
      perplexity: flat.map(() => 1),
    },
    aiRate: 0.5,
  };
}

const ROWS = [
  makeRow('alpha', 'alpha keyword', [9, 7, 5], 1000),
  makeRow('bravo', 'bravo keyword', [2, 2, 1], 90000),
  makeRow('charlie', 'charlie keyword', [20, 25, 30], 5000),
];

function phrasesIn(element) {
  return [...element.querySelectorAll('tbody .keyword-table__phrase')].map(
    (el) => el.textContent.trim(),
  );
}

module('Integration | Component | keyword-table', function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    // LinkTo needs the router to be initialized in a rendering test;
    // setupRouter is only reachable through router:main.
    // eslint-disable-next-line ember/no-private-routing-service
    this.owner.lookup('router:main').setupRouter();
  });

  test('renders a row per keyword, sorted by volume descending by default', async function (assert) {
    await render(<template><KeywordTable @keywords={{ROWS}} /></template>);

    assert.dom('tbody tr').exists({ count: 3 });
    assert.deepEqual(phrasesIn(this.element), [
      'bravo keyword',
      'charlie keyword',
      'alpha keyword',
    ]);
    assert
      .dom('th[aria-sort="descending"] .keyword-table__sort')
      .hasText('Volume');
  });

  test('clicking a column header sorts by it, and clicking again reverses', async function (assert) {
    await render(<template><KeywordTable @keywords={{ROWS}} /></template>);

    const positionHeader = [
      ...this.element.querySelectorAll('.keyword-table__sort'),
    ].find((el) => el.textContent.trim() === 'Position');

    await click(positionHeader);
    assert.deepEqual(
      phrasesIn(this.element),
      ['bravo keyword', 'alpha keyword', 'charlie keyword'],
      'position sorts ascending first — best rank on top',
    );

    await click(positionHeader);
    assert.deepEqual(
      phrasesIn(this.element),
      ['charlie keyword', 'alpha keyword', 'bravo keyword'],
      'second click reverses the direction',
    );
  });

  test('links each keyword to its detail route', async function (assert) {
    await render(<template><KeywordTable @keywords={{ROWS}} /></template>);

    assert
      .dom('tbody tr:first-child .keyword-table__phrase')
      .hasAttribute('href', /\/keyword\/bravo$/);
  });

  test('AI platform dots carry per-platform labels, never color alone', async function (assert) {
    await render(<template><KeywordTable @keywords={{ROWS}} /></template>);

    const dots = this.element.querySelectorAll('tbody tr:first-child .ai-dot');
    assert.strictEqual(dots.length, 4, 'one dot per platform');
    assert.true(
      dots[0].getAttribute('aria-label').startsWith('ChatGPT: cited'),
      'dot exposes platform and rate to assistive tech',
    );
  });
});
