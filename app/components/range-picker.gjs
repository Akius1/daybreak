import { on } from '@ember/modifier';
import { fn } from '@ember/helper';

const RANGES = [7, 30, 90];

function pressed(days, selected) {
  return days === selected ? 'true' : 'false';
}

<template>
  <div class="range-picker" role="group" aria-label="Date range">
    {{#each RANGES as |days|}}
      <button
        type="button"
        class="range-picker__option"
        aria-pressed={{pressed days @selected}}
        {{on "click" (fn @onSelect days)}}
      >
        {{days}}d
      </button>
    {{/each}}
  </div>
</template>
