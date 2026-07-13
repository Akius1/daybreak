import Component from '@glimmer/component';
import { service } from '@ember/service';

export default class SiteDomainBadge extends Component {
  @service rankData;

  <template>
    <span class="site-header__domain">
      <span class="site-header__dot"></span>
      {{this.rankData.domain}}
    </span>
  </template>
}
