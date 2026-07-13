import { module, test } from 'qunit';
import { setupRenderingTest } from 'daybreak/tests/helpers';
import { render, click } from '@ember/test-helpers';
import RangePicker from 'daybreak/components/range-picker';

module('Integration | Component | range-picker', function (hooks) {
  setupRenderingTest(hooks);

  test('marks the selected range and reports selections', async function (assert) {
    let selected = 30;
    const onSelect = (days) => {
      selected = days;
      assert.step(`selected ${days}`);
    };

    await render(
      <template>
        <RangePicker @selected={{30}} @onSelect={{onSelect}} />
      </template>,
    );

    assert.dom('button[aria-pressed="true"]').hasText('30d');
    assert.dom('button[aria-pressed="false"]').exists({ count: 2 });

    await click('.range-picker button:first-child');
    assert.verifySteps(['selected 7']);
    assert.strictEqual(selected, 7);
  });
});
