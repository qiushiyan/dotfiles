#!/usr/bin/env python3
# Which model answers a name or a job, and that a moved default leaves nothing behind unseen.
# covers: scripts/.local/bin/models scripts/.local/share/dotfiles/models.toml tabtype/.config/tabtype/* claude-steps/.config/claude-steps/config.toml claude/.claude/skills/* claude/.claude/hooks/pr-stage-check.py docs/* twin/.config/twin/codex/shared.toml twin/.config/twin/agy/shared.json pi/.config/pi/fleet.json claude/.claude/settings.json CLAUDE.md

import contextlib
import importlib.machinery
import importlib.util
import io
import json
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

REPO = Path(__file__).resolve().parents[5]
BIN = REPO / "scripts/.local/bin/models"
loader = importlib.machinery.SourceFileLoader("models_cli", str(BIN))
models = importlib.util.module_from_spec(importlib.util.spec_from_loader("models_cli", loader))
loader.exec_module(models)

FILE = """
[voices]
opus  = "claude:claude-opus-5-6"
fable = "claude:claude-fable-5-2"
astra = "codex:gpt-6.3-astra:high"
neon  = "agy:gemini-4-neon:high"
[jobs]
consult = ["opus", "astra"]
review = ["astra", "opus"]
build = ["opus", "astra"]
delegate = ["astra"]
[defaults]
claude = "opus"
codex  = "astra"
agy    = "neon"
"""


class Sandbox(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.home = Path(scratch.name).resolve()
        self.root = self.home / "dotfiles"
        self.project = self.home / "dev/app"
        self.write(models.SOURCE, FILE)
        self.write("claude/.claude/settings.json", json.dumps(
            {"model": "opus", "modelSettings": {"claude-opus-5-6": {}, "claude-fable-5-2": {}}}))
        self.write("twin/.config/twin/codex/shared.toml", 'model = "gpt-6.3-astra"\n')
        self.write("pi/.config/pi/fleet.json", '{"defaultModel": "gpt-6.3-astra"}')
        self.write("twin/.config/twin/agy/shared.json", '{"model": "Gemini 4 Neon (High)"}')
        self.write("tabtype/.config/tabtype/config.toml", self.keys(
            **{"consult-design": "Agreeing. Now run a consult. Settle the design."}))
        self.write("claude-steps/.config/claude-steps/config.toml",
                   'snippets = ["~/dev/app/.tabtype.toml", "~/dev/gone/.tabtype.local.toml"]')
        self.project.mkdir(parents=True)
        self.git(self.root, "init", "-q")

    def write(self, name, text, base=None):
        path = (base or self.root) / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)

    def keys(self, **snippets):
        return "".join(f'[[snippets]]\nkey = "{k}"\nexpand = """{v}"""\n' for k, v in snippets.items())

    def git(self, where, *args):
        subprocess.run(["git", "-C", where, *args], check=True, capture_output=True,
                       env={"HOME": str(self.home), "PATH": "/opt/homebrew/bin:/usr/bin:/bin",
                            "GIT_CONFIG_SYSTEM": "/dev/null"})

    def edit(self, old, new):
        path = self.root / models.SOURCE
        self.assertIn(old, path.read_text())
        path.write_text(path.read_text().replace(old, new))
        return models.Models(self.root)

    def check(self, fix=False):
        self.git(self.root, "add", "-A")
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            code = models.check(models.Models(self.root), self.root, self.home, fix)
        return code, out.getvalue()


