# Daybreak

A rank-tracking and AI-visibility dashboard built in **Ember**: what Nightwatch
monitors overnight, you review at daybreak.

**Live demo:** https://daybreak-eight-theta.vercel.app/

## Why this exists

I'm a React/TypeScript engineer applying to [Nightwatch](https://nightwatch.io).
Their front-end role asks for "solid knowledge of Ember.js or exceptional
willingness to learn it." Claiming willingness is cheap, so this repo is the
evidence instead: my first Ember application, built in a few days, in the shape
of the product Nightwatch actually makes: a dark dashboard of keyword
positions, hand-rolled SVG sparklines, an interactive position-history chart,
and per-platform AI citation tracking (ChatGPT, Claude, Gemini, Perplexity).

Everything is rendered with hand-written SVG: no chart library. The data is a
deterministic, seeded fixture set for a fictional specialty coffee brand
(`borealis.coffee`), so the app and its tests always see the same series.

## What it does

- **Dashboard**: four stat tiles (average position, keywords in top 10, share
  of voice, AI citation rate), each with a sparkline and a range-over-range
  delta; plus a sortable keyword table with per-keyword trend sparklines and
  per-platform AI citation dots.
- **Keyword detail**: a position-history line chart with an **inverted y-axis**
  (position 1 at the top, because in rank tracking up should always mean
  better), a crosshair tooltip that snaps to the nearest day, full keyboard
  navigation (arrow keys, Home/End, Escape) with an `aria-live` announcer, and
  an AI-visibility panel with per-platform citation meters.
- **Date ranges**: 7/30/90 days. The range lives in one service; every stat,
  sparkline, chart, and table re-derives from it reactively.

## The React → Ember translation, from someone who just made it

This was the interesting part. The mapping that formed in my head:

| I reached for...          | Ember gave me...                                                                                             |
| ------------------------- | ------------------------------------------------------------------------------------------------------------ |
| `useState`                | `@tracked` fields                                                                                            |
| `useMemo` / derived state | plain native getters (no dependency arrays, autotracking figures it out)                                     |
| Props                     | `@args` (immutable by convention, which I like)                                                              |
| Context / DI containers   | services (`@service rankData`), app-wide reactive state with zero boilerplate                                |
| React Router config       | `Router.map` + route classes with `model()` hooks: routing is the framework's spine, not a library bolted on |
| `useEffect` for DOM work  | modifiers (`ember-modifier`), scoped to the element, no cleanup footguns                                     |
| JSX                       | `<template>` tags in `.gjs` files: imports are real ES modules, strict scope, no magic globals               |
| Testing Library           | `@ember/test-helpers` + `qunit-dom` (`render(<template>...)`, `click()`, semantic assertions)                |

Things that genuinely surprised me:

1. **No dependency arrays anywhere.** Autotracking means a getter chain like
   `rangeDays → keywords → dailySov → sovDelta` just invalidates correctly.
   The entire dashboard re-windows when one `@tracked` property changes, and I
   never wrote a subscription.
2. **Strict-mode templates resolve scope like JavaScript.** I lost an hour to a
   great bug: a module-scope helper named `path` shadowed the SVG `<path>`
   element inside `<template>`, so Glimmer tried to invoke my function as a
   component. Renaming it fixed the whole test suite. Lesson: in `.gjs`,
   templates share the file's lexical scope for real.
3. **Convention over configuration is muscle memory from Angular.** Routes,
   controllers, services resolving by name felt familiar within a day. My
   Angular years mapped over more directly than my React years.
4. **The blueprint is further along than Ember's reputation.** `ember-cli` now
   scaffolds a Vite + Embroider app with `.gjs` components by default (the
   Polaris direction). Fast HMR, real ESM, modern lint setup out of the box.

## Testing

37 tests, unit + rendering (`npm test`):

- **Unit**: chart geometry (coordinate mapping, inverted scales, pointer
  snapping, axis ticks), CTR curve monotonicity, compact number formatting,
  and the `rank-data` service (windowing, delta sign conventions, aggregate
  bounds).
- **Rendering**: sparkline path segment counts and invert behavior, delta
  badge semantics and ARIA labels, stat tiles, table sorting (including
  direction toggling and `aria-sort`), range picker interaction, and the AI
  panel's computed rates.

## Design notes

- Dark-first, matching the product surface this demo speaks to. All colors are
  CSS custom properties from a CVD-validated dark-surface palette.
- The position axis is inverted on purpose: in rank tracking, the convention
  "up and to the right is good" should survive the fact that lower numbers are
  better. Sparklines for position series are inverted the same way, so every
  upward line in the UI means improvement.
- Identity is never color-alone: AI platform dots carry labels and tooltips,
  deltas pair arrows with ARIA text, the chart has a keyboard path and a live
  region, and all values in charts also exist as text in tables and tiles.

## Running it

```sh
npm install
npm start        # dev server on http://localhost:4200
npm test         # build + full qunit suite
npm run lint     # eslint + template-lint + stylelint + prettier
```

**Windows note:** `@embroider/vite` creates directory symlinks while
optimizing deps, which Windows blocks without Developer Mode. This repo
carries a `patch-package` patch that switches it to junctions (applied
automatically on `npm install`). I'm upstreaming the fix.

## Honest scope

This is a learning artifact, not a product. The data is generated, "share of
voice" uses a toy CTR curve, and a real app would fetch through WarpDrive /
Ember Data instead of a fixture-backed service. What it does show: I can pick
up Ember's idioms quickly, care about charts at the SVG level, write tests as
I go, and read the manual before inventing my own conventions.

Built by [Andrew Urom](https://github.com/Akius1) · andrewurom@gmail.com
