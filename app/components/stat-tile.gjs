import Sparkline from 'daybreak/components/sparkline';

<template>
  <div class="stat-tile">
    <span class="stat-tile__label">{{@label}}</span>
    <div class="stat-tile__row">
      <span class="stat-tile__value">{{@value}}</span>
      {{#if @deltaText}}
        <span class="delta delta--{{@tone}}">{{@deltaText}}</span>
      {{/if}}
    </div>
    {{#if @trend}}
      <div class="stat-tile__trend">
        <Sparkline @values={{@trend}} @invert={{@invert}} />
      </div>
    {{/if}}
  </div>
</template>
