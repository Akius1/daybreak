import Service from '@ember/service';
import { tracked } from '@glimmer/tracking';
import { KEYWORDS, DOMAIN, PLATFORMS, DAYS } from 'daybreak/data/fixtures';
import { ctrForPosition } from 'daybreak/utils/chart';

// Single source of truth for the dashboard. Components read derived
// state through native getters; changing `rangeDays` invalidates every
// getter below via autotracking, so the whole UI re-renders against the
// selected window with no manual subscriptions.
export default class RankDataService extends Service {
  domain = DOMAIN;
  platforms = PLATFORMS;
  maxDays = DAYS;

  @tracked rangeDays = 30;

  setRange = (days) => {
    this.rangeDays = Math.min(days, this.maxDays);
  };

  get keywords() {
    const n = this.rangeDays;
    return KEYWORDS.map((kw) => {
      const positions = kw.positions.slice(-n);
      const aiCitations = {};
      let cited = 0;
      let possible = 0;
      for (const platform of this.platforms) {
        const series = kw.aiCitations[platform.id].slice(-n);
        aiCitations[platform.id] = series;
        cited += series.reduce((a, b) => a + b, 0);
        possible += series.length;
      }
      const current = positions.at(-1);
      const start = positions[0];
      return {
        id: kw.id,
        phrase: kw.phrase,
        url: kw.url,
        volume: kw.volume,
        positions,
        current,
        start,
        delta: start - current, // positive = moved toward position 1
        best: Math.min(...positions),
        aiCitations,
        aiRate: possible ? cited / possible : 0,
      };
    });
  }

  find(id) {
    return this.keywords.find((kw) => kw.id === id) ?? null;
  }

  // --- daily aggregate series (one value per day in range) ---

  get dailyAvgPositions() {
    return this.#daily((kw, day) => kw.positions[day]).map(
      (sum) => sum / this.keywords.length,
    );
  }

  get dailyTop10Counts() {
    return this.#daily((kw, day) => (kw.positions[day] <= 10 ? 1 : 0));
  }

  // Share of voice: estimated clicks captured vs the clicks a #1 ranking
  // on every keyword would capture, weighted by search volume.
  get dailySov() {
    const ceiling = this.keywords.reduce(
      (a, kw) => a + kw.volume * ctrForPosition(1),
      0,
    );
    return this.#daily(
      (kw, day) => kw.volume * ctrForPosition(kw.positions[day]),
    ).map((sum) => (sum / ceiling) * 100);
  }

  get dailyAiRate() {
    const platformCount = this.platforms.length;
    return this.#daily((kw, day) =>
      this.platforms.reduce((a, p) => a + kw.aiCitations[p.id][day], 0),
    ).map((sum) => (sum / (this.keywords.length * platformCount)) * 100);
  }

  // --- headline stats (current value + change across the range) ---

  get avgPosition() {
    return this.dailyAvgPositions.at(-1);
  }

  get avgPositionDelta() {
    // positive = improved (average moved toward 1)
    return this.dailyAvgPositions[0] - this.avgPosition;
  }

  get top10Count() {
    return this.dailyTop10Counts.at(-1);
  }

  get top10Delta() {
    return this.top10Count - this.dailyTop10Counts[0];
  }

  get sov() {
    return this.dailySov.at(-1);
  }

  get sovDelta() {
    return this.sov - this.dailySov[0];
  }

  get aiRate() {
    return this.dailyAiRate.at(-1);
  }

  get aiRateDelta() {
    return this.aiRate - this.dailyAiRate[0];
  }

  #daily(perKeyword) {
    const days = this.rangeDays;
    const out = [];
    for (let day = 0; day < days; day++) {
      let sum = 0;
      for (const kw of this.keywords) {
        sum += perKeyword(kw, day);
      }
      out.push(sum);
    }
    return out;
  }
}
