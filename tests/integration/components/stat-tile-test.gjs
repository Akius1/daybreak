import { module, test } from 'qunit';
import { setupRenderingTest } from 'daybreak/tests/helpers';
import { render } from '@ember/test-helpers';
import StatTile from 'daybreak/components/stat-tile';

module('Integration | Component | stat-tile', function (hooks) {
  setupRenderingTest(hooks);

  test('renders label, value, and a toned delta', async function (assert) {
    await render(
      <template>
        <StatTile
          @label="Average position"
          @value="11.4"
          @deltaText="▲ 1.8"
          @tone="good"
        />
      </template>,
    );

    assert.dom('.stat-tile__label').hasText('Average position');
    assert.dom('.stat-tile__value').hasText('11.4');
    assert.dom('.delta').hasText('▲ 1.8');
    assert.dom('.delta').hasClass('delta--good');
  });

  test('renders a sparkline only when a trend is provided', async function (assert) {
    await render(
      <template><StatTile @label="Share of voice" @value="23%" /></template>,
    );
    assert.dom('.stat-tile__trend').doesNotExist();

    const trend = [3, 4, 5];
    await render(
      <template>
        <StatTile @label="Share of voice" @value="23%" @trend={{trend}} />
      </template>,
    );
    assert.dom('.stat-tile__trend svg').exists();
  });
});
