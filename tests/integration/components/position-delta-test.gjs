import { module, test } from 'qunit';
import { setupRenderingTest } from 'daybreak/tests/helpers';
import { render } from '@ember/test-helpers';
import PositionDelta from 'daybreak/components/position-delta';

module('Integration | Component | position-delta', function (hooks) {
  setupRenderingTest(hooks);

  test('a positive delta reads as an improvement', async function (assert) {
    await render(<template><PositionDelta @delta={{3}} /></template>);

    assert.dom('.delta').hasClass('delta--good');
    assert.dom('.delta').includesText('▲');
    assert.dom('.delta').includesText('3');
    assert.dom('.delta').hasAria('label', 'Improved 3 positions');
  });

  test('a negative delta reads as a drop', async function (assert) {
    await render(<template><PositionDelta @delta={{-2}} /></template>);

    assert.dom('.delta').hasClass('delta--bad');
    assert.dom('.delta').includesText('▼');
    assert.dom('.delta').includesText('2');
    assert.dom('.delta').hasAria('label', 'Dropped 2 positions');
  });

  test('zero renders as flat, with no direction arrow', async function (assert) {
    await render(<template><PositionDelta @delta={{0}} /></template>);

    assert.dom('.delta').hasClass('delta--flat');
    assert.dom('.delta').doesNotIncludeText('▲');
    assert.dom('.delta').doesNotIncludeText('▼');
    assert.dom('.delta').hasAria('label', 'Unchanged');
  });
});
