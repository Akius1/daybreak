import Component from '@glimmer/component';
import { service } from '@ember/service';
import { pageTitle } from 'ember-page-title';
import { LinkTo } from '@ember/routing';
import RangePicker from 'daybreak/components/range-picker';
import PositionChart from 'daybreak/components/position-chart';
import PositionDelta from 'daybreak/components/position-delta';
import AiVisibilityPanel from 'daybreak/components/ai-visibility-panel';
import { formatCompact } from 'daybreak/utils/chart';

export default class KeywordDetail extends Component {
  @service rankData;

  get keyword() {
    return this.rankData.find(this.args.keywordId);
  }

  get volumeText() {
    return `${formatCompact(this.keyword.volume)}/mo`;
  }

  <template>
    {{pageTitle this.keyword.phrase}}

    <LinkTo @route="index" class="back-link">&larr; Back to dashboard</LinkTo>

    <div class="toolbar">
      <div class="detail-header">
        <h1>{{this.keyword.phrase}}</h1>
        <PositionDelta @delta={{this.keyword.delta}} />
      </div>
      <RangePicker
        @selected={{this.rankData.rangeDays}}
        @onSelect={{this.rankData.setRange}}
      />
    </div>

    <div class="detail-meta">
      <span>Page
        <strong>{{this.rankData.domain}}{{this.keyword.url}}</strong></span>
      <span>Current <strong>#{{this.keyword.current}}</strong></span>
      <span>Best in range <strong>#{{this.keyword.best}}</strong></span>
      <span>Search volume <strong>{{this.volumeText}}</strong></span>
    </div>

    <div class="card">
      <h2 class="card__title">Position history</h2>
      <p class="card__subtitle">
        Google · last
        {{this.rankData.rangeDays}}
        days · the axis is inverted because position 1 is the goal, so up always
        means better
      </p>
      <PositionChart @keyword={{this.keyword}} />
    </div>

    <div class="card">
      <h2 class="card__title">AI visibility</h2>
      <p class="card__subtitle">
        Share of the last
        {{this.rankData.rangeDays}}
        days this page was cited for the query across AI assistants
      </p>
      <AiVisibilityPanel @keyword={{this.keyword}} />
    </div>
  </template>
}
