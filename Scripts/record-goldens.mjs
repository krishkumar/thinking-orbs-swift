// Re-records Tests/ThinkingOrbsTests/Fixtures/golden-frames.json from the
// upstream canvas engine, by capturing its actual draw calls (arc +
// fillStyle, in draw order) across a grid of state × size × time × theme.
// The Swift port checks itself against these frames.
//
//   node Scripts/record-goldens.mjs > Tests/ThinkingOrbsTests/Fixtures/golden-frames.json
//
// It needs the JS engine bundled to ESM first:
//
//   git clone https://github.com/Jakubantalik/thinking-orbs /tmp/orbs-main
//   cd /tmp/orbs-main
//   printf "export { MODE_DRAWS } from './src/engine/registry';\nexport { resolvePreset } from './src/presets';\n" > entry.ts
//   npx esbuild entry.ts --bundle --format=esm --outfile=/tmp/orbs-engine.mjs
//
// then point ENGINE at the bundle:
//
//   ENGINE=/tmp/orbs-engine.mjs node Scripts/record-goldens.mjs > …/golden-frames.json

const enginePath = process.env.ENGINE ?? '/tmp/orbs-engine.mjs';
const { MODE_DRAWS, resolvePreset } = await import(enginePath);

/** Stands in for CanvasRenderingContext2D, recording every filled arc. */
class RecordingContext {
  constructor() {
    this.ops = [];
    this.fillStyle = '';
    this._arc = null;
  }
  beginPath() {}
  arc(x, y, r) {
    this._arc = [x, y, r];
  }
  fill() {
    const m = /^rgba\(([^,]+),([^,]+),([^,]+),([^)]+)\)$/.exec(this.fillStyle);
    if (!m) throw new Error(`unexpected fillStyle: ${this.fillStyle}`);
    this.ops.push({
      x: this._arc[0],
      y: this._arc[1],
      r: this._arc[2],
      g: Number(m[1]) / 255,
      a: Number(m[4])
    });
  }
}

const STATES = ['working', 'searching', 'solving', 'listening', 'composing', 'shaping'];
const SIZES = [64, 20];
const TIMES = [0.6, 3.14159, 12.345];

const r9 = (v) => Number(v.toFixed(9));

const frames = [];
for (const state of STATES) {
  for (const size of SIZES) {
    for (const t of TIMES) {
      for (const dark of [false, true]) {
        // dark only remaps ink, so record it at the first time sample only
        // — keeps the fixture small without losing the mirroring check
        if (dark && t !== TIMES[0]) continue;
        const { mode, speed, opts } = resolvePreset(state, size);
        const ctx = new RecordingContext();
        MODE_DRAWS[mode](ctx, size, t, dark, opts);
        const n = ctx.ops.length;
        // stride-sample ~40 ops per frame: spans the whole z-ordered run
        // without committing a megabyte of fixture
        const stride = Math.max(1, Math.floor(n / 40));
        const samples = [];
        for (let i = 0; i < n; i += stride) {
          const o = ctx.ops[i];
          samples.push([i, r9(o.x), r9(o.y), r9(o.r), r9(o.g), r9(o.a)]);
        }
        frames.push({ state, size, t, dark, speed, mode, count: n, stride, samples });
      }
    }
  }
}

process.stdout.write(`${JSON.stringify({ frames })}\n`);
