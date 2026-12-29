# Changelog

All notable changes to this project are documented here. The format is
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/spec/v2.0.0.html). `stable`
interfaces in `project.yaml` define what counts as breaking.

## [Unreleased]

## [0.1.0] - 2026-12-28

### Added

- cobtune itself: `cob/SONG.cob`, a sound player — two voices, a drum kit and
  one room — compiled to JavaScript by cobgl (`vendor/cobgl`, a submodule)
  and embedded in cobolverse.github.io. The EDIT ME block is the score:
  tempo, root note, scale, brightness, room, stereo, drums and melody seed
  change by editing the COBOL.
- `tools/build_song.mjs` and `tools/test_song.mjs`: the cobgl-based build and
  the sound asserts (compiles, plays without NaN, audible, soft clip holds,
  stereo field, tempo is a knob). `make build` and `make test` run them.

### Changed

- The checks are retargeted from the template's GnuCOBOL sample to cobtune:
  `project.yaml` describes the song and cobgl, `DEFAULT_PATHS` is `cob/`,
  CI runs the validate job only (mutation/coverage/evals need a GnuCOBOL
  back end this project doesn't have and now say so), and the template's
  LUHNCHK-fixture self-tests were pruned with the fixtures they copied.

- The template: `AGENTS.md`, `project.yaml` with its schema and checks, the
  cobolverse AI Repository Standard (`STANDARD.md`), skills, agent roles,
  Claude Code hooks, specs, mutation testing, property and golden tests,
  agent evals and run reports, devcontainer and CI on Ubuntu 26.04 with
  GnuCOBOL 3.2, security scanning, release provenance.
- The sample: `LUHNCHK` (Luhn check digits) and `cardchk`.
