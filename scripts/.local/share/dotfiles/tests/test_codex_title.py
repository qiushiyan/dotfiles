#!/usr/bin/env python3
# Codex's terminal title names its thread on every machine, which drive reads.
# covers: twin/.config/twin/codex/*.toml

import tomllib
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[5]
SOURCES = ROOT / "twin/.config/twin/codex"


class CodexTitle(unittest.TestCase):
    def test_every_machine_names_the_thread(self):
        shared = tomllib.loads((SOURCES / "shared.toml").read_text())
        machines = sorted(p for p in SOURCES.glob("*.toml") if p.name != "shared.toml")
        self.assertTrue(machines)
        for path in machines:
            own = tomllib.loads(path.read_text()).get("tui", {})
            title = own.get("terminal_title", shared["tui"].get("terminal_title", []))
            self.assertIn(
                "thread-id", title,
                f"{path.stem}'s Codex title leaves out thread-id, the one thing drive tells a Codex tab's "
                f"conversation by: put it back in tui.terminal_title in {SOURCES.relative_to(ROOT)}, "
                "or change ~/dev/drive internal/session/codex.go first",
            )


if __name__ == "__main__":
    unittest.main()
