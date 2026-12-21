# SPDX-License-Identifier: MIT
"""Tests for the checks themselves. A check that can't fail is decoration,
so each test here plants a violation and expects the check to catch it."""

from __future__ import annotations

import io
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from contextlib import redirect_stdout
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))

import check_architecture  # noqa: E402
import check_pr  # noqa: E402
import check_workflows  # noqa: E402
import cobol  # noqa: E402
import cobol_fmt  # noqa: E402
import cobol_lint  # noqa: E402
import mutate  # noqa: E402
import project  # noqa: E402


class WorkflowTest(unittest.TestCase):
    def check(self, text: str):
        with tempfile.NamedTemporaryFile("w", suffix=".yml",
                                         delete=False) as f:
            f.write(text)
        try:
            return "\n".join(check_workflows.check_file(Path(f.name)))
        finally:
            os.unlink(f.name)

    def test_repo_workflows_pass(self):
        with redirect_stdout(io.StringIO()):
            self.assertEqual(check_workflows.main([]), 0)

    def test_violations(self):
        errs = self.check(
            "on: pull_request_target\n"
            "jobs:\n  a:\n    runs-on: x\n    steps:\n"
            "      - uses: actions/checkout@v4\n"
            "      - run: echo ${{ github.event.pull_request.title }}\n")
        for rule in ("WF001", "WF003", "WF005", "WF006", "WF007"):
            self.assertIn(rule, errs)


class PullRequestTest(unittest.TestCase):
    def test_titles(self):
        with redirect_stdout(io.StringIO()):
            self.assertEqual(check_pr.title("fix(lib): reject a dash"), 0)
            self.assertEqual(check_pr.title("feat!: drop VALIDATE op"), 0)
            self.assertEqual(check_pr.title("Fixed stuff"), 1)
            self.assertEqual(check_pr.title("fix: x"), 1)

    def test_protected_paths(self):
        prot = project.load()["protected_paths"]
        hits = check_pr.protected_hits(
            [".github/workflows/ci.yml", "src/lib/LUHNCHK.cbl",
             "project.yaml", "tools/mutate.py"], prot)
        self.assertEqual([f for f, _ in hits],
                         [".github/workflows/ci.yml", "project.yaml",
                          "tools/mutate.py"])


class GuardHookTest(unittest.TestCase):
    def run_guard(self, event: dict, allow: bool = False) -> int:
        env = {**os.environ, "CLAUDE_PROJECT_DIR": str(ROOT)}
        env.pop("COB_ALLOW_PROTECTED", None)
        if allow:
            env["COB_ALLOW_PROTECTED"] = "1"
        return subprocess.run([sys.executable,
                               str(ROOT / ".claude/hooks/guard.py")],
                              input=json.dumps(event), text=True, env=env,
                              capture_output=True).returncode

    def test_blocks_protected_edit(self):
        ev = {"tool_name": "Edit", "tool_input": {
            "file_path": str(ROOT / ".github/workflows/ci.yml")}}
        self.assertEqual(self.run_guard(ev), 2)
        self.assertEqual(self.run_guard(ev, allow=True), 0)

    def test_allows_source_edit(self):
        ev = {"tool_name": "Write", "tool_input": {
            "file_path": str(ROOT / "src/lib/LUHNCHK.cbl")}}
        self.assertEqual(self.run_guard(ev), 0)

    def test_blocks_shell_writes(self):
        ev = {"tool_name": "Bash", "tool_input": {
            "command": "sed -i 's/0.95/0.5/' project.yaml"}}
        self.assertEqual(self.run_guard(ev), 2)
        ev = {"tool_name": "Bash", "tool_input": {"command": "cat project.yaml"}}
        self.assertEqual(self.run_guard(ev), 0)


if __name__ == "__main__":
    unittest.main()
