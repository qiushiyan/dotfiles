#!/usr/bin/env python3
# One pickup, one interactive prompt, in the placed checkout through the managed launchers.
# covers: scripts/.local/bin/start-session scripts/.local/bin/models scripts/.local/share/dotfiles/models.toml zsh/.config/zsh/claude.zsh zsh/.config/zsh/codex.zsh zsh/.config/zsh/agy.zsh

import fcntl
import json
import os
from pathlib import Path
import pty
import subprocess
import sys
import tempfile
import termios
import tomllib
import unittest

ROOT = Path(__file__).resolve().parents[5]
START = ROOT / "scripts/.local/bin/start-session"
VOICES = tomllib.loads((ROOT / "scripts/.local/share/dotfiles/models.toml").read_text())["voices"]
LINE = """/example What's $(touch surprise) worth? "$HOME" — `pwd`"""
POINTER = LINE + "\n\nBrief: /a file\nDrift: brief drift demo\nPickup gate: /gate\n"


class StartSession(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        root = Path(scratch.name).resolve()
        self.home = root / "home"
        self.project = root / "project"
        self.project.mkdir()
        self.checkout = root / "placed worktree"
        self.checkout.mkdir()
        self.bin = self.home / ".local/bin"
        self.bin.mkdir(parents=True)
        self.log = self.home / "launched"
        self.pickup = self.home / "pickup.json"
        self.pickup.write_text(json.dumps({"dir": str(self.checkout), "pointer": POINTER,
                                           "branch": "feat/demo"}))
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
        self.stub("models", f"exec '{sys.executable}' '{ROOT}/scripts/.local/bin/models' \"$@\"")
        for name in ("headroom", "agy"):
            self.stub(name, r'''printf '%s\0' "$PWD" "${0##*/}" "$@" >> "$HOME/launched"''')

    def stub(self, name, script):
        path = self.bin / name
        path.write_text("#!/bin/sh\n" + script + "\n")
        path.chmod(0o755)

    def git(self, *args):
        subprocess.run(["git", *args], cwd=self.checkout, check=True,
                       env={"HOME": str(self.home), "PATH": "/usr/bin:/bin",
                            "GIT_CONFIG_SYSTEM": "/dev/null"})

    def launch(self, *args, code=0, pane=False, redirect=False):
        master, slave = pty.openpty()
        self.addCleanup(os.close, master)
        self.addCleanup(os.close, slave)

        result = subprocess.run(
            [START, *args], cwd=self.project, stdin=slave,
            stdout=subprocess.PIPE if redirect else slave, start_new_session=pane,
            preexec_fn=(lambda: fcntl.ioctl(0, termios.TIOCSCTTY, 0)) if pane else None,
            env={"HOME": str(self.home), "MODULES": str(ROOT / "zsh/.config/zsh"),
                 "PATH": "/usr/bin:/bin", "TERM": "dumb"},
            stderr=subprocess.PIPE, text=True, timeout=10,
        )
        self.assertEqual(result.returncode, code, result.stderr)
        return result.stderr

    def test_no_headless_pickup(self):
        self.launch("--brief", "demo", redirect=True, code=2)
        self.assertFalse((self.home / "calls").exists())
        self.assertFalse(self.log.exists())

    def test_terminal_returns_to_worktree_shell(self):
        with (self.home / ".zshrc").open("a") as rc:
            rc.write('if [[ -f "$HOME/launched" ]]; then pwd > "$HOME/returned"; exit 0; fi\n')
        self.launch("--brief", "demo", pane=True)
        self.assertTrue(self.log.exists())
        self.assertEqual((self.home / "returned").read_text().strip(), str(self.checkout))

    def test_brief(self):
        self.launch("--brief", "demo")
        self.assertEqual((self.home / "calls").read_text(), "start --json -- demo\n")
        self.assertEqual(self.log.read_text().split("\0"), [
            str(self.checkout), "headroom", "launch", "--", "--dangerously-skip-permissions",
            "--", POINTER, ""])

    def test_codex_resolves_in_placed_checkout_without_repeating_pickup(self):
        self.git("init", "-q", "-b", "feat/demo")
        skill = self.checkout / ".agents/skills/example/SKILL.md"
        skill.parent.mkdir(parents=True)
        skill.touch()
        self.launch("--cli", "codex", "--pickup", self.pickup)
        self.assertFalse((self.home / "calls").exists())
        self.assertEqual(self.log.read_text().split("\0"), [
            str(self.checkout), "headroom", "launch", "--vendor", "codex", "--",
            "--model", VOICES["astra"].split(":")[1], "-c", "model_context_window=400000",
            "-c", "model_auto_compact_token_limit=360000", "--", "$" + POINTER[1:], ""])

    def test_driver_effort_even_when_first_prompt_is_onboarding(self):
        for extra, effort in [((), "medium"), (("--effort", "high"), "high")]:
            self.launch("--driver", *extra, LINE)
            self.assertEqual(self.log.read_text().split("\0")[4:], [
                "--dangerously-skip-permissions", "--effort", effort, "--", LINE, ""])
            self.log.unlink()

    def test_fable_pickup_pins_the_shell_model(self):
        self.launch("--model", "fable", "--brief", "demo")
        self.assertEqual(self.log.read_text().split("\0")[4:], [
            "--dangerously-skip-permissions", "--model", VOICES["fable"].split(":")[1], "--", POINTER, ""])

    def test_explicit_codex_model_replaces_astra(self):
        self.launch("--cli", "codex", "--model", "other", "--effort", "high", LINE)
        self.assertEqual(self.log.read_text().split("\0")[6:], [
            "--model", "other", "-c", "model_reasoning_effort=high", "--", LINE, ""])

    def test_saved_pickup_after_branch_switch(self):
        self.git("init", "-q", "-b", "feat/demo")
        self.git("switch", "-q", "-c", "unrelated")
        self.launch("--pickup", self.pickup, code=1)
        self.assertFalse(self.log.exists())

    def test_codex_translates_only_installed_skills(self):
        skill = self.home / ".agents/skills/example/SKILL.md"
        skill.parent.mkdir(parents=True)
        skill.touch()
        self.launch("--cli", "codex", LINE)
        self.assertEqual(self.log.read_text().split("\0")[-2], "$" + LINE[1:])
        self.log.unlink()
        self.launch("--cli", "codex", "/unknown question")
        self.assertEqual(self.log.read_text().split("\0")[-2], "/unknown question")

    def test_neon_literal(self):
        self.launch("--cli", "neon", LINE)
        self.assertFalse((self.home / "calls").exists())
        self.assertEqual(self.log.read_text().split("\0"), [
            str(self.project), "agy", "--model", VOICES["neon"].split(":")[1], "--prompt-interactive", LINE, ""])

    def test_no_launch_on_refusal_or_incomplete_placement(self):
        self.assertIn("candidates", self.launch("--brief", "ambiguous", code=2))
        self.checkout.rmdir()
        self.launch("--brief", "demo", code=1)
        self.assertFalse(self.log.exists())


if __name__ == "__main__":
    unittest.main()
