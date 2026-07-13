import { module, test } from 'qunit';
import { setupTest } from 'daybreak/tests/helpers';

module('Unit | Route | keyword', function (hooks) {
  setupTest(hooks);

  test('it exists', function (assert) {
    let route = this.owner.lookup('route:keyword');
    assert.ok(route);
  });
});
