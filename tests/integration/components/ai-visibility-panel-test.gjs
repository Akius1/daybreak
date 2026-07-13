import { module, test } from 'qunit';
import { setupRenderingTest } from 'daybreak/tests/helpers';
import { render } from '@ember/test-helpers';
import AiVisibilityPanel from 'daybreak/components/ai-visibility-panel';

const KEYWORD = {
  id: 'demo',
  phrase: 'demo keyword',
  aiCitations: {
    chatgpt: [1, 1, 1, 1], // 100%
    claude: [1, 1, 0, 0], // 50%
    gemini: [0, 0, 0, 0], // 0%
    perplexity: [1, 0, 0, 0], // 25%
  },
};

module('Integration | Component | ai-visibility-panel', function (hooks) {
  setupRenderingTest(hooks);

  test('renders one labelled meter per platform', async function (assert) {
    await render(
      <template><AiVisibilityPanel @keyword={{KEYWORD}} /></template>,
    );

    assert.dom('.ai-panel__row').exists({ count: 4 });
    assert.dom('.ai-meter--chatgpt').exists();
    assert.dom('.ai-meter--claude').hasAria('label', 'Claude citation rate');
  });

  test('computes the citation rate per platform from the day series', async function (assert) {
    await render(
      <template><AiVisibilityPanel @keyword={{KEYWORD}} /></template>,
    );

    const rates = [...this.element.querySelectorAll('.ai-panel__rate')].map(
      (el) => el.textContent.trim(),
    );
    assert.true(rates[0].startsWith('100%'), 'ChatGPT cited every day');
    assert.true(rates[1].startsWith('50%'), 'Claude cited half the days');
    assert.true(rates[2].startsWith('0%'), 'Gemini never cited');
    assert.true(rates[3].startsWith('25%'), 'Perplexity cited one day in four');

    const fill = this.element.querySelector(
      '.ai-meter--chatgpt .ai-meter__fill',
    );
    assert.strictEqual(
      fill.style.width,
      '100%',
      'meter fill width tracks the rate',
    );
  });
});
