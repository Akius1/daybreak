// Pure geometry and formatting helpers for the hand-rolled SVG charts.
// Everything here is a plain function so it can be unit-tested without
// rendering anything.

export function formatCompact(n) {
  if (n >= 1_000_000) {
    return `${trimZero((n / 1_000_000).toFixed(1))}M`;
  }
  if (n >= 1_000) {
    return `${trimZero((n / 1_000).toFixed(1))}K`;
  }
  return String(n);
}

function trimZero(s) {
  return s.endsWith('.0') ? s.slice(0, -2) : s;
}

// Approximate organic CTR by SERP position, used for the share-of-voice
// estimate. Values follow the familiar steep head-heavy curve.
const CTR_TABLE = [0.32, 0.16, 0.1, 0.07, 0.06, 0.05, 0.04, 0.035, 0.03, 0.026];

export function ctrForPosition(position) {
  if (position <= CTR_TABLE.length) {
    return CTR_TABLE[position - 1];
  }
  return 0.02 * Math.exp(-(position - 10) / 12);
}

// Map a series of values onto pixel coordinates inside width x height,
// with optional padding. When `invert` is true, LOWER values render
// HIGHER (rank position 1 belongs at the top of a chart).
export function seriesPoints(values, options = {}) {
  const {
    width = 120,
    height = 32,
    padX = 3,
    padY = 3,
    invert = false,
    domain = null,
  } = options;

  const [d0, d1] = domain ?? [Math.min(...values), Math.max(...values)];
  const span = d1 - d0 || 1;
  const innerW = width - padX * 2;
  const innerH = height - padY * 2;
  const step = values.length > 1 ? innerW / (values.length - 1) : 0;

  return values.map((value, i) => {
    const t = (value - d0) / span;
    const y = invert ? padY + t * innerH : padY + (1 - t) * innerH;
    return { x: padX + i * step, y };
  });
}

export function linePath(points) {
  return points
    .map((p, i) => `${i === 0 ? 'M' : 'L'}${round1(p.x)},${round1(p.y)}`)
    .join(' ');
}

function round1(n) {
  return Math.round(n * 10) / 10;
}

// Snap a pointer x offset to the nearest data index.
export function nearestIndex(offsetX, width, padX, count) {
  if (count < 2) {
    return 0;
  }
  const innerW = width - padX * 2;
  const step = innerW / (count - 1);
  const i = Math.round((offsetX - padX) / step);
  return Math.max(0, Math.min(count - 1, i));
}

// Tick values for an inverted position axis: always include 1, then
// clean steps down to the domain floor.
export function positionTicks(maxPosition) {
  const ticks = [1];
  const step = maxPosition > 20 ? 10 : 5;
  for (let t = step; t <= maxPosition; t += step) {
    ticks.push(t);
  }
  return ticks;
}

// Round a worst-position up to a friendly axis ceiling.
export function positionCeiling(values) {
  const worst = Math.max(...values);
  return Math.max(10, Math.ceil(worst / 5) * 5);
}
