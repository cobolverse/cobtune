// Compile cob/SONG.cob to build/SONG.js with cobgl, the project's compiler.
// SPDX-License-Identifier: MIT
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { compile } from '../vendor/cobgl/src/cobgl.js';

const root = new URL('..', import.meta.url);
const src = readFileSync(new URL('cob/SONG.cob', root), 'utf8');
const { code, ms } = compile(src, { target: 'js', file: 'SONG' });
mkdirSync(new URL('build', root), { recursive: true });
writeFileSync(new URL('build/SONG.js', root), code);
console.log(`SONG.cob -> build/SONG.js (${ms.toFixed(1)} ms, ${code.length} bytes)`);
