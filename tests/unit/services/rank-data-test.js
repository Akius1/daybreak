import { module, test } from 'qunit';
import { setupTest } from 'daybreak/tests/helpers';
import { KEYWORDS, PLATFORMS } from 'daybreak/data/fixtures';

module('Unit | Service | rank-data', function (hooks) {
  setupTest(hooks);

  hooks.beforeEach(function () {
    this.service = this.owner.lookup('service:rank-data');
  });

  test('exposes every fixture keyword windowed to the default 30-day range', function (assert) {
    assert.strictEqual(this.service.rangeDays, 30, 'default range is 30 days');
    assert.strictEqual(this.service.keywords.length, KEYWORDS.length);
    for (const kw of this.service.keywords) {
      assert.strictEqual(kw.positions.length, 30, `${kw.id} is sliced to 30`);
    }
  });

  test('setRange re-windows every keyword series, including AI citations', function (assert) {
    this.service.setRange(7);
    const kw = this.service.keywords[0];
    assert.strictEqual(kw.positions.length, 7);
    for (const platform of PLATFORMS) {
      assert.strictEqual(kw.aiCitations[platform.id].length, 7);
    }
  });

  test('delta is start minus current, so positive means the keyword improved', function (assert) {
    for (const kw of this.service.keywords) {
      assert.strictEqual(
        kw.delta,
        kw.positions[0] - kw.positions.at(-1),
        `${kw.id} delta matches its series`,
      );
    }
  });

  test('best is the minimum position in the window', function (assert) {
    const kw = this.service.keywords[0];
    assert.strictEqual(kw.best, Math.min(...kw.positions));
  });

  test('top10 count matches a manual count of current positions', function (assert) {
    const manual = this.service.keywords.filter(
      (kw) => kw.current <= 10,
    ).length;
    assert.strictEqual(this.service.top10Count, manual);
  });

  test('daily aggregate series span the selected range', function (assert) {
    this.service.setRange(90);
    assert.strictEqual(this.service.dailyAvgPositions.length, 90);
    assert.strictEqual(this.service.dailySov.length, 90);
    assert.strictEqual(this.service.dailyAiRate.length, 90);
  });

  test('average position and share of voice stay within their meaningful bounds', function (assert) {
    assert.true(this.service.avgPosition >= 1);
    assert.true(this.service.avgPosition <= 40);
    assert.true(this.service.sov > 0);
    assert.true(this.service.sov <= 100);
    assert.true(this.service.aiRate >= 0);
    assert.true(this.service.aiRate <= 100);
  });

  test('find returns a keyword view model by id, and null for unknown ids', function (assert) {
    const first = this.service.keywords[0];
    assert.strictEqual(this.service.find(first.id).phrase, first.phrase);
    assert.strictEqual(this.service.find('not-a-keyword'), null);
  });
});
