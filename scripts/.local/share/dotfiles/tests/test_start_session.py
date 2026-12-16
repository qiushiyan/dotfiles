#!/usr/bin/env python3
# One pickup, one interactive prompt, in the placed checkout through the managed launchers.
# covers: scripts/.local/bin/start-session zsh/.config/zsh/claude.zsh zsh/.config/zsh/codex.zsh zsh/.config/zsh/agy.zsh

import json
import os
from pathlib import Path
import pty
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[5]
START = ROOT / "scripts/.local/bin/start-session"
LINE = """/example What's $(touch surprise) worth? "$HOME" — `pwd`"""
POINTER = LINE + "\n\nBrief: /a file\nDrift: brief drift demo\nPickup gate: /gate\n"


class StartSession(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.home = Path(scratch.name).resolve()
        self.checkout = self.home / "placed worktree"
        self.checkout.mkdir()
        self.bin = self.home / ".local/bin"
        self.bin.mkdir(parents=True)
        self.log = self.home / "launched"
        self.pickup = self.home / "pickup.json"
        self.pickup.write_text(json.dumps({"dir": str(self.checkout), "pointer": POINTER}))
        # No inherited agent, Rex or account state. Pin PATH after login startup.
        (self.home / ".zshrc").write_text('''
path=("$HOME/.local/bin" /usr/bin /bin)
for module in claude codex agy; do source "$MODULES/$module.zsh"; done
''')
        self.stub("brief", '''
echo "$@" >> "$HOME/calls"
if [ "$4" = ambiguous ]; then echo candidates >&2; exit 2; fi
cat "$HOME/pickup.json"
''')
        for name in ("headroom", "agy"):
            self.stub(name, r'''printf '%s\0' "$PWD" "${0##*/}" "$@" >> "$HOME/launched"''')

    def stub(self, name, script):
        path = self.bin / name
        path.write_text("#!/bin/sh\n" + script + "\n")
        path.chmod(0o755)

    def launch(self, *args, code=0):
        master, slave = pty.openpty()
        self.addCleanup(os.close, master)
        self.addCleanup(os.close, slave)
        result = subprocess.run(
            [START, *args], cwd=self.home, stdin=slave, stdout=slave,
            env={"HOME": str(self.home), "MODULES": str(ROOT / "zsh/.config/zsh"),
                 "PATH": "/usr/bin:/bin", "TERM": "dumb"},
            stderr=subprocess.PIPE, text=True, timeout=10,
        )
        self.assertEqual(result.returncode, code, result.stderr)
        return result.stderr

    def test_brief(self):
        self.launch("--brief", "demo")
        self.assertEqual((self.home / "calls").read_text(), "start --json -- demo\n")
        self.assertEqual(self.log.read_text().split("\0"), [
            str(self.checkout), "headroom", "launch", "--", "--dangerously-skip-permissions",
            "--", POINTER, ""])

    def test_codex_resolves_in_placed_checkout_without_repeating_pickup(self):
        skill = self.checkout / ".agents/skills/example/SKILL.md"
        skill.parent.mkdir(parents=True)
        skill.touch()
        self.launch("--cli", "codex", "--pickup", self.pickup)
        self.assertFalse((self.home / "calls").exists())
        self.assertEqual(self.log.read_text().split("\0"), [
            str(self.checkout), "headroom", "launch", "--vendor", "codex", "--", "--",
            "$" + POINTER[1:], ""])

    def test_neon_literal(self):
        self.launch("--cli", "neon", LINE)
        self.assertFalse((self.home / "calls").exists())
        self.assertEqual(self.log.read_text().split("\0"), [
            str(self.home), "agy", "--model", "gemini-4-neon", "--prompt-interactive", LINE, ""])

    def test_no_launch_on_refusal_or_incomplete_placement(self):
        self.assertIn("candidates", self.launch("--brief", "ambiguous", code=2))
        self.checkout.rmdir()
        self.launch("--brief", "demo", code=1)
        self.pickup.write_text('{"dir": "", "pointer": "wrong place"}')
        self.launch("--pickup", self.pickup, code=1)
        self.assertFalse(self.log.exists())


if __name__ == "__main__":
    unittest.main()
