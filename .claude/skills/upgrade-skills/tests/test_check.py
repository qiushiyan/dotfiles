#!/usr/bin/env python3
# The upgrade check never says "nothing to upgrade" about something it could not read, or takes a prerelease for a release.
# covers: .claude/skills/upgrade-skills/scripts/check.py claude/.claude/skills/*/.upstream/PINNED.txt lessons/.config/lessons/.upstream/PINNED.txt claude/.agents/.skill-lock.json

import contextlib
import importlib.util
import io
import json
import os
from pathlib import Path
import re
import tempfile
import unittest
from unittest import mock

SCRIPT = Path(__file__).resolve().parents[1] / "scripts/check.py"
spec = importlib.util.spec_from_file_location("check", SCRIPT)
check = importlib.util.module_from_spec(spec)
spec.loader.exec_module(check)

GH = """#!/usr/bin/env python3
import json, os, re, sys
query = sys.argv[-1]; data = {}
for alias, owner, name, rest in re.findall(r'(q\\d+):repository\\(owner:"([^"]+)",name:"([^"]+)"\\)\\{(.*?\\})\\}', query):
    repo = f"{owner}/{name}"; expression = re.search(r'expression:"([^"]+)"', rest)
    if repo == os.environ.get("UNREADABLE"): data[alias] = None
    elif not expression: data[alias] = {"o": {"state": os.environ.get("ISSUE", "OPEN"), "mergedAt": "2027-01-02T00:00:00Z"}}
    else:
        commit, path = expression[1].split(":", 1)
        gone = commit == "HEAD" and path == os.environ.get("GONE")
        new = commit == "HEAD" and path == os.environ.get("CHANGED") or commit == os.environ.get("OLD")
        data[alias] = {"o": None if gone else {"oid": "new" if new else HASHES.get(path, "same")}}
print(json.dumps({"data": data})); sys.exit(None in data.values())
"""


class Check(unittest.TestCase):
    def report(self, npm=("1.0.0", ["1.0.0"]), have="1.0.0", down=(), **env):
        skills = json.loads(check.LOCK.read_text())["skills"]
        hashes = {str(Path(s["skillPath"]).parent): s["skillFolderHash"] for s in skills.values()}
        with tempfile.TemporaryDirectory() as root:
            home = Path(root)
            (home / ".config/twin").mkdir(parents=True)
            (home / ".config/twin/twin.toml").write_text('[machines.a]\nssh = "a"\n[machines.b]\nssh = "b"\n')
            (home / "gh").write_text(GH.replace("query =", f"HASHES = {hashes!r}; query =", 1))
            (home / "gh").chmod(0o755)
            answer = lambda name, alias: "ssh: no route" if name in down else dict.fromkeys(check.PROGRAMS, have)
            news = lambda kind, package: (check.newest_stable(npm[1]), "" if npm[0] == check.newest_stable(npm[1]) else f"npm's `latest` is {npm[0]}")
            out = io.StringIO()
            with (mock.patch.dict(os.environ, {"HOME": root, "PATH": f"{root}:{os.environ['PATH']}", **env}),
                  mock.patch.object(check, "installed", answer), mock.patch.object(check, "latest", news),
                  contextlib.redirect_stdout(out)):
                return check.check(), out.getvalue()

    def test_all_current(self):
        code, out = self.report()
        self.assertEqual(code, 0)
        self.assertIn("Nothing to upgrade.", out)

    def test_changed_and_retired_paths_are_work(self):
        self.assertRegex(self.report(CHANGED="skills/find-docs")[1], r"changed +find-docs")
        self.assertRegex(self.report(GONE="skills/find-docs")[1], r"gone +find-docs")
        self.assertRegex(self.report(CHANGED="skills/engineering/tdd")[1], r"changed +lessons")

    def test_unreadable_is_a_failure_not_current(self):
        code, out = self.report(UNREADABLE="tailwindcss/insiders")
        self.assertEqual(code, 2)
        self.assertRegex(out, r"unreadable +tailwind-best-practices")
        code, out = self.report(down=("b",))
        self.assertEqual(code, 2)
        self.assertRegex(out, r"unreadable +b ")

    def test_versions(self):
        self.assertNotIn("behind", self.report(npm=("2.0.0-rc.1", ["0.9.0", "1.0.0", "2.0.0-rc.1"]))[1])
        self.assertRegex(self.report(npm=("0.10.0", ["0.9.0", "0.10.0"]), have="0.9.0")[1], r"behind +agent-browser +stable 0\.10\.0")

    def test_a_cleared_hold_is_work(self):
        with tempfile.TemporaryDirectory() as root:
            pin = Path(root) / "thing/.upstream/PINNED.txt"
            pin.parent.mkdir(parents=True)
            pin.write_text("Upstream: a/b c @ 1234567\nHold: a/b#1 stays at 1\n")
            with mock.patch.object(check, "pin_files", lambda: [pin]):
                self.assertRegex(self.report(CHANGED="c")[1], r"changed +thing")  # nobody has read it yet
                pin.write_text("Upstream: a/b c @ 1234567 reviewed 89abcde\nHold: a/b#1 stays at 1\n")
                self.assertRegex(self.report(CHANGED="c")[1], r"changed +thing")  # moved past what we read
                self.assertRegex(self.report(OLD="1234567")[1], r"held +thing")
                self.assertRegex(self.report(ISSUE="MERGED")[1], r"cleared +thing.*\n\n1 to look at")

    def test_a_held_program_is_not_behind_until_its_hold_clears(self):
        with tempfile.TemporaryDirectory() as root:
            pin = Path(root) / "obelisk/.upstream/PINNED.txt"
            pin.parent.mkdir(parents=True)
            pin.write_text("Upstream: a/b c @ 1234567\nHold: a/b#1 stays at 0.9.0\n\n1.0.0 and 2.0.0-rc.1 lose rows.\n")
            with mock.patch.object(check, "pin_files", lambda: [pin]):
                self.assertRegex(self.report(npm=("2.0.0", ["2.0.0"]), have="0.9.0")[1], r"behind +obelisk")  # nobody tried it
                self.assertRegex(self.report(have="0.9.0")[1], r"held +obelisk +stable 1\.0\.0")
                self.assertRegex(self.report(have="0.9.0")[1], r"behind +gh ")
                self.assertRegex(self.report(have="0.9.0", ISSUE="CLOSED")[1], r"behind +obelisk")

    def test_a_pin_it_cannot_parse_stops_it(self):
        with tempfile.TemporaryDirectory() as root:
            pin = Path(root) / "thing/.upstream/PINNED.txt"
            pin.parent.mkdir(parents=True)
            for text in ("Pinned from a/b @ 1234567\n", "Upstream: a/b c @ 1234567\nUpstream: a/b d\n", "Upstream: a/b c @ 1234567\nHold: until later\n"):
                pin.write_text(text)
                with self.assertRaises(ValueError):
                    check.read_pins([pin])


if __name__ == "__main__":
    unittest.main()
