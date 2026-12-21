// The test suite: compile cob/SONG.cob with cobgl, play it in node, and
// assert the sound. PASS/FAIL lines on stdout; exit 1 if anything fails.
// SPDX-License-Identifier: MIT
import { readFileSync } from 'node:fs';
import { compile } from '../vendor/cobgl/src/cobgl.js';

let passed = 0, failed = 0;
const ok = (name, cond, detail = '') => {
  console.log(`${cond ? 'PASS ' : 'FAIL '}${name}${detail ? ' - ' + detail : ''}`);
  cond ? passed++ : failed++;
};

const src = readFileSync(new URL('../cob/SONG.cob', import.meta.url), 'utf8');
let program = null;
try {
  const { code } = compile(src, { target: 'js', file: 'SONG' });
  ok('compiles', true);
  program = new Function(code)();
} catch (e) { ok('compiles', false, e.message); }

if (program) {
  const L = program.L;
  L.RATE = 48000;
  let peak = 0, nan = 0, spread = 0;
  const samples = 48000 * 3;
  for (let i = 0; i < samples; i++) {
    program.RUN();
    const l = L.LEFT_EAR, r = L.RIGHT_EAR;
    if (!Number.isFinite(l) || !Number.isFinite(r)) nan++;
    peak = Math.max(peak, Math.abs(l), Math.abs(r));
    spread = Math.max(spread, Math.abs(l - r));
  }
  ok('plays without NaN', nan === 0, `${samples} samples`);
  ok('makes sound', peak > 0.05, `peak ${peak.toFixed(3)}`);
  ok('soft clip holds', peak <= 1.0001, `peak ${peak.toFixed(3)}`);
  ok('is stereo', spread > 0.001, `max spread ${spread.toFixed(3)}`);

  // The knobs are the score: a different tempo must still play.
  const fast = src.replace('VALUE 132.0.', 'VALUE 200.0.');
  try {
    const p2 = new Function(compile(fast, { target: 'js', file: 'SONG' }).code)();
    p2.L.RATE = 48000;
    let peak2 = 0;
    for (let i = 0; i < 48000; i++) { p2.RUN(); peak2 = Math.max(peak2, Math.abs(p2.L.LEFT_EAR)); }
    ok('TEMPO is a knob', peak2 > 0.05, `peak ${peak2.toFixed(3)} at 200 bpm`);
  } catch (e) { ok('TEMPO is a knob', false, e.message); }
}
console.log(`${passed} passed, ${failed} failed`);
process.exit(failed ? 1 : 0);
