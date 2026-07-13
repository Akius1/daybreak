import { modifier } from 'ember-modifier';
import { PLATFORMS } from 'daybreak/data/fixtures';

function rate(keyword, platformId) {
  const series = keyword.aiCitations[platformId];
  return series.reduce((a, b) => a + b, 0) / series.length;
}

function percentText(keyword, platformId) {
  return `${Math.round(rate(keyword, platformId) * 100)}%`;
}

function citedDays(keyword, platformId) {
  return keyword.aiCitations[platformId].reduce((a, b) => a + b, 0);
}

function totalDays(keyword, platformId) {
  return keyword.aiCitations[platformId].length;
}

const meterWidth = modifier((el, [keyword, platformId]) => {
  el.style.width = `${Math.max(1, Math.round(rate(keyword, platformId) * 100))}%`;
});

<template>
  <div class="ai-panel">
    {{#each PLATFORMS as |platform|}}
      <div class="ai-panel__row">
        <span class="ai-panel__platform">
          <span
            class="ai-dot is-active-{{platform.id}}"
            aria-hidden="true"
          ></span>
          {{platform.label}}
        </span>
        <div
          class="ai-meter ai-meter--{{platform.id}}"
          role="meter"
          aria-valuemin="0"
          aria-valuemax="100"
          aria-valuenow={{percentText @keyword platform.id}}
          aria-label="{{platform.label}} citation rate"
        >
          <div class="ai-meter__fill" {{meterWidth @keyword platform.id}}></div>
        </div>
        <span class="ai-panel__rate">
          {{percentText @keyword platform.id}}
          <span class="ai-panel__days">
            {{citedDays @keyword platform.id}}/{{totalDays
              @keyword
              platform.id
            }}
            days
          </span>
        </span>
      </div>
    {{/each}}
  </div>
</template>
