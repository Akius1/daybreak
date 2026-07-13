import { module, test } from 'qunit';
import {
  formatCompact,
  ctrForPosition,
  seriesPoints,
  linePath,
  nearestIndex,
  positionTicks,
  positionCeiling,
} from 'daybreak/utils/chart';

module('Unit | Utility | chart', function () {
  module('formatCompact', function () {
    test('formats plain, thousand, and million values', function (assert) {
      assert.strictEqual(formatCompact(950), '950');
      assert.strictEqual(formatCompact(12900), '12.9K');
      assert.strictEqual(formatCompact(22000), '22K');
      assert.strictEqual(formatCompact(4200000), '4.2M');
    });
  });

  module('ctrForPosition', function () {
    test('is monotonically non-increasing over the first 30 positions', function (assert) {
      for (let p = 1; p < 30; p++) {
        assert.true(
          ctrForPosition(p) >= ctrForPosition(p + 1),
          `ctr(${p}) >= ctr(${p + 1})`,
        );
      }
    });

    test('position 1 captures the most clicks', function (assert) {
      assert.strictEqual(ctrForPosition(1), 0.32);
    });
  });

  module('seriesPoints', function () {
    test('produces one point per value across the padded width', function (assert) {
      const pts = seriesPoints([1, 2, 3, 4], {
        width: 100,
        height: 40,
        padX: 10,
        padY: 5,
      });
      assert.strictEqual(pts.length, 4);
      assert.strictEqual(pts[0].x, 10);
      assert.strictEqual(pts.at(-1).x, 90);
    });

    test('without invert, higher values render higher (smaller y)', function (assert) {
      const [low, high] = seriesPoints([1, 10], { width: 100, height: 40 });
      assert.true(high.y < low.y);
    });

    test('with invert, lower values render higher — rank position 1 belongs at the top', function (assert) {
      const [worse, better] = seriesPoints([10, 1], {
        width: 100,
        height: 40,
        invert: true,
      });
      assert.true(better.y < worse.y, 'position 1 is above position 10');
    });
  });

  module('linePath', function () {
    test('builds an SVG path with one segment per following point', function (assert) {
      const d = linePath(seriesPoints([3, 1, 2], { width: 100, height: 40 }));
      assert.true(d.startsWith('M'));
      assert.strictEqual(d.match(/L/g).length, 2);
    });
  });

  module('nearestIndex', function () {
    test('snaps pointer offsets to the nearest data index and clamps at both ends', function (assert) {
      // 5 points across width 100 with padX 10 → step 20, points at 10,30,50,70,90
      assert.strictEqual(nearestIndex(10, 100, 10, 5), 0);
      assert.strictEqual(nearestIndex(41, 100, 10, 5), 2);
      assert.strictEqual(nearestIndex(-50, 100, 10, 5), 0);
      assert.strictEqual(nearestIndex(500, 100, 10, 5), 4);
    });
  });

  module('position axis helpers', function () {
    test('ticks always include position 1 and use clean steps', function (assert) {
      assert.deepEqual(positionTicks(15), [1, 5, 10, 15]);
      assert.deepEqual(positionTicks(40), [1, 10, 20, 30, 40]);
    });

    test('ceiling rounds the worst position up to a friendly bound', function (assert) {
      assert.strictEqual(positionCeiling([2, 3, 4]), 10);
      assert.strictEqual(positionCeiling([12, 3, 4]), 15);
      assert.strictEqual(positionCeiling([31]), 35);
    });
  });
});
