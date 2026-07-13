import Component from '@glimmer/component';
import { service } from '@ember/service';
import RangePicker from 'daybreak/components/range-picker';
import StatTile from 'daybreak/components/stat-tile';
import KeywordTable from 'daybreak/components/keyword-table';

function tone(delta) {
  if (delta > 0.05) {
    return 'good';
  }
  if (delta < -0.05) {
    return 'bad';
  }
  return 'flat';
}

function deltaText(delta, formatted) {
  if (delta > 0.05) {
    return `▲ ${formatted}`;
  }
  if (delta < -0.05) {
    return `▼ ${formatted}`;
  }
  return '±0';
}

export default class Dashboard extends Component {
  @service rankData;

  get avgPositionValue() {
    return this.rankData.avgPosition.toFixed(1);
  }

  get avgPositionDeltaText() {
    return deltaText(
      this.rankData.avgPositionDelta,
      Math.abs(this.rankData.avgPositionDelta).toFixed(1),
    );
  }

  get avgPositionTone() {
    return tone(this.rankData.avgPositionDelta);
  }

  get top10Value() {
    return `${this.rankData.top10Count} of ${this.rankData.keywords.length}`;
  }

  get top10DeltaText() {
    return deltaText(
      this.rankData.top10Delta,
      String(Math.abs(this.rankData.top10Delta)),
    );
  }

  get top10Tone() {
    return tone(this.rankData.top10Delta);
  }

  get sovValue() {
    return `${this.rankData.sov.toFixed(1)}%`;
  }

  get sovDeltaText() {
    return deltaText(
      this.rankData.sovDelta,
      `${Math.abs(this.rankData.sovDelta).toFixed(1)} pts`,
    );
  }

  get sovTone() {
    return tone(this.rankData.sovDelta);
  }

  get aiRateValue() {
    return `${Math.round(this.rankData.aiRate)}%`;
  }

  get aiRateDeltaText() {
    return deltaText(
      this.rankData.aiRateDelta,
      `${Math.abs(this.rankData.aiRateDelta).toFixed(1)} pts`,
    );
  }

  get aiRateTone() {
    return tone(this.rankData.aiRateDelta);
  }

  <template>
    <div class="toolbar">
      <h1 class="toolbar__title">Dashboard</h1>
      <RangePicker
        @selected={{this.rankData.rangeDays}}
        @onSelect={{this.rankData.setRange}}
      />
    </div>

    <div class="tile-grid">
      <StatTile
        @label="Average position"
        @value={{this.avgPositionValue}}
        @deltaText={{this.avgPositionDeltaText}}
        @tone={{this.avgPositionTone}}
        @trend={{this.rankData.dailyAvgPositions}}
        @invert={{true}}
      />
      <StatTile
        @label="Keywords in top 10"
        @value={{this.top10Value}}
        @deltaText={{this.top10DeltaText}}
        @tone={{this.top10Tone}}
        @trend={{this.rankData.dailyTop10Counts}}
      />
      <StatTile
        @label="Share of voice"
        @value={{this.sovValue}}
        @deltaText={{this.sovDeltaText}}
        @tone={{this.sovTone}}
        @trend={{this.rankData.dailySov}}
      />
      <StatTile
        @label="AI citation rate"
        @value={{this.aiRateValue}}
        @deltaText={{this.aiRateDeltaText}}
        @tone={{this.aiRateTone}}
        @trend={{this.rankData.dailyAiRate}}
      />
    </div>

    <div class="card">
      <h2 class="card__title">Keywords</h2>
      <p class="card__subtitle">
        {{this.rankData.keywords.length}}
        tracked keywords on Google · last
        {{this.rankData.rangeDays}}
        days · deltas compare the range start to today
      </p>
      <KeywordTable @keywords={{this.rankData.keywords}} />
    </div>
  </template>
}
