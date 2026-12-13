# skill-sync's metadata, Codex policy, budget ratchet, rules and document copies write only their own outputs, and invalid input writes nothing.
# covers: scripts/.local/bin/skill-sync
"""Exercise the command against temporary trees, never live skills or projects.

Every case runs a copy of the script from a temporary repository layout: the
script locates its repository three levels above itself, so the copy reads the
temporary manifest and can never reach the live one. A sentinel checkout, wired
as that manifest's destination, would receive a copy if scope selection ever
regressed; the skills-only cases assert it stays empty. The script's uv
environment is resolved once against the real uv cache, so no case needs the
network.
"""

from pathlib import Path
import json
import os
import re
import shutil
import subprocess
import tempfile
import tomllib
import unittest


SCRIPT = Path(__file__).resolve().parents[3] / "bin/skill-sync"


class SkillSyncTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        subprocess.run(["uv", "sync", "--quiet", "--script", str(SCRIPT)], check=True)
        cls.python = subprocess.run(["uv", "python", "find", "--script", str(SCRIPT)], check=True,
                                    text=True, capture_output=True).stdout.strip()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.base = Path(self.temp.name).resolve()
        self.home = self.base / "home"
        self.home.mkdir()
        self.root = self.base / "skills"
        self.root.mkdir()
        self.repo, self.script = self.install()
        self.sentinel = self.checkout("sentinel")
        self.manifest(self.repo, [(self.sentinel, "docs/standard.md")])

    def install(self):
        repo = self.base / "dotfiles"
        script = repo / "scripts/.local/bin/skill-sync"
        script.parent.mkdir(parents=True)
        script.write_bytes(SCRIPT.read_bytes())
        script.chmod(0o755)
        (repo / ".git").mkdir()
        (repo / "docs").mkdir()
        (repo / "docs/standard.md").write_text("# Standard\n\nOne rule.\n")
        return repo, script

    def checkout(self, name):
        root = self.base / name
        root.mkdir()
        (root / ".git").mkdir()
        return root

    def manifest(self, repo, destinations, source="docs/standard.md"):
        path = repo / "scripts/.local/share/dotfiles/documents.yaml"
        path.parent.mkdir(parents=True, exist_ok=True)
        lines = [f"documents:\n  - source: {source}\n    destinations:\n"]
        for root, target in destinations:
            lines.append(f"      - repo: {root}\n        path: {target}\n")
        path.write_text("".join(lines))
        return path

    def skill(self, name, header="disable-model-invocation: true", metadata=None):
        folder = self.root / name
        folder.mkdir(exist_ok=True)
        (folder / "SKILL.md").write_text(
            f"---\nname: {name}\ndescription: A fixture\n{header}\n---\nBody.\n"
        )
        if metadata is not None:
            (folder / "agents").mkdir(exist_ok=True)
            (folder / "agents/openai.yaml").write_text(metadata)
        return folder / "agents/openai.yaml"

    def run_sync(self, *args, expected=0):
        result = self.run_script(self.script, "--skills-dir", str(self.root), *args, expected=expected)
        self.assertFalse((self.sentinel / "docs/standard.md").exists(), "a skills-only run copied a document")
        return result

    def run_script(self, script, *args, expected=0):
        result = subprocess.run([self.python, str(script), *args], text=True, capture_output=True, timeout=30,
                                env={**os.environ, "HOME": str(self.home)})
        self.assertEqual(result.returncode, expected, result.stdout + result.stderr)
        return result

    def policy(self, overrides=None, manual=(), disabled=(), exclude_roots=()):
        settings = self.repo / "claude-settings.json"
        settings.write_text(json.dumps({"skillOverrides": overrides or {}}))
        config = self.repo / "codex-config.toml"
        if not config.exists():
            config.write_text('# Preserve configuration\nmodel = "fixture"\n')
        manifest = self.repo / "policy.yaml"
        # JSON is valid YAML; absolute fixture paths keep production state unreachable.
        manifest.write_text(json.dumps({
            "claude_settings": str(settings), "codex_config": str(config),
            "manual": [str(p) for p in manual],
            "disabled": [str(p) for p in disabled],
            "exclude_roots": [str(p) for p in exclude_roots],
        }))
        return manifest, config

    def test_global_overrides_and_codex_manual_policy(self):
        manual = self.skill("manual", "")
        by_header = self.skill("header", "disable-model-invocation: true")
        codex_only = self.skill("codex-only", "")
        automatic = self.skill("automatic", "")
        manifest, config = self.policy(
            {"manual": "user-invocable-only", "header": "on", "automatic": "name-only"},
            manual=[codex_only.parent.parent / "SKILL.md"],
        )
        before = config.read_bytes()
        self.run_sync("--policy", str(manifest), "--check", expected=1)
        self.assertEqual(config.read_bytes(), before)
        self.assertFalse(manual.exists())
        self.run_sync("--policy", str(manifest))
        for path in (manual, by_header, codex_only):
            self.assertIn("allow_implicit_invocation: false", path.read_text())
        self.assertFalse(automatic.exists())
        self.run_sync("--policy", str(manifest), "--check")
        # Removing a shared-skill override returns to its header's automatic default.
        self.policy()
        self.run_sync("--policy", str(manifest))
        for path in (manual, codex_only):
            self.assertIn("allow_implicit_invocation: true", path.read_text())
        self.assertIn("allow_implicit_invocation: false", by_header.read_text())

    def budgeted_skill(self, name, words, description="A fixture", header=""):
        folder = self.root / name
        folder.mkdir(exist_ok=True)
        body = " ".join(["word"] * words)
        (folder / "SKILL.md").write_text(
            f"---\nname: {name}\ndescription: {description}\n{header}\n---\n{body}\n"
        )
        return folder / "SKILL.md"

    def budget(self, skills=None):
        path = self.repo / "budget.yaml"
        path.write_text(json.dumps({"body_words": 10, "description_words": {"model": 5, "manual": 3},
                                    "skills": skills or {}}))
        return path

    def test_budget_records_new_skills_and_ratchets_down_never_up(self):
        self.budgeted_skill("fits", 10)
        skill = self.budgeted_skill("big", 30)
        budget = self.budget({"big": {"body": 30, "total": 30}, "gone": {"body": 5, "total": 5}})
        self.run_sync("--budget", str(budget), "--check", expected=1)
        self.run_sync("--budget", str(budget))
        self.assertEqual(self.read_records(budget),
                         {"big": {"body": 30, "total": 30}, "fits": {"body": 10, "total": 10}})
        skill.write_text(skill.read_text().replace("word ", "", 5))
        self.run_sync("--budget", str(budget))
        self.assertEqual(self.read_records(budget)["big"], {"body": 25, "total": 25})
        skill.write_text(skill.read_text() + " word")
        result = self.run_sync("--budget", str(budget), expected=1)
        self.assertIn("body 26 words, over its recorded 25", result.stdout)
        self.assertEqual(self.read_records(budget)["big"], {"body": 25, "total": 25})
        self.budgeted_skill("fits", 11)
        result = self.run_sync("--budget", str(budget), expected=1)
        self.assertIn("over its recorded 10", result.stdout, "a skill under the ceiling is held to its record too")

    def test_budget_limits_descriptions_and_audits_what_it_does_not_own(self):
        self.budgeted_skill("auto", 1, "five words are fine here")
        self.budgeted_skill("label", 1, "four is too many", "disable-model-invocation: true")
        self.budgeted_skill("long", 11)
        self.budgeted_skill("managed", 99, "a description far past every limit set")
        (self.repo / "claude/.agents").mkdir(parents=True)
        (self.repo / "claude/.agents/.skill-lock.json").write_text(json.dumps({"skills": {"managed": {}}}))
        linked = self.base / "elsewhere/linked"
        linked.mkdir(parents=True)
        (linked / "SKILL.md").write_text("---\nname: linked\ndescription: one two three four five six\n---\n"
                                         + "word " * 99)
        (self.root / "linked").symlink_to(linked)
        result = self.run_sync("--budget", str(self.budget()), expected=1)
        problems = [line for line in result.stdout.splitlines() if line.startswith("over budget:")]
        self.assertEqual(len(problems), 2, result.stdout)
        self.assertTrue(any("label/SKILL.md" in line for line in problems), result.stdout)
        self.assertTrue(any("long/SKILL.md" in line for line in problems), result.stdout)

    def read_records(self, path):
        # Records stay in flow style, quoted or not; no YAML parser outside uv.
        pattern = r'"?([\w-]+)"?:\s*\{\s*"?body"?:\s*(\d+),\s*"?total"?:\s*(\d+)\s*\}'
        return {name: {"body": int(body), "total": int(total)}
                for name, body, total in re.findall(pattern, path.read_text())}

    def test_cloud_exclusions_preserve_namesakes_and_refresh_inventory(self):
        personal = self.skill("creator", "")
        cache = self.base / "synced"
        cloud = cache / "account-a" / "creator" / "SKILL.md"
        cloud.parent.mkdir(parents=True)
        cloud.write_text("---\nname: creator\n---\nCloud body\n")
        manifest, config = self.policy(exclude_roots=[cache])
        self.run_sync("--policy", str(manifest))
        entries = tomllib.loads(config.read_text())["skills"]["config"]
        self.assertEqual(entries, [{"path": str(cloud), "enabled": False}])
        self.assertFalse(personal.exists())
        self.assertIn('# Preserve configuration\nmodel = "fixture"', config.read_text())
        stamp = config.stat().st_mtime_ns
        self.run_sync("--policy", str(manifest))
        self.assertEqual(stamp, config.stat().st_mtime_ns)
        cloud.unlink()
        new = cache / "account-b" / "new" / "SKILL.md"
        new.parent.mkdir(parents=True)
        new.write_text("---\nname: new\n---\n")
        self.run_sync("--policy", str(manifest), "--check", expected=1)
        self.run_sync("--policy", str(manifest))
        entries = tomllib.loads(config.read_text())["skills"]["config"]
        self.assertEqual(entries, [{"path": str(new), "enabled": False}])

    def test_policy_validation_precedes_all_writes(self):
        pending = self.skill("pending")
        source = pending.parent.parent / "SKILL.md"
        manifest, config = self.policy(manual=[source], disabled=[source])
        before = config.read_bytes()
        self.run_sync("--policy", str(manifest), expected=2)
        self.assertFalse(pending.exists())
        self.assertEqual(config.read_bytes(), before)
        self.policy({"pending": "invalid"})
        self.run_sync("--policy", str(manifest), expected=2)
        self.assertFalse(pending.exists())
        self.policy()
        config.write_text(before.decode() + "# BEGIN skill-sync generated exclusions\n")
        self.run_sync("--policy", str(manifest), expected=2)
        self.assertFalse(pending.exists())
        config.write_bytes(before)
        # A frontmatter boolean written as a string.
        invalid = self.skill("z-invalid", 'disable-model-invocation: "true"')
        self.run_sync(expected=2)
        self.assertFalse(pending.exists())
        self.assertFalse(invalid.exists())
        # A dangling agents link: nothing is created at its target.
        shutil.rmtree(invalid.parent.parent)
        missing = self.base / "missing-agents"
        pending.parent.symlink_to(missing, target_is_directory=True)
        self.run_sync(expected=2)
        self.assertFalse(missing.exists())

    def test_default_policy_is_loaded_but_explicit_scopes_are_isolated(self):
        metadata = self.skill("manual", "")
        manifest, config = self.policy({"manual": "user-invocable-only"})
        default = self.repo / "scripts/.local/share/dotfiles/skill-policy.yaml"
        default.write_bytes(manifest.read_bytes())
        root = self.repo / "claude/.claude/skills"
        root.parent.mkdir(parents=True)
        root.symlink_to(self.root, target_is_directory=True)
        (self.repo / ".claude/skills").mkdir(parents=True)
        (self.repo / "scripts/.local/share/dotfiles/planlab-skills").mkdir(parents=True)
        original = config.read_bytes()
        self.run_sync()
        self.assertFalse(metadata.exists())
        self.assertEqual(config.read_bytes(), original)
        result = self.run_script(self.script)
        self.assertIn("1 skills checked; 1 metadata files updated", result.stdout)
        self.assertIn("1 documents audited; 1 external drift.", result.stdout)
        self.assertIn("external drift:", result.stdout)
        self.assertIn("allow_implicit_invocation: false", metadata.read_text())
        self.assertFalse((self.sentinel / "docs/standard.md").exists(),
                         "an unscoped run must not mutate external checkouts")
        check = self.run_script(self.script, "--check")
        self.assertIn("external drift:", check.stdout)
        self.run_script(self.script, "--documents", "--check", expected=1)
        docs = self.run_script(self.script, "--documents")
        self.assertIn("1 documents checked; 1 copies updated.", docs.stdout)
        self.assertTrue((self.sentinel / "docs/standard.md").exists())
        self.run_script(self.script, "--documents", "--check")
        self.run_script(self.script, "--check")

    def test_check_apply_reenable_and_idempotency(self):
        manual = self.skill("manual")
        automatic = self.skill("automatic", "")
        self.run_sync("--check", expected=1)
        self.assertFalse(manual.parent.exists())
        source = manual.parent.parent / "SKILL.md"
        original = source.read_bytes()
        self.run_sync()
        self.assertIn("allow_implicit_invocation: false", manual.read_text())
        self.assertFalse(automatic.exists())
        self.assertEqual(source.read_bytes(), original)
        stamp = manual.stat().st_mtime_ns
        self.run_sync()
        self.run_sync("--check")
        self.assertEqual(manual.stat().st_mtime_ns, stamp)
        self.skill("manual", "")
        self.run_sync("--check", expected=1)
        self.run_sync()
        self.assertIn("allow_implicit_invocation: true", manual.read_text())
        self.run_sync("--check")

    def test_external_links_are_reported_and_preserved(self):
        external = self.base / "external"
        external.mkdir()
        (external / "SKILL.md").write_text(
            "---\nname: linked\ndisable-model-invocation: true\n---\n"
        )
        link = self.root / "linked"
        link.symlink_to(external, target_is_directory=True)
        alias = self.root / "same-folder"
        alias.symlink_to(external, target_is_directory=True)
        # Metadata that is itself a link is written at its target too.
        linked = self.skill("manual")
        linked.parent.mkdir()
        target = self.base / "metadata.yaml"
        target.write_text("interface: {display_name: Original}\n")
        linked.symlink_to(target)
        result = self.run_sync()
        self.assertIn("[external:", result.stdout)
        self.assertIn("2 skills checked; 2 metadata", result.stdout)
        self.assertTrue(link.is_symlink())
        self.assertIn("allow_implicit_invocation: false",
                      (external / "agents/openai.yaml").read_text())
        self.assertTrue(linked.is_symlink())
        self.assertIn("allow_implicit_invocation: false", target.read_text())
        self.run_sync("--check")

    def test_documents_scope_copies_verbatim(self):
        repo, script = self.repo, self.script
        target = self.checkout("project")
        manifest = self.manifest(repo, [(target, "docs/nested/standard.md")])
        copy = target / "docs/nested/standard.md"
        self.run_script(script, "--documents", str(manifest), "--check", expected=1)
        self.assertFalse(copy.parent.exists())
        self.run_script(script, "--documents", str(manifest))
        self.assertEqual(copy.read_bytes(), (repo / "docs/standard.md").read_bytes())
        stamp = copy.stat().st_mtime_ns
        self.run_script(script, "--documents", str(manifest))
        self.run_script(script, "--documents", str(manifest), "--check")
        self.assertEqual(copy.stat().st_mtime_ns, stamp)
        copy.write_text("edited locally\n")
        self.run_script(script, "--documents", str(manifest), "--check", expected=1)
        self.run_script(script, "--documents", str(manifest))
        self.assertEqual(copy.read_text(), "# Standard\n\nOne rule.\n")

    def test_absent_checkout_is_skipped_while_present_ones_sync(self):
        repo, script = self.repo, self.script
        present = self.checkout("present")
        absent = self.base / "absent"
        manifest = self.manifest(repo, [(absent, "docs/standard.md"), (present, "docs/standard.md")])
        result = self.run_script(script, "--documents", str(manifest))
        self.assertIn(f"skipped {absent}: checkout absent", result.stdout)
        self.assertTrue((present / "docs/standard.md").exists())
        self.assertFalse(absent.exists())
        self.run_script(script, "--documents", str(manifest), "--check")

    def test_behind_checkout_already_synced_on_upstream_is_skipped(self):
        repo, script = self.repo, self.script
        origin = self.base / "origin.git"
        work = self.base / "work"
        env = {
            **os.environ,
            "GIT_AUTHOR_NAME": "Test", "GIT_AUTHOR_EMAIL": "test@example.com",
            "GIT_COMMITTER_NAME": "Test", "GIT_COMMITTER_EMAIL": "test@example.com",
        }
        subprocess.run(["git", "init", "--bare", "-b", "main", str(origin)], check=True, capture_output=True)
        subprocess.run(["git", "clone", str(origin), str(work)], check=True, capture_output=True)
        (work / "docs").mkdir()
        (work / "docs/standard.md").write_text("# Standard\n\nOld rule.\n")
        subprocess.run(["git", "-C", str(work), "add", "docs/standard.md"], check=True, env=env)
        subprocess.run(["git", "-C", str(work), "commit", "-m", "old"], check=True, env=env, capture_output=True)
        subprocess.run(["git", "-C", str(work), "push", "-u", "origin", "main"], check=True, capture_output=True)
        # Land the updated standard on origin/main, leaving local main behind.
        other = self.base / "other"
        subprocess.run(["git", "clone", str(origin), str(other)], check=True, capture_output=True)
        (other / "docs/standard.md").write_bytes((repo / "docs/standard.md").read_bytes())
        subprocess.run(["git", "-C", str(other), "add", "docs/standard.md"], check=True, env=env)
        subprocess.run(["git", "-C", str(other), "commit", "-m", "new"], check=True, env=env, capture_output=True)
        subprocess.run(["git", "-C", str(other), "push"], check=True, capture_output=True)
        subprocess.run(["git", "-C", str(work), "fetch", "origin"], check=True, capture_output=True)

        manifest = self.manifest(repo, [(work, "docs/standard.md")])
        result = self.run_script(script, "--documents", str(manifest))
        self.assertIn("already synced on origin/main", result.stdout)
        self.assertEqual((work / "docs/standard.md").read_text(), "# Standard\n\nOld rule.\n",
                         "behind checkout must not be dirtied when upstream already matches")
        self.run_script(script, "--documents", str(manifest), "--check")

    def test_invalid_manifest_aborts_every_job_before_writes(self):
        repo, script = self.repo, self.script
        skills = repo / "claude/.claude/skills"
        (skills / "manual").mkdir(parents=True)
        (skills / "manual/SKILL.md").write_text("---\nname: manual\ndisable-model-invocation: true\n---\n")
        metadata = skills / "manual/agents/openai.yaml"
        target = self.checkout("project")
        bad = [
            [(target, "../escape.md")],
            [(target, "/tmp/absolute.md")],
        ]
        for destinations in bad:
            manifest = self.manifest(repo, destinations)
            self.run_script(script, "--skills-dir", str(skills), "--documents", str(manifest), expected=2)
            self.assertFalse(metadata.exists())
            self.assertFalse((target / "docs/standard.md").exists())
        (target / "docs").mkdir()
        link = target / "docs/standard.md"
        link.symlink_to(repo / "docs/standard.md")
        manifest = self.manifest(repo, [(target, "docs/standard.md")])
        self.run_script(script, "--documents", str(manifest), expected=2)
        self.assertTrue(link.is_symlink())

    def test_rules_project_to_symlinks_full_files_and_marked_blocks(self):
        repo, script = self.repo, self.script
        rules_dir = repo / "agents/.agents/rules"
        rules_dir.mkdir(parents=True)
        (rules_dir / "a.md").write_text("Rule A.\n")
        (rules_dir / "b.md").write_text("Rule B.\n")
        scoped_dir = repo / "scripts/.local/share/dotfiles/planlab-rules"
        scoped_dir.mkdir(parents=True)
        (scoped_dir / "scoped.md").write_text("Scoped rule.\n")
        claude_dir = repo / "claude/.claude/rules"
        claude_dir.mkdir(parents=True)
        # Pre-existing plain file replaced by symlink; stale rule removed.
        (claude_dir / "a.md").write_text("stale copy\n")
        (claude_dir / "retired.md").write_text("old\n")
        codex_file = repo / "codex/.codex/AGENTS.md"
        codex_file.parent.mkdir(parents=True)
        codex_file.write_text(
            "<!-- BEGIN skill-sync generated rules -->\nold\n<!-- END skill-sync generated rules -->\n\n"
            "Local tail stays.\n"
        )
        manifest = repo / "scripts/.local/share/dotfiles/rules.yaml"
        manifest.write_text(json.dumps({
            "source_dir": "agents/.agents/rules",
            "targets": {
                "claude": {"symlink_dir": "claude/.claude/rules", "rules": ["a.md", "b.md"]},
                "agy": {"file": "agy/.gemini/config/AGENTS.md", "rules": ["a.md", "b.md"]},
                "codex": {"file": "codex/.codex/AGENTS.md", "rules": ["a.md"]},
                "scoped": {
                    "source_dir": "scripts/.local/share/dotfiles/planlab-rules",
                    "file": "scripts/.local/share/dotfiles/scoped/AGENTS.md",
                    "rules": ["scoped.md"],
                },
            },
        }))
        self.run_script(script, "--rules", str(manifest), "--check", expected=1)
        self.assertTrue((claude_dir / "retired.md").exists())
        self.run_script(script, "--rules", str(manifest))
        for name in ("a.md", "b.md"):
            link = claude_dir / name
            self.assertTrue(link.is_symlink())
            self.assertEqual(os.readlink(link), f"../../../agents/.agents/rules/{name}")
        self.assertFalse((claude_dir / "retired.md").exists())
        agy_text = (repo / "agy/.gemini/config/AGENTS.md").read_text()
        self.assertIn("Rule A.\n\nRule B.\n", agy_text)
        self.assertNotIn("Scoped rule.", agy_text)
        self.assertIn("Scoped rule.", (repo / "scripts/.local/share/dotfiles/scoped/AGENTS.md").read_text())
        codex_text = codex_file.read_text()
        self.assertIn("Rule A.", codex_text)
        self.assertNotIn("Rule B.", codex_text)
        self.assertIn("Local tail stays.\n", codex_text)
        self.run_script(script, "--rules", str(manifest), "--check")
        # Editing canonical source causes drift on rendered files until resynced.
        (rules_dir / "a.md").write_text("Rule A revised.\n")
        self.run_script(script, "--rules", str(manifest), "--check", expected=1)
        self.run_script(script, "--rules", str(manifest))
        self.assertIn("Rule A revised.", codex_file.read_text())
        self.assertIn("Rule A revised.", (repo / "agy/.gemini/config/AGENTS.md").read_text())
        self.run_script(script, "--rules", str(manifest), "--check")


if __name__ == "__main__":
    unittest.main()