class Choosing(Sandbox):
    def test_the_reviewer_is_from_another_provider_than_the_author(self):
        m = models.Models(self.root)
        for author, reviewer in [("opus", "astra"), ("fable", "astra"), ("astra", "opus"),
                                 ("codex", "opus")]:
            self.assertEqual(m.pick("review", author), reviewer, author)
        self.assertEqual(m.pick("consult", "astra"), "opus")
        with self.assertRaisesRegex(models.Refused, "--author"):
            m.pick("review")
        with self.assertRaises(models.Refused):
            m.pick("review", "opsu")
        with self.assertRaises(models.Refused):  # a guess here lets a model review its own work
            m.pick("review", "unknown")

    def test_a_new_model_as_the_only_reviewer_reviews_everyone(self):
        m = self.edit('neon  = "agy', 'nova = "codex:gpt-7-nova:high"\nneon  = "agy')
        m = self.edit('review = ["astra", "opus"]', 'review = ["nova"]')
        self.assertEqual({m.pick("review", a) for a in ("opus", "astra", "nova", None)}, {"nova"})
        self.assertEqual(m.opens("nova"), "--cli codex --model gpt-7-nova --effort high")
        self.assertEqual(m.opens("astra"), "--cli codex")

    def test_the_flags_open_the_model_they_stand_for_whatever_the_defaults(self):
        self.edit('neon  = "agy', 'sol = "codex:gpt-6.2-sol:xhigh"\nneon  = "agy')
        self.edit('codex  = "astra"', 'codex  = "sol"')
        m = self.edit('claude = "opus"', 'claude = "fable"')
        spec = importlib.util.spec_from_loader("start", importlib.machinery.SourceFileLoader(
            "start", str(REPO / "scripts/.local/bin/start-session")))
        start = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(start)
        def launched(name):
            flags = m.opens(name)
            args = dict(cli="x", model=None, effort=None, driver=False)
            words = [] if flags.startswith("(") else flags.split()
            args.update({k.lstrip("-"): v for k, v in zip(words[::2], words[1::2])})
            return " ".join(start.launch_args(models.argparse.Namespace(**args)))
        self.assertEqual(launched("astra"), "astra --long --")
        self.assertEqual(launched("sol"), "cx --model gpt-6.2-sol -c model_reasoning_effort=xhigh --")
        self.assertEqual(launched("opus"), "x --model claude-opus-5-6 --")
        self.assertEqual(launched("fable"), "x --")

    def test_a_vendor_word_means_the_model_its_cli_defaults_to(self):
        m = models.Models(self.root)
        self.assertEqual([m.pick(w) for w in ("claude", "codex", "gemini", "agy")], ["opus", "astra", "neon", "neon"])
        self.assertEqual(m.pick("review", "claude"), "astra")

    def test_the_builder_is_the_plans_to_pick(self):
        for args in (["with", "build"], ["voice", "build", "--author", "opus"]):
            r = subprocess.run([BIN, *args], capture_output=True, text=True)
            self.assertEqual((r.returncode, r.stdout), (2, ""), args)
            self.assertIn("per task", r.stderr)

    def test_a_voice_without_an_id_is_refused(self):
        with self.assertRaisesRegex(models.Refused, "astra"):
            self.edit("codex:gpt-6.3-astra:high", "codex::high")

    def test_a_consultant_swap_leaves_the_reviewers_alone(self):
        m = self.edit('consult = ["opus", "astra"]', 'consult = ["fable", "astra"]')
        self.assertEqual([m.pick("review", a) for a in ("opus", "astra")], ["astra", "opus"])
        self.assertEqual(m.pick("consult", "opus"), "astra")

    def test_a_job_for_an_undefined_model_is_refused(self):
        with self.assertRaisesRegex(models.Refused, "nova"):
            self.edit('review = ["astra", "opus"]', 'review = ["nova"]')

    def test_a_failed_lookup_prints_nothing_to_dispatch_on(self):
        cli = self.root / BIN.relative_to(REPO)  # reads the models.toml beside it, not the live one
        cli.parent.mkdir(parents=True)
        shutil.copy(BIN, cli)
        for args in (["with", "nope"], ["voice", "review"], ["with", "review"]):
            r = subprocess.run([cli, *args], capture_output=True, text=True)
            self.assertEqual((r.returncode, r.stdout), (2, ""), args)


