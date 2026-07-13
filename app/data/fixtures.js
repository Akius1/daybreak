// Deterministic demo dataset for borealis.coffee, a fictional specialty
// coffee brand tracked in Daybreak. Series are generated once at module
// load from fixed seeds so the app and its tests always see the same data.

export const DOMAIN = 'borealis.coffee';
export const DAYS = 90;

export const PLATFORMS = [
  { id: 'chatgpt', label: 'ChatGPT' },
  { id: 'claude', label: 'Claude' },
  { id: 'gemini', label: 'Gemini' },
  { id: 'perplexity', label: 'Perplexity' },
];

const WORST_POSITION = 40;

function mulberry32(seed) {
  let a = seed >>> 0;
  return function () {
    a |= 0;
    a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function walkPositions(seed, start, drift, volatility) {
  const rand = mulberry32(seed);
  let pos = start;
  const out = [];
  for (let day = 0; day < DAYS; day++) {
    pos += drift + (rand() - 0.5) * 2 * volatility;
    pos = Math.min(WORST_POSITION, Math.max(1, pos));
    out.push(Math.round(pos));
  }
  return out;
}

// A keyword gets cited by an assistant more often when it ranks well;
// each platform weights organic rank differently.
function citationSeries(seed, positions, affinity) {
  const rand = mulberry32(seed);
  return positions.map((pos) => {
    const p = Math.max(0.02, 0.9 - pos / 25) * affinity;
    return rand() < p ? 1 : 0;
  });
}

const SPECS = [
  {
    id: 'specialty-coffee-beans',
    phrase: 'specialty coffee beans',
    url: '/shop/beans',
    volume: 22000,
    seed: 11,
    start: 14,
    drift: -0.09,
    vol: 1.6,
    affinity: { chatgpt: 0.9, claude: 0.8, gemini: 0.6, perplexity: 1.0 },
  },
  {
    id: 'single-origin-coffee',
    phrase: 'single origin coffee',
    url: '/shop/single-origin',
    volume: 18000,
    seed: 23,
    start: 9,
    drift: -0.04,
    vol: 1.2,
    affinity: { chatgpt: 0.8, claude: 0.9, gemini: 0.7, perplexity: 0.9 },
  },
  {
    id: 'pour-over-coffee-ratio',
    phrase: 'pour over coffee ratio',
    url: '/learn/pour-over-ratio',
    volume: 12000,
    seed: 37,
    start: 3,
    drift: 0,
    vol: 0.7,
    affinity: { chatgpt: 1.0, claude: 1.0, gemini: 0.9, perplexity: 1.0 },
  },
  {
    id: 'best-light-roast-coffee',
    phrase: 'best light roast coffee',
    url: '/learn/light-roast-guide',
    volume: 9900,
    seed: 41,
    start: 22,
    drift: -0.15,
    vol: 1.8,
    affinity: { chatgpt: 0.7, claude: 0.6, gemini: 0.5, perplexity: 0.8 },
  },
  {
    id: 'coffee-subscription',
    phrase: 'coffee subscription',
    url: '/subscribe',
    volume: 33000,
    seed: 53,
    start: 18,
    drift: 0.05,
    vol: 1.4,
    affinity: { chatgpt: 0.5, claude: 0.4, gemini: 0.4, perplexity: 0.6 },
  },
  {
    id: 'how-to-store-coffee-beans',
    phrase: 'how to store coffee beans',
    url: '/learn/storage',
    volume: 6600,
    seed: 67,
    start: 5,
    drift: 0,
    vol: 0.9,
    affinity: { chatgpt: 1.0, claude: 0.9, gemini: 0.8, perplexity: 0.9 },
  },
  {
    id: 'ethiopian-yirgacheffe',
    phrase: 'ethiopian yirgacheffe',
    url: '/shop/yirgacheffe',
    volume: 4400,
    seed: 71,
    start: 2,
    drift: 0,
    vol: 0.5,
    affinity: { chatgpt: 0.9, claude: 1.0, gemini: 0.8, perplexity: 1.0 },
  },
  {
    id: 'cold-brew-ratio',
    phrase: 'cold brew ratio',
    url: '/learn/cold-brew',
    volume: 14800,
    seed: 83,
    start: 11,
    drift: -0.06,
    vol: 1.3,
    affinity: { chatgpt: 0.9, claude: 0.8, gemini: 0.7, perplexity: 0.9 },
  },
  {
    id: 'espresso-grind-size',
    phrase: 'espresso grind size',
    url: '/learn/grind-size',
    volume: 8100,
    seed: 89,
    start: 27,
    drift: -0.1,
    vol: 2.0,
    affinity: { chatgpt: 0.6, claude: 0.6, gemini: 0.5, perplexity: 0.7 },
  },
  {
    id: 'arabica-vs-robusta',
    phrase: 'arabica vs robusta',
    url: '/learn/arabica-vs-robusta',
    volume: 5400,
    seed: 97,
    start: 7,
    drift: 0.08,
    vol: 1.1,
    affinity: { chatgpt: 0.8, claude: 0.9, gemini: 0.7, perplexity: 0.8 },
  },
  {
    id: 'coffee-bloom',
    phrase: 'coffee bloom',
    url: '/learn/bloom',
    volume: 2900,
    seed: 101,
    start: 4,
    drift: 0,
    vol: 0.8,
    affinity: { chatgpt: 0.9, claude: 0.9, gemini: 0.8, perplexity: 1.0 },
  },
  {
    id: 'decaf-process',
    phrase: 'swiss water decaf process',
    url: '/learn/decaf',
    volume: 3600,
    seed: 113,
    start: 31,
    drift: -0.02,
    vol: 1.5,
    affinity: { chatgpt: 0.5, claude: 0.5, gemini: 0.4, perplexity: 0.6 },
  },
];

export const KEYWORDS = SPECS.map((spec) => {
  const positions = walkPositions(spec.seed, spec.start, spec.drift, spec.vol);
  const aiCitations = {};
  for (const platform of PLATFORMS) {
    aiCitations[platform.id] = citationSeries(
      spec.seed * 1000 + platform.id.length,
      positions,
      spec.affinity[platform.id],
    );
  }
  return {
    id: spec.id,
    phrase: spec.phrase,
    url: spec.url,
    volume: spec.volume,
    positions,
    aiCitations,
  };
});
