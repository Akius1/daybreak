import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import { modifier } from 'ember-modifier';
import {
  seriesPoints,
  linePath,
  nearestIndex,
  positionTicks,
  positionCeiling,
} from 'daybreak/utils/chart';
import { PLATFORMS } from 'daybreak/data/fixtures';

const W = 720;
const H = 260;
const PAD_X = 44;
const PAD_Y = 18;

const DATE_FORMAT = new Intl.DateTimeFormat('en', {
  month: 'short',
  day: 'numeric',
});

// Position the HTML tooltip over the hovered SVG point. Coordinates are
// in viewBox units; percentages keep it aligned at any rendered size.
const placeTooltip = modifier((el, [x, y]) => {
  el.style.left = `${(x / W) * 100}%`;
  const flip = y < 90;
  el.style.top = `${(y / H) * 100}%`;
  el.style.transform = flip
    ? 'translate(-50%, 18px)'
    : 'translate(-50%, calc(-100% - 14px))';
});

export default class PositionChart extends Component {
  @tracked hoverIndex = null;

  get positions() {
    return this.args.keyword.positions;
  }

  get ceiling() {
    return positionCeiling(this.positions);
  }

  get points() {
    return seriesPoints(this.positions, {
      width: W,
      height: H,
      padX: PAD_X,
      padY: PAD_Y,
      invert: true,
      domain: [1, this.ceiling],
    });
  }

  get path() {
    return linePath(this.points);
  }

  get endPoint() {
    return this.points.at(-1);
  }

  get ticks() {
    const innerH = H - PAD_Y * 2;
    return positionTicks(this.ceiling).map((value) => ({
      value,
      y: PAD_Y + ((value - 1) / (this.ceiling - 1)) * innerH,
    }));
  }

  get dateLabels() {
    const n = this.positions.length;
    const idxs = [0, Math.floor((n - 1) / 2), n - 1];
    return idxs.map((i) => ({
      text: this.dateFor(i),
      x: this.points[i].x,
      anchor: i === 0 ? 'start' : i === n - 1 ? 'end' : 'middle',
    }));
  }

  dateFor(index) {
    const daysAgo = this.positions.length - 1 - index;
    const d = new Date();
    d.setDate(d.getDate() - daysAgo);
    return DATE_FORMAT.format(d);
  }

  get hover() {
    const i = this.hoverIndex;
    if (i === null) {
      return null;
    }
    const point = this.points[i];
    const cited = PLATFORMS.filter(
      (p) => this.args.keyword.aiCitations[p.id][i] === 1,
    ).map((p) => p.label);
    return {
      index: i,
      x: point.x,
      y: point.y,
      position: this.positions[i],
      date: this.dateFor(i),
      citedLabels: cited.length ? cited.join(', ') : null,
    };
  }

  get announcement() {
    const h = this.hover;
    if (!h) {
      return '';
    }
    return `${h.date}: position ${h.position}`;
  }

  get axisLabelY() {
    return H - 2;
  }

  get crosshairY1() {
    return PAD_Y;
  }

  get crosshairY2() {
    return H - PAD_Y;
  }

  onMove = (event) => {
    const rect = event.currentTarget.getBoundingClientRect();
    const x = ((event.clientX - rect.left) / rect.width) * W;
    this.hoverIndex = nearestIndex(x, W, PAD_X, this.positions.length);
  };

  onLeave = () => {
    this.hoverIndex = null;
  };

  onKey = (event) => {
    const last = this.positions.length - 1;
    const current = this.hoverIndex ?? last;
    switch (event.key) {
      case 'ArrowLeft':
        this.hoverIndex = Math.max(0, current - 1);
        break;
      case 'ArrowRight':
        this.hoverIndex = Math.min(last, current + 1);
        break;
      case 'Home':
        this.hoverIndex = 0;
        break;
      case 'End':
        this.hoverIndex = last;
        break;
      case 'Escape':
        this.hoverIndex = null;
        return;
      default:
        return;
    }
    event.preventDefault();
  };

  <template>
    <div class="position-chart">
      {{! template-lint-disable no-invalid-interactive }}
      <svg
        viewBox="0 0 720 260"
        role="img"
        aria-label="Position history for {{@keyword.phrase}}. Position 1 is at the top. Use arrow keys to step through days."
        tabindex="0"
        {{on "pointermove" this.onMove}}
        {{on "pointerleave" this.onLeave}}
        {{on "keydown" this.onKey}}
        {{on "blur" this.onLeave}}
      >
        {{#each this.ticks as |tick|}}
          <line
            x1="44"
            x2="720"
            y1={{tick.y}}
            y2={{tick.y}}
            stroke="var(--grid)"
            stroke-width="1"
          />
          <text
            x="34"
            y={{tick.y}}
            dy="4"
            text-anchor="end"
            fill="var(--ink-muted)"
            font-size="11"
          >{{tick.value}}</text>
        {{/each}}

        {{#each this.dateLabels as |label|}}
          <text
            x={{label.x}}
            y={{this.axisLabelY}}
            text-anchor={{label.anchor}}
            fill="var(--ink-muted)"
            font-size="11"
          >{{label.text}}</text>
        {{/each}}

        {{#if this.hover}}
          <line
            x1={{this.hover.x}}
            x2={{this.hover.x}}
            y1={{this.crosshairY1}}
            y2={{this.crosshairY2}}
            stroke="var(--ink-muted)"
            stroke-width="1"
            opacity="0.55"
          />
        {{/if}}

        <path
          d={{this.path}}
          fill="none"
          stroke="var(--series-1)"
          stroke-width="2"
          stroke-linecap="round"
          stroke-linejoin="round"
        />

        <circle
          cx={{this.endPoint.x}}
          cy={{this.endPoint.y}}
          r="4"
          fill="var(--series-1)"
          stroke="var(--surface)"
          stroke-width="2"
        />
        <text
          x={{this.endPoint.x}}
          y={{this.endPoint.y}}
          dx="10"
          dy="4"
          fill="var(--ink)"
          font-size="12"
          font-weight="600"
        >#{{@keyword.current}}</text>

        {{#if this.hover}}
          <circle
            cx={{this.hover.x}}
            cy={{this.hover.y}}
            r="4.5"
            fill="var(--series-1)"
            stroke="var(--surface)"
            stroke-width="2"
          />
        {{/if}}
      </svg>

      {{#if this.hover}}
        <div class="chart-tooltip" {{placeTooltip this.hover.x this.hover.y}}>
          <div class="chart-tooltip__value">Position
            {{this.hover.position}}</div>
          <div class="chart-tooltip__date">{{this.hover.date}}</div>
          <div class="chart-tooltip__ai">
            {{#if this.hover.citedLabels}}
              AI:
              {{this.hover.citedLabels}}
            {{else}}
              No AI citations
            {{/if}}
          </div>
        </div>
      {{/if}}

      <span
        class="visually-hidden"
        aria-live="polite"
      >{{this.announcement}}</span>
      <p class="chart-hint">
        Hover or focus the chart and use arrow keys to step through days.
      </p>
    </div>
  </template>
}
