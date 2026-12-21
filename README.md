# cobtune

**A sound player written in COBOL.** `cob/SONG.cob` is the whole instrument —
two voices, a drum kit and a room — compiled to JavaScript by
[cobgl](https://github.com/cobolverse/cobgl) and run in the browser 48,000
times a second. It is embedded in
[cobolverse.github.io](https://cobolverse.github.io/), where visitors can
open the COBOL, edit it, and hear the running song change.

[![CI](https://github.com/cobolverse/cobtune/actions/workflows/ci.yml/badge.svg)](https://github.com/cobolverse/cobtune/actions/workflows/ci.yml)
[![Security](https://github.com/cobolverse/cobtune/actions/workflows/security.yml/badge.svg)](https://github.com/cobolverse/cobtune/actions/workflows/security.yml)

## The score is the source

Open `cob/SONG.cob` and edit the **EDIT ME** block. Every knob is a number in
the COBOL itself — there is no separate score file and no data format:

| Knob | What it does |
|---|---|
| `TEMPO` | beats per minute |
| `ROOT-NOTE` | root, in semitones above C (33 is A) |
| `SCALE` | 0 minor, 1 major, 2 dorian, 3 pentatonic |
| `BRIGHTNESS` | 0.0 warm … 1.0 glassy |
| `ROOM` | 0.0 dry … 0.9 cathedral |
| `STEREO` | 0.0 mono … 1.0 wide |
| `DRUMS` | 0 quiet … 1 drum kit |
| `MELODY-SEED` | any whole number; a different melody |

Change a number, save, and the song that plays changes with it. Below the
score is the instrument itself — the voices, the kit, the echo — also COBOL,
also yours to edit.

## Quickstart

```sh
make setup     # node, python, the cobgl submodule
make build     # cob/SONG.cob -> build/SONG.js, through cobgl
make test      # play the compiled song in node; assert it sounds
```

To listen: the song is embedded in the
[cobolverse front page](https://cobolverse.github.io/) — press **Play the
tune**, then **Read and edit the COBOL** to change it live. Locally, any
page that compiles `cob/SONG.cob` with cobgl and calls `RUN()` once per
sample works; the LINKAGE SECTION is the whole contract (`L.RATE` in,
`L.LEFT_EAR` / `L.RIGHT_EAR` out).

## How it works

- **cobgl** (`vendor/cobgl`, a submodule) compiles fixed-format COBOL to a
  JavaScript module. `SONG.cob`'s LINKAGE SECTION exposes `L.RATE`,
  `L.LEFT_EAR` and `L.RIGHT_EAR`; the host writes the rate and reads the
  ears.
- **The site** wraps the compiled program in an AudioWorklet (the same
  pattern as its organ), so editing the COBOL in the page recompiles and
  swaps the running song without a reload.
- **This repo** keeps the template's checks — `project.yaml`, the
  architecture/spec/standard/workflow checkers — and swaps the GnuCOBOL
  toolchain for cobgl + node: `make build` compiles, `make test` plays the
  song and asserts it makes sound, never clips, stays finite and is stereo.

## Made from cob_template

This repository started from
[cob_template](https://github.com/cobolverse/cob_template): the agent
onboarding (`AGENTS.md`), machine-readable architecture (`project.yaml`),
the CI checks in `tools/`, and the standard in `STANDARD.md`. What changed
with the instrument: the compiler is cobgl, not cobc; the tests play the
song instead of running a binary; and the template's cutlass mutation and
cobcov coverage jobs do not apply (they are honest "not applicable" stubs
in the Makefile).

## License

MIT — see `LICENSE`.
