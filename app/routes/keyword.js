import Route from '@ember/routing/route';
import { service } from '@ember/service';

export default class KeywordRoute extends Route {
  @service rankData;
  @service router;

  model(params) {
    const keyword = this.rankData.find(params.keyword_id);
    if (!keyword) {
      this.router.transitionTo('index');
      return null;
    }
    // Return the id, not the snapshot: components re-derive the keyword
    // from the service so the detail view stays live when the range changes.
    return params.keyword_id;
  }
}
