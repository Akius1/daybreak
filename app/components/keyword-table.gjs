import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import { LinkTo } from '@ember/routing';
import Sparkline from 'daybreak/components/sparkline';
import PositionDelta from 'daybreak/components/position-delta';
import { formatCompact } from 'daybreak/utils/chart';
import { PLATFORMS } from 'daybreak/data/fixtures';

// A keyword counts as "visible" on a platform when it was cited on at
// least ~1 in 6 of the days in range.
const ACTIVE_THRESHOLD = 0.15;

function platformRate(keyword, platformId) {
  const series = keyword.aiCitations[platformId];
  return series.reduce((a, b) => a + b, 0) / series.length;
}

function dotClass(keyword, platformId) {
  return platformRate(keyword, platformId) >= ACTIVE_THRESHOLD
    ? `ai-dot is-active-${platformId}`
    : 'ai-dot';
}

function dotTitle(keyword, platform) {
  const pct = Math.round(platformRate(keyword, platform.id) * 100);
  return `${platform.label}: cited ${pct}% of days`;
}

function percent(rate) {
  return `${Math.round(rate * 100)}%`;
}

function volume(n) {
  return formatCompact(n);
}

// Default direction per column: what a reader most likely wants first.
const DEFAULT_DIR = {
  phrase: 'asc',
  current: 'asc',
  delta: 'desc',
  best: 'asc',
  volume: 'desc',
  aiRate: 'desc',
};

export default class KeywordTable extends Component {
  @tracked sortKey = 'volume';
  @tracked sortDir = 'desc';

  sortBy = (key) => {
    if (this.sortKey === key) {
      this.sortDir = this.sortDir === 'asc' ? 'desc' : 'asc';
    } else {
      this.sortKey = key;
      this.sortDir = DEFAULT_DIR[key];
    }
  };

  ariaSort = (key) => {
    if (this.sortKey !== key) {
      return 'none';
    }
    return this.sortDir === 'asc' ? 'ascending' : 'descending';
  };

  get rows() {
    const { sortKey, sortDir } = this;
    const sign = sortDir === 'asc' ? 1 : -1;
    return [...this.args.keywords].sort((a, b) => {
      const av = a[sortKey];
      const bv = b[sortKey];
      if (typeof av === 'string') {
        return sign * av.localeCompare(bv);
      }
      return sign * (av - bv);
    });
  }

  <template>
    <table class="keyword-table">
      <thead>
        <tr>
          <th aria-sort={{this.ariaSort "phrase"}} scope="col">
            <button
              type="button"
              class="keyword-table__sort"
              {{on "click" (fn this.sortBy "phrase")}}
            >Keyword</button>
          </th>
          <th
            aria-sort={{this.ariaSort "current"}}
            scope="col"
            class="is-numeric"
          >
            <button
              type="button"
              class="keyword-table__sort"
              {{on "click" (fn this.sortBy "current")}}
            >Position</button>
          </th>
          <th
            aria-sort={{this.ariaSort "delta"}}
            scope="col"
            class="is-numeric"
          >
            <button
              type="button"
              class="keyword-table__sort"
              {{on "click" (fn this.sortBy "delta")}}
            >Change</button>
          </th>
          <th scope="col">Trend</th>
          <th
            aria-sort={{this.ariaSort "best"}}
            scope="col"
            class="is-numeric keyword-table__hide-sm"
          >
            <button
              type="button"
              class="keyword-table__sort"
              {{on "click" (fn this.sortBy "best")}}
            >Best</button>
          </th>
          <th
            aria-sort={{this.ariaSort "volume"}}
            scope="col"
            class="is-numeric keyword-table__hide-sm"
          >
            <button
              type="button"
              class="keyword-table__sort"
              {{on "click" (fn this.sortBy "volume")}}
            >Volume</button>
          </th>
          <th
            aria-sort={{this.ariaSort "aiRate"}}
            scope="col"
            class="is-numeric"
          >
            <button
              type="button"
              class="keyword-table__sort"
              {{on "click" (fn this.sortBy "aiRate")}}
            >AI citations</button>
          </th>
        </tr>
      </thead>
      <tbody>
        {{#each this.rows key="id" as |row|}}
          <tr data-keyword-id={{row.id}}>
            <td>
              <LinkTo
                @route="keyword"
                @model={{row.id}}
                class="keyword-table__phrase"
              >{{row.phrase}}</LinkTo>
              <div class="keyword-table__url">{{row.url}}</div>
            </td>
            <td class="is-numeric">
              <span class="keyword-table__position">{{row.current}}</span>
            </td>
            <td class="is-numeric">
              <PositionDelta @delta={{row.delta}} />
            </td>
            <td>
              <Sparkline @values={{row.positions}} @invert={{true}} />
            </td>
            <td class="is-numeric keyword-table__hide-sm">{{row.best}}</td>
            <td class="is-numeric keyword-table__hide-sm">{{volume
                row.volume
              }}</td>
            <td class="is-numeric">
              <span class="ai-dots">
                {{#each PLATFORMS as |platform|}}
                  <span
                    class={{dotClass row platform.id}}
                    title={{dotTitle row platform}}
                    aria-label={{dotTitle row platform}}
                    role="img"
                  ></span>
                {{/each}}
              </span>
              {{percent row.aiRate}}
            </td>
          </tr>
        {{/each}}
      </tbody>
    </table>
  </template>
}
