# The one interface for humans, agents and CI. `make help` lists it.
# Every target an agent needs is also in project.yaml (commands), and CI
# runs these same targets, so "passes locally" and "passes in CI" agree.

PYTHON   ?= python3
NODE     ?= node
# cobtune's compiler is cobgl, vendored as a submodule: it turns fixed-format
# COBOL into the JavaScript the browser runs. There is no cobc step.
COBGL_SRC := $(wildcard vendor/cobgl/src/*.js)

.DEFAULT_GOAL := help
.PHONY: help setup build test test-fast unit property golden lint format \
        format-check check-architecture check-project check-specs \
        check-standard check-workflows check-tools docs mutation coverage \
        validate eval-list eval-selfcheck report clean update-cutlass \
        sync-agents

help: ## list the targets
	@grep -hE '^[a-z-]+( [a-z-]+)*:.*## ' $(MAKEFILE_LIST) | \
	  awk -F':.*## ' '{printf "  make %-22s %s\n", $$1, $$2}'

setup: ## check the toolchain, install what's missing (idempotent)
	@scripts/setup.sh

build: build/SONG.js ## compile cob/SONG.cob to build/SONG.js with cobgl

build/SONG.js: cob/SONG.cob $(COBGL_SRC)
	@mkdir -p build
	$(NODE) tools/build_song.mjs

test: ## compile SONG.cob and play it: one suite, real sound asserts
	@scripts/test.sh

test-fast: ## the same suite (it is already fast)
	@scripts/test.sh

unit property golden: ## kept as aliases: there is one suite
	@scripts/test.sh

lint: ## COBOL lint (layout and style) and the repo checks
	@scripts/lint.sh

format: ## rewrite sources into the house format
	@$(PYTHON) tools/cobol_fmt.py

format-check: ## fail if make format would change anything
	@$(PYTHON) tools/cobol_fmt.py --check

check-project: ## project.yaml matches its schema and the tree
	@$(PYTHON) tools/project.py

check-architecture: ## the COPY/CALL graph obeys project.yaml
	@mkdir -p build
	@$(PYTHON) tools/check_architecture.py --json build/architecture.json

check-specs: ## every spec test case has a test
	@$(PYTHON) tools/check_specs.py

check-standard: ## the repo meets STANDARD.md (standard.yaml)
	@$(PYTHON) tools/check_standard.py

check-workflows: ## actions pinned to SHAs, least-privilege permissions
	@$(PYTHON) tools/check_workflows.py

check-tools: ## the checks' own tests
	@$(PYTHON) -m unittest discover -s tools/tests -t . -q

docs: ## regenerate generated docs (docs/architecture.mmd)
	@$(PYTHON) tools/check_architecture.py --write-docs

sync-agents: ## regenerate .claude/skills and .claude/agents from their sources
	@$(PYTHON) tools/sync_agents.py

mutation: ## not applicable: mutation testing needs a GnuCOBOL back end; cobtune's compiler is cobgl
	@echo "mutation: cobtune is compiled by cobgl for the browser; there is no src/lib to mutate."

coverage: ## not applicable: cobcov measures GnuCOBOL programs; SONG.cob runs in node
	@echo "coverage: cobtune's tests play the compiled song; see scripts/test.sh."

validate: ## every required check, in CI's order; run before every PR
	@scripts/validate.sh

eval-list: ## the agent evaluation tasks (none yet)
	@echo "evals: cobtune has no evaluation tasks yet."

eval-selfcheck: ## nothing to selfcheck yet
	@echo "evals: cobtune has no evaluation tasks yet."

report: ## write an agent run report: make report AGENT=... MODEL=... TASK=...
	@$(PYTHON) tools/agent_report.py write

update-cutlass: ## re-vendor cutlass at its newest commit
	@scripts/update-cutlass.sh

clean: ## remove build output
	rm -rf build
