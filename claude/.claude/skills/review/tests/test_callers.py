# The list a fresh reviewer is handed names each unchanged call of a changed definition, and says so when it finds none: a search that breaks silently reads as "no callers".
# covers: claude/.claude/skills/review/scripts/callers
"""Run the real script against small committed repositories, one per language."""

import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / "scripts" / "callers"


class CallersTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory(prefix="callers-test-")
        self.addCleanup(temporary.cleanup)
        self.repo = Path(temporary.name).resolve() / "repo"
        self.repo.mkdir()
        self.env = {"PATH": "/usr/bin:/bin:/usr/sbin:/sbin:/opt/homebrew/bin", "HOME": temporary.name,
                    "GIT_CONFIG_NOSYSTEM": "1", "GIT_CONFIG_GLOBAL": os.devnull,
                    "GIT_AUTHOR_NAME": "t", "GIT_AUTHOR_EMAIL": "t@t", "GIT_COMMITTER_NAME": "t", "GIT_COMMITTER_EMAIL": "t@t"}
        self.git("init", "-q")

    def git(self, *args):
        return subprocess.run(["git", "-C", str(self.repo), *args], env=self.env, check=True, capture_output=True, text=True).stdout

    def commit(self, files):
        for path, text in files.items():
            target = self.repo / path
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(text)
        self.git("add", "-A")
        self.git("commit", "-qm", "x")
        return self.git("rev-parse", "HEAD").strip()

    def callers(self, *args):
        return subprocess.run([sys.executable, "-I", str(SCRIPT), *args], cwd=self.repo, env=self.env, capture_output=True, text=True)

    def listed(self, base):
        result = self.callers(base)
        self.assertEqual(result.returncode, 0, result.stderr)
        return [line for line in result.stdout.split("\n") if line.startswith("- `")]

    def test_typescript_names_each_unchanged_call_and_only_those(self):
        base = self.commit({
            "src/judge.ts": "export function judge(a: number) {\n  return a > 1;\n}\n\nexport const label = (a: number) => {\n  return `${a}`;\n};\n",
            "src/control.ts": "import {judge} from './judge';\n\n// judge(1) in a comment is no call\nexport function control(x: number) {\n  return judge(x) || judge<number>(x);\n}\n",
            "src/panel.tsx": "import {label} from './judge';\nexport const Panel = () => <b>{label(2)}</b>;\n",
            "src/judge.test.ts": "judge(3);\n",
            "src/both.ts": "import {judge} from './judge';\nexport const both = () => judge(4);\n"})
        self.commit({
            "src/judge.ts": "export function judge(a: number) {\n  return a > 2;\n}\n\nexport const label = (a: number) => {\n  return `${a}`;\n};\n",
            "src/both.ts": "import {judge} from './judge';\nexport const both = () => !judge(4);\n"})
        self.assertEqual(self.listed(base), ["- `judge` (src/judge.ts): src/control.ts:5"])

    def test_a_component_and_a_deleted_line_count(self):
        base = self.commit({"a.tsx": "export function Row() {\n  log();\n  return null;\n}\n", "b.tsx": "export const List = () => <Row />;\n"})
        self.commit({"a.tsx": "export function Row() {\n  return null;\n}\n"})
        self.assertEqual(self.listed(base), ["- `Row` (a.tsx): b.tsx:1"])

    def test_go_and_python(self):
        base = self.commit({
            "run.go": "package x\n\nfunc (r *R) Resolve(a int) int {\n\treturn a\n}\n", "use.go": "package x\n\nfunc use(r *R) int { return r.Resolve(1) }\n",
            "pick.py": "def pick(a):\n    return a\n", "main.py": "from pick import pick\nprint(pick(1))\n"})
        self.commit({"run.go": "package x\n\nfunc (r *R) Resolve(a int) int {\n\treturn a + 1\n}\n", "pick.py": "def pick(a):\n    return a + 1\n"})
        self.assertEqual(self.listed(base), ["- `Resolve` (run.go): use.go:3", "- `pick` (pick.py): main.py:2"])

    def test_a_common_name_is_counted_and_an_empty_answer_says_why(self):
        base = self.commit({"m.ts": "export function run() {\n  return 1;\n}\n", "many.ts": "run();\n" * 41, "notes.md": "x\n"})
        second = self.commit({"m.ts": "export function run() {\n  return 2;\n}\n"})
        self.assertEqual(self.listed(base), ["- `run` (m.ts): 41 matches for this common name, not listed"])
        self.commit({"notes.md": "y\n"})
        result = self.callers(second)
        self.assertEqual((result.returncode, result.stdout), (0, ""))
        self.assertIn("nothing to append", result.stderr)
        self.assertNotEqual(self.callers("no-such-commit").returncode, 0)


if __name__ == "__main__":
    unittest.main()
