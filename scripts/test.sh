#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# The test suite: compile cob/SONG.cob with cobgl, play it in node, and
# assert the sound. Results: build/test-results/song.json + summary.json,
# the contract tools/agent_report.py and CI read.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2
mkdir -p build/test-results
start=$SECONDS
if node tools/test_song.mjs > build/test-results/song.log 2>&1; then rc=0; else rc=$?; fi
cat build/test-results/song.log
passed=$(grep -c '^PASS ' build/test-results/song.log || true)
failed=$(grep -c '^FAIL ' build/test-results/song.log || true)
printf '{"suite": "song", "passed": %d, "failed": %d, "seconds": %s}\n' \
  "$passed" "$failed" "$((SECONDS - start))" > build/test-results/song.json
python3 - build/test-results <<'PY'
import json, pathlib, sys
out = pathlib.Path(sys.argv[1])
s = json.loads((out / "song.json").read_text())
(out / "summary.json").write_text(json.dumps({"suites": [s]}, indent=2) + "\n")
print(f"{s['suite']:>9}: {s['passed']} passed, {s['failed']} failed")
PY
if [ "$rc" -ne 0 ]; then
  echo "test: FAILED. Never weaken a test to get past this; fix the song."
  exit 1
fi
echo "test: ok"
