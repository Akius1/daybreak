import { module, test } from 'qunit';
import { setupRenderingTest } from 'daybreak/tests/helpers';
import { render } from '@ember/test-helpers';
import Sparkline from 'daybreak/components/sparkline';

module('Integration | Component | sparkline', function (hooks) {
  setupRenderingTest(hooks);

  test('renders one path segment per data point', async function (assert) {
    const values = [5, 3, 8, 2, 6];

    await render(<template><Sparkline @values={{values}} /></template>);

    const path = this.element.querySelector('svg path');
    assert.ok(path, 'renders an svg path');
    const d = path.getAttribute('d');
    assert.true(d.startsWith('M'), 'path starts with a move command');
    assert.strictEqual(
      d.match(/L/g).length,
      values.length - 1,
      'one line segment per following point',
    );
  });

  test('marks the most recent value with an end dot', async function (assert) {
    const values = [5, 3, 8];

    await render(<template><Sparkline @values={{values}} /></template>);

    assert.dom('svg circle').exists({ count: 1 });
  });

  test('with @invert, an improving rank series slopes upward', async function (assert) {
    // Position went from 20 to 1: visually this must climb.
    const values = [20, 1];

    await render(
      <template><Sparkline @values={{values}} @invert={{true}} /></template>,
    );

    const d = this.element.querySelector('svg path').getAttribute('d');
    const ys = [...d.matchAll(/[ML][\d.]+,([\d.]+)/g)].map((m) =>
      parseFloat(m[1]),
    );
    assert.true(
      ys.at(-1) < ys[0],
      `last y (${ys.at(-1)}) is above first y (${ys[0]})`,
    );
  });

  test('is hidden from assistive tech — the surrounding table carries the values', async function (assert) {
    const values = [1, 2];

    await render(<template><Sparkline @values={{values}} /></template>);

    assert.dom('svg').hasAria('hidden', 'true');
  });
});
