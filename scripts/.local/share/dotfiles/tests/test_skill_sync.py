"""Exercise the command against temporary trees, never live skills or projects.

Every case runs a copy of the script from a temporary repository layout: the
script locates its repository three levels above itself, so the copy reads the
temporary manifest and can never reach the live one. A sentinel checkout, wired
as that manifest's destination, would receive a copy if scope selection ever
regressed; the skills-only cases assert it stays empty.
"""

from pathlib import Path
import json
import os
import re
import subprocess
import tempfile
import tomllib
import unittest


SCRIPT = Path(__file__).resolve().parents[3] / "bin/skill-sync"


class SkillSyncTest(unittest.TestCase):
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

    def checkout(self, name, git=True):
        root = self.base / name
        root.mkdir()
        if git:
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
        result = subprocess.run([str(script), *args], text=True, capture_output=True, timeout=30,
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

    def test_budget_counts_companions_so_moving_text_is_not_a_cut(self):
        skill = self.budgeted_skill("moved", 20)
        budget = self.budget({"moved": {"body": 20, "total": 20}})
        skill.write_text(skill.read_text().replace("word ", "", 10))
        (skill.parent / "MORE.md").write_text("word " * 11)
        (skill.parent / "EVIDENCE.md").write_text("word " * 500)
        (skill.parent / "DESIGN.md").write_text("word " * 500)
        result = self.run_sync("--budget", str(budget), expected=1)
        self.assertIn("body and companions 21 words, over its recorded 20", result.stdout)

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
        self.assertIn("label/SKILL.md: description is 4 words; a manual-invoked skill's limit is 3", result.stdout)
        self.assertIn("long/SKILL.md: a new skill's body is 11 words, over the 10-word budget", result.stdout)
        self.assertIn("audit: managed (managed upstream): description is 7 words", result.stdout)
        self.assertIn("audit: linked (linked from its project): description is 6 words", result.stdout)
        self.assertIn("audit: descriptions the model sees each turn: 20 words", result.stdout)

    def lessons_budget(self, files=None):
        self.budgeted_skill("fits", 1)
        root = self.repo / "lessons/.config/lessons"
        (root / "design").mkdir(parents=True, exist_ok=True)
        (root / ".upstream").mkdir(exist_ok=True)
        path = self.repo / "budget.yaml"
        path.write_text(json.dumps({"body_words": 10, "description_words": {"model": 5, "manual": 3},
                                    "skills": {}, "lessons": {"root": "lessons/.config/lessons",
                                                              "files": files or {}}}))
        return root, path

    def test_lessons_record_new_files_and_ratchet_down_never_up(self):
        root, budget = self.lessons_budget({"design/lens.md": 20, "gone.md": 4})
        (root / "design/lens.md").write_text("word " * 20)
        (root / "README.md").write_text("word " * 7)
        (root / ".upstream/SKILL.md").write_text("word " * 900)
        result = self.run_sync("--budget", str(budget))
        self.assertIn("owned skills and 2 lessons budgeted", result.stdout)
        self.assertEqual(self.read_lessons(budget), {"design/lens.md": 20, "README.md": 7})
        (root / "design/lens.md").write_text("word " * 15)
        self.run_sync("--budget", str(budget))
        self.assertEqual(self.read_lessons(budget)["design/lens.md"], 15)
        (root / "design/lens.md").write_text("word " * 16)
        result = self.run_sync("--budget", str(budget), expected=1)
        self.assertIn("lessons/.config/lessons/design/lens.md: 16 words, over its recorded 15", result.stdout)
        self.assertEqual(self.read_lessons(budget)["design/lens.md"], 15, "growth never raises a record")

    def test_lessons_section_is_validated_before_any_write(self):
        root, budget = self.lessons_budget()
        budget.write_text(budget.read_text().replace('"files": {}', '"files": {"a.md": "ten"}'))
        before = budget.read_bytes()
        result = self.run_sync("--budget", str(budget), expected=2)
        self.assertIn("lessons is {root:", result.stderr)
        self.assertEqual(budget.read_bytes(), before)

    def read_lessons(self, path):
        section = re.split(r'"?lessons"?:', path.read_text(), maxsplit=1)[1]
        return {name: int(words) for name, words in re.findall(r'"?([\w./-]+\.md)"?:\s*(\d+)', section)}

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

    def test_runtime_metadata_reapplied_without_changing_vendor_body(self):
        self.skill("personal", "")
        runtime = self.home / ".codex/skills/.system/imagegen"
        runtime.mkdir(parents=True)
        source = runtime / "SKILL.md"
        source.write_text("---\nname: imagegen\n---\nVendor body\n")
        metadata = runtime / "agents/openai.yaml"
        metadata.parent.mkdir()
        vendor = 'interface: {display_name: "Image generation"}\n'
        metadata.write_text(vendor)
        manifest, _ = self.policy(manual=["~/.codex/skills/.system/imagegen/SKILL.md"])
        self.run_sync("--policy", str(manifest))
        self.assertIn("allow_implicit_invocation: false", metadata.read_text())
        metadata.write_text(vendor)  # Simulate a runtime reinstall.
        self.run_sync("--policy", str(manifest), "--check", expected=1)
        self.run_sync("--policy", str(manifest))
        self.assertIn('display_name: "Image generation"', metadata.read_text())
        self.assertIn("allow_implicit_invocation: false", metadata.read_text())
        self.assertEqual(source.read_text(), "---\nname: imagegen\n---\nVendor body\n")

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

    def test_claude_off_disables_only_matching_shared_path(self):
        metadata = self.skill("hidden", "")
        manifest, config = self.policy({"hidden": "off"})
        self.run_sync("--policy", str(manifest))
        self.assertEqual(tomllib.loads(config.read_text())["skills"]["config"], [
            {"path": str(metadata.parent.parent / "SKILL.md"), "enabled": False}
        ])
        self.assertFalse(metadata.exists())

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
        self.assertIn("1 documents checked; 1 copies updated", result.stdout)
        self.assertIn("allow_implicit_invocation: false", metadata.read_text())
        self.assertTrue((self.sentinel / "docs/standard.md").exists())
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

    def test_preserves_metadata_comments_and_permissions(self):
        path = self.skill("manual", metadata=(
            '# Keep this\ninterface:\n  display_name: "Quoted name"\n'
            "policy:\n  other_flag: retained\n  allow_implicit_invocation: true # Keep policy note\n"
            "dependencies:\n  tools: [one, two]\n"
        ))
        path.chmod(0o640)
        self.run_sync()
        text = path.read_text()
        for fragment in ('# Keep this', 'display_name: "Quoted name"',
                         'other_flag: retained', 'tools: [one, two]', '# Keep policy note'):
            self.assertIn(fragment, text)
        self.assertIn("allow_implicit_invocation: false", text)
        self.assertEqual(path.stat().st_mode & 0o777, 0o640)

    def test_yaml_boolean_syntax_and_body_are_distinct(self):
        path = self.skill("manual", '"disable-model-invocation": true # manual')
        automatic = self.skill("automatic", "disable-model-invocation: false")
        with (automatic.parent.parent / "SKILL.md").open("a") as body:
            body.write("\ndisable-model-invocation: true\n")
        self.run_sync()
        self.assertTrue(path.exists())
        self.assertFalse(automatic.exists())

    def test_policy_alias_does_not_change_other_metadata(self):
        path = self.skill("manual", metadata=(
            "defaults: &defaults {allow_implicit_invocation: true}\n"
            "policy: *defaults\n"
        ))
        self.run_sync()
        self.assertRegex(path.read_text(), r"defaults:.*allow_implicit_invocation: true")
        self.assertRegex(path.read_text(), r"policy:.*allow_implicit_invocation: false")
        self.run_sync("--check")

    def test_invalid_input_aborts_before_any_write(self):
        pending = self.skill("a-valid")
        invalid = self.skill("z-invalid", 'disable-model-invocation: "true"')
        self.run_sync(expected=2)
        self.assertFalse(pending.exists())
        self.assertFalse(invalid.exists())
        self.skill("z-invalid", metadata="policy: [false]\n")
        self.run_sync(expected=2)
        self.assertFalse(pending.exists())
        self.skill("z-invalid", metadata="policy: {}\npolicy: {}\n")
        self.run_sync(expected=2)
        self.assertFalse(pending.exists())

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
        result = self.run_sync()
        self.assertIn("[external:", result.stdout)
        self.assertIn("1 skills checked; 1 metadata", result.stdout)
        self.assertTrue(link.is_symlink())
        self.assertIn("allow_implicit_invocation: false",
                      (external / "agents/openai.yaml").read_text())
        self.run_sync("--check")

    def test_linked_metadata_is_updated_at_its_target(self):
        path = self.skill("manual")
        path.parent.mkdir()
        target = self.base / "metadata.yaml"
        target.write_text("interface: {display_name: Original}\n")
        path.symlink_to(target)
        self.run_sync()
        self.assertTrue(path.is_symlink())
        self.assertIn("allow_implicit_invocation: false", target.read_text())

    def test_conflicting_metadata_links_abort(self):
        target = self.base / "metadata.yaml"
        target.write_text("policy: {allow_implicit_invocation: true}\n")
        for name, header in [("manual", "disable-model-invocation: true"), ("auto", "")]:
            path = self.skill(name, header)
            path.parent.mkdir()
            path.symlink_to(target)
        original = target.read_bytes()
        self.run_sync(expected=2)
        self.assertEqual(target.read_bytes(), original)

    def test_broken_links_and_empty_roots_are_errors(self):
        self.run_sync(expected=2)
        link = self.root / "broken"
        link.symlink_to(self.base / "missing", target_is_directory=True)
        self.run_sync(expected=2)
        self.assertTrue(link.is_symlink())
        link.unlink()
        metadata = self.skill("manual")
        missing = self.base / "missing-agents"
        metadata.parent.symlink_to(missing, target_is_directory=True)
        self.run_sync(expected=2)
        self.assertFalse(missing.exists())

    def test_documents_scope_copies_verbatim_and_reports_external(self):
        repo, script = self.repo, self.script
        target = self.checkout("project")
        manifest = self.manifest(repo, [(target, "docs/nested/standard.md")])
        copy = target / "docs/nested/standard.md"
        self.run_script(script, "--documents", str(manifest), "--check", expected=1)
        self.assertFalse(copy.parent.exists())
        result = self.run_script(script, "--documents", str(manifest))
        self.assertIn("[external:", result.stdout)
        self.assertIn("1 documents checked; 1 copies updated", result.stdout)
        self.assertNotIn("skills checked", result.stdout)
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
            [(self.checkout("plain", git=False), "docs/standard.md")],
            [(target, "docs/standard.md"), (target, "docs/standard.md")],
        ]
        for destinations in bad:
            manifest = self.manifest(repo, destinations)
            self.run_script(script, "--skills-dir", str(skills), "--documents", str(manifest), expected=2)
            self.assertFalse(metadata.exists())
            self.assertFalse((target / "docs/standard.md").exists())
        manifest = self.manifest(repo, [(target, "docs/standard.md")], source="docs/missing.md")
        self.run_script(script, "--documents", str(manifest), expected=2)
        (target / "docs").mkdir()
        link = target / "docs/standard.md"
        link.symlink_to(repo / "docs/standard.md")
        manifest = self.manifest(repo, [(target, "docs/standard.md")])
        self.run_script(script, "--documents", str(manifest), expected=2)
        self.assertTrue(link.is_symlink())
        link.unlink()
        (repo / "scripts/.local/share/dotfiles/documents.yaml").write_text("documents: []\n")
        self.run_script(script, "--documents", str(manifest), expected=2)

    def test_copy_chains_and_source_overwrites_are_rejected(self):
        repo, script = self.repo, self.script
        (repo / "docs/second.md").write_text("second\n")
        target = self.checkout("project")
        manifest = repo / "scripts/.local/share/dotfiles/documents.yaml"
        manifest.parent.mkdir(parents=True, exist_ok=True)
        # docs/standard.md -> docs/second.md (inside dotfiles) while docs/second.md is itself a source
        manifest.write_text(
            "documents:\n"
            "  - source: docs/standard.md\n    destinations:\n"
            f"      - repo: {repo}\n        path: docs/second.md\n"
            "  - source: docs/second.md\n    destinations:\n"
            f"      - repo: {target}\n        path: docs/second.md\n"
        )
        self.run_script(script, "--documents", str(manifest), expected=2)
        self.assertEqual((repo / "docs/second.md").read_text(), "second\n")
        self.assertFalse((target / "docs/second.md").exists())

    def test_copies_carry_exact_bytes_and_empty_sources(self):
        repo, script = self.repo, self.script
        (repo / "docs/standard.md").write_bytes(b"A\r\nB\r\n")
        (repo / "docs/empty.md").write_bytes(b"")
        target = self.checkout("project")
        manifest = self.manifest(repo, [(target, "docs/standard.md")])
        manifest.write_text(manifest.read_text() + (
            "  - source: docs/empty.md\n    destinations:\n"
            f"      - repo: {target}\n        path: docs/empty.md\n"
        ))
        self.run_script(script, "--documents", str(manifest), "--check", expected=1)
        self.run_script(script, "--documents", str(manifest))
        self.assertEqual((target / "docs/standard.md").read_bytes(), b"A\r\nB\r\n")
        self.assertTrue((target / "docs/empty.md").exists())
        self.run_script(script, "--documents", str(manifest), "--check")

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
                    "file": "scripts/.local/share/dotfiles/planlab-agy/AGENTS.md",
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
        self.assertIn("Scoped rule.", (repo / "scripts/.local/share/dotfiles/planlab-agy/AGENTS.md").read_text())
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
