#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Check the toolchain cobtune needs: node (cobgl runs on it), python3 with
# the check packages, and the cobgl submodule. Idempotent.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2
missing=0
if command -v node >/dev/null; then echo "node: $(node --version)"; else echo "node: MISSING (need >=20)"; missing=1; fi
if command -v python3 >/dev/null; then echo "python3: ok"; else echo "python3: MISSING"; missing=1; fi
python3 -c "import yaml, jsonschema" 2>/dev/null || { echo "installing PyYAML + jsonschema"; pip install -q pyyaml jsonschema; }
if [ -f vendor/cobgl/src/cobgl.js ]; then echo "cobgl: vendored"; else echo "initialising the cobgl submodule"; git submodule update --init; fi
command -v shellcheck >/dev/null || echo "shellcheck: not installed (optional; CI runs it)"
exit $missing