class Checking(Sandbox):
    # The places two hand sweeps missed on 2026-12-22, and the unnamed starts
    # that changed model without anyone being told.
    def test_what_the_hand_sweeps_missed(self):
        self.write("claude/.claude/skills/strategic-review/SKILL.md", "Default to Fable. Ask it to break the fix.")
        self.write("claude/.claude/skills/drive/NEXT.md", "Fable and Astra review the notes before it publishes.")
        self.write(".tabtype.toml", self.keys(**{
            "batch-notes": "Write the notes.\n\nThen run a consult with fable and astra on the notes."}), self.project)
        self.write(".tabtype.local.toml", self.keys(**{
            "recap": "Consults run with both opus and astra.",
            "verify": "/review fable full review. Then stop.",
            "closeout": "Run a review with astra through the review skill."}), self.project)
        code, out = self.check()
        self.assertEqual(code, 1)
        for place in ("strategic-review/SKILL.md", "drive/NEXT.md", "[batch-notes]", "[recap]", "[verify]", "[closeout]"):
            self.assertRegex(out, rf"names a model[^\n]*{models.re.escape(place)}")

    def test_unnamed_starts_are_listed_and_neighbours_are_not(self):
        self.write("claude/.claude/skills/write-spec/SKILL.md", "Otherwise open a fresh `/consult` on the spec.")
        self.write(".tabtype.toml", self.keys(**{
            "docs": "Run a consult round on the docs.",
            "notes": "Write each note.\n\nPublish. Then run a consult on the notes, one round.",
            "branch": "Review this branch through the review skill.",
            "peer-consult": "Read consult/PEER.md and run its discuss route with the neighbour pane.",
            "peer-review": "Read consult/PEER.md and run its review route with the neighbour pane.",
            "brief": "I'm going to run /strategic-review on this PR. Write that reviewer a brief."}), self.project)
        code, out = self.check()
        self.assertEqual(code, 0, out)
        consult, review = out.split("review: ")[0], out.split("review: ")[1]
        for place in ("write-spec", "[docs]", "[notes]", "[consult-design]"):
            self.assertIn(place, consult)
        self.assertIn("[branch]", review)
        for place in ("peer-", "[brief]"):
            self.assertNotIn(place, out)

    def test_a_release_updates_the_settings_and_reports_stale_ids(self):
        self.write("docs/guide.md", "Run `codex exec -m gpt-6.3-astra`.")
        self.write("docs/2026-12-01-study.md", "gpt-6.3-astra won, then a consult with fable.")
        self.write("claude/.claude/skills/x/EVIDENCE.md", "claude-opus-5-5 did it. Default to Fable.")
        self.edit("gpt-6.3-astra", "gpt-6.4-astra")
        self.edit("claude-opus-5-6", "claude-opus-5-7")
        code, out = self.check(fix=True)
        self.assertEqual(code, 1)
        self.assertIn('"gpt-6.4-astra"', (self.root / "twin/.config/twin/codex/shared.toml").read_text())
        self.assertIn('"gpt-6.4-astra"', (self.root / "pi/.config/pi/fleet.json").read_text())
        self.assertIn("no effort for claude-opus-5-7", out)
        self.assertIn("docs/guide.md: gpt-6.3-astra", out)
        self.assertNotIn("study", out)
        self.assertNotIn("EVIDENCE", out)

    def test_the_gemini_settings_take_the_release_and_effort(self):
        self.edit("gemini-4-neon:high", "gemini-5-neon:xhigh")
        self.check(fix=True)
        self.assertIn('"Gemini 5 Neon (Xhigh)"', (self.root / "twin/.config/twin/agy/shared.json").read_text())

    def test_a_hook_a_driver_page_and_what_a_consult_change_reaches_are_listed(self):
        self.write("claude/.claude/hooks/gate.py", 'ITEM = "- Review: `/review` for multi-module logic"')
        self.write("claude/.claude/skills/drive/APP.md", "drive open sr-x <reviewer flags> --goal g")
        self.write("claude/.claude/skills/drive/SKILL.md", "- **pool** (heavy; Opus builds, Astra reviews): ready")
        code, out = self.check()
        self.assertIn("  claude/.claude/hooks/gate.py", out)
        self.assertIn("  claude/.claude/skills/drive/APP.md", out)
        self.assertRegex(out, r"names a model[^\n]*drive/SKILL.md")
        self.assertIn("strategic review's fixes: opus for astra's, astra for opus's", out)

    def test_a_strategic_fix_is_the_reviewers_work(self):
        self.edit('neon  = "agy', 'nova = "codex:gpt-7-nova:high"\nneon  = "agy')
        self.assertIn("fixes: opus for nova's\n", self.with_jobs('["nova"]', '["opus", "astra"]'))
        self.assertIn("fixes: opus for astra's\n", self.with_jobs('["astra", "opus"]', '["opus"]'))

    def with_jobs(self, review, build):
        path = self.root / models.SOURCE
        text = models.re.sub(r"review = .*", f"review = {review}", path.read_text())
        path.write_text(models.re.sub(r"build = .*", f"build = {build}", text))
        return self.check()[1]

    def test_starts_this_repository_has_worn(self):
        self.write("claude/.claude/skills/drive/OLD.md", "drive open sr-summary-decisions --cli codex --goal 'Review #1'")
        self.write("claude/.claude/skills/drive/PLAN.md", "- **4** (light): Opus builds (UI), Astra reviews. …")
        self.write(".claude/skills/local/SKILL.md", "Run a consult on the palette.")
        self.write("claude/.claude/skills/prompt-engineering/GUIDE.md", "Say `run a consult`, not how.")
        _, out = self.check()
        for place in ("  claude/.claude/skills/drive/OLD.md", "  .claude/skills/local/SKILL.md"):
            self.assertIn(place, out)
        self.assertRegex(out, r"names a model[^\n]*drive/PLAN.md")
        self.assertNotIn("prompt-engineering", out)

    def test_an_absent_project_and_old_worktrees_are_said(self):
        self.write(".tabtype.toml", self.keys(v="Run a review with astra through the review skill."), self.project)
        self.git(self.project, "init", "-q")
        self.git(self.project, "add", "-A")
        self.git(self.project, "-c", "user.name=t", "-c", "user.email=t@t", "commit", "-qm", "old")
        self.git(self.project, "worktree", "add", "-q", str(self.home / "wt"), "-b", "old")
        self.write(".tabtype.toml", self.keys(v="Run a review through the review skill."), self.project)
        code, out = self.check()
        self.assertEqual(code, 0, out)
        self.assertIn("1 worktrees of ~/dev/app still name models", out)
        self.assertIn("~/dev/gone is not on this machine", out)


class ThisCheckout(unittest.TestCase):
    def test_nothing_here_names_a_model_or_holds_an_id(self):
        with tempfile.TemporaryDirectory() as home:  # no projects: this repository's own text
            m = models.Models(REPO)
            wrong = [*models.check_pins(m, REPO, Path(home), False), *models.survey(m, REPO, Path(home))[1]]
        self.assertEqual(wrong, [])


if __name__ == "__main__":
    unittest.main()
