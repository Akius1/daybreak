import { seriesPoints, linePath } from 'daybreak/utils/chart';

// Hand-rolled SVG sparkline. For rank positions pass @invert={{true}} so
// improvement (a lower position number) always draws upward.

const width = 120;
const height = 32;

// Named carefully: a module-scope binding called `path` would shadow the
// <path> element in the strict-mode template below.
function pathFor(values, invert) {
  return linePath(seriesPoints(values, { width, height, invert }));
}

function endX(values, invert) {
  return seriesPoints(values, { width, height, invert }).at(-1).x;
}

function endY(values, invert) {
  return seriesPoints(values, { width, height, invert }).at(-1).y;
}

<template>
  <svg
    width="120"
    height="32"
    viewBox="0 0 120 32"
    aria-hidden="true"
    class="sparkline"
    ...attributes
  >
    <path
      d={{pathFor @values @invert}}
      fill="none"
      stroke="var(--series-1)"
      stroke-width="2"
      stroke-linecap="round"
      stroke-linejoin="round"
    />
    <circle
      cx={{endX @values @invert}}
      cy={{endY @values @invert}}
      r="3.5"
      fill="var(--series-1)"
      stroke="var(--surface)"
      stroke-width="2"
    />
  </svg>
</template>
