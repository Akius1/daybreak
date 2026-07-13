import Component from '@glimmer/component';

// Rank-position change badge. The delta convention is
// `start - current`, so a POSITIVE delta means the keyword moved toward
// position 1 — an improvement — and renders green with an up arrow.
export default class PositionDelta extends Component {
  get tone() {
    if (this.args.delta > 0) {
      return 'good';
    }
    if (this.args.delta < 0) {
      return 'bad';
    }
    return 'flat';
  }

  get arrow() {
    if (this.args.delta > 0) {
      return '▲';
    }
    if (this.args.delta < 0) {
      return '▼';
    }
    return '';
  }

  get magnitude() {
    return Math.abs(this.args.delta);
  }

  get label() {
    if (this.args.delta > 0) {
      return `Improved ${this.magnitude} positions`;
    }
    if (this.args.delta < 0) {
      return `Dropped ${this.magnitude} positions`;
    }
    return 'Unchanged';
  }

  <template>
    <span
      class="delta delta--{{this.tone}}"
      aria-label={{this.label}}
      title={{this.label}}
    >
      {{#if this.arrow}}
        {{this.arrow}}
        {{this.magnitude}}
      {{else}}
        &ndash;
      {{/if}}
    </span>
  </template>
}
