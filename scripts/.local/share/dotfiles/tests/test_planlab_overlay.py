#!/usr/bin/env python3
# In a Planlab checkout: one merged --settings, --add-dir holding the config-cut AGENTS.md and personal skills; the repo config loads; concurrent launches all succeed.
# Codex and agy share the same personal context only in the main Planlab checkout and its worktrees.
# covers: zsh/.config/zsh/agy.zsh twin/.config/twin/codex/shared.toml scripts/.local/bin/planlab-overlay scripts/.local/bin/claude-planlab-overlay scripts/.local/share/dotfiles/planlab-overlay.toml scripts/.local/share/dotfiles/planlab-skills/* scripts/.local/share/dotfiles/planlab-rules/*
"""Usage: python3 test_planlab_overlay.py [O2 O3 ...]

The cut and keep-set mechanics run on a fixture config (FIXTURE, through
CLAUDE_PLANLAB_OVERLAY_CONFIG), so a content edit to the repository's
planlab-overlay.toml cannot break them; O2 runs that file once to prove it
loads and overlays, since a broken hand edit would otherwise fall back to the
team setup unnoticed.

ISOLATION. Every case runs the script with a fresh temporary HOME,
XDG_CACHE_HOME and CLAUDE_CONFIG_DIR, from a fake checkout inside the
sandbox, so the real cache and skills are never read or written. O9 asserts
no entry under the real cache names the sandbox.
"""

import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import tomllib

SCRIPT = Path(__file__).resolve().parents[3] / "bin" / "claude-planlab-overlay"
REAL_CACHE = Path.home() / ".cache" / "claude-planlab-overlay"
ONLY = sys.argv[1:]
PASS = FAIL = 0
FAILED = []

SANDBOX = Path(tempfile.mkdtemp(prefix="planlab-overlay-test.")).resolve()
os.chdir(SANDBOX)

AGENTS = """# Coding agent development guide

Intro line.

When selecting or creating internal Dev, QA or Testing workspaces, use
`pl-internal-workspace`.

## Before working in an area

- `packages/loopy/AGENTS.md` — purity.
- `hub/AGENTS.md` — Swift.
- `delivery-team/demo-materials/01/AGENTS.md` — demo preparation.
- `delivery-team/recruiting/interview-test-2/AGENTS.md` — interviews.

## Scoping work

Scope and judge work by what the problem needs. A holistic feature
ships as one PR.

Recommend the design that is right for the problem, and compare options.

Size caution to who can be hurt.

## Shared workflows

Track substantive coding work in Bench as the skill describes: run
`bench tasks start <ref>` before the work.

Merge a PR only when the user approved merging that PR, and only through
`pl-land`.

## Optional session transcript sharing

Offer transcript sharing after substantive work of any kind.

## Scheduling corpus capture

A session that works with a schedule file offers to record it.

## Dependencies

The package manager is pnpm.
"""

SKILLS = ["pl-loopy-onboarding", "pl-deploy-taodesk", "pl-pr", "pl-land", "pl-update-cli", "pl-backstage-db",
          "pl-bench-tasks", "pl-customer-service-transcripts", "pl-demo-video-edit", "revise-prompt"]


def ok(name, expected, actual):
    global PASS, FAIL
    if expected == actual:
        PASS += 1
        print(f"PASS {name}")
    else:
        FAIL += 1
        FAILED.append(name.split()[0])
        print(f"FAIL {name}\n     want {expected!r}\n     got  {actual!r}")


def want(case):
    return not ONLY or case in ONLY


FIXTURE = """
[skills]
keep = ["pl-loopy-*", "pl-deploy-*", "pl-pr", "pl-land", "pl-update-cli", "pl-backstage-db"]
personal = ["personal-skills/pl-closeout"]

[agents]
drop_sections = ["Optional session transcript sharing"]
drop_paragraphs = ["Track substantive coding work"]
drop_lines = ["- `hub/AGENTS.md`"]
rules = ["fixture.md"]
"""


def world(case):
    """A fresh HOME with the operator's own skills and the fixture config, and a Planlab-shaped checkout under it."""
    home = SANDBOX / case / "home"
    root = home / "dev" / "planlab" / "main"
    (root / ".claude" / "skills").mkdir(parents=True)
    (root / ".claude" / "CLAUDE.md").write_text("@../AGENTS.md\n")
    (root / ".agents" / "skills" / "pl-bench-tasks").mkdir(parents=True)
    (root / "AGENTS.md").write_text(AGENTS)
    (root / "application").mkdir()
    for name in SKILLS:
        (root / ".claude" / "skills" / name).mkdir()
        (root / ".claude" / "skills" / name / "SKILL.md").write_text(f"---\nname: {name}\n---\n")
    (root / ".claude" / "skills" / "infra_conventions.md").write_text("a reference, not a skill\n")
    config = home / ".claude-accounts" / "me@example.com"
    (config / "skills" / "revise-prompt").mkdir(parents=True)
    (home / "personal-skills" / "pl-closeout").mkdir(parents=True)
    (home / "personal-skills" / "pl-closeout" / "SKILL.md").write_text("---\nname: pl-closeout\n---\n")
    (home / "planlab-rules").mkdir()
    (home / "planlab-rules/fixture.md").write_text("## Fixture note")
    (home / "overlay.toml").write_text(FIXTURE)
    subprocess.run(["git", "init", "-q"], cwd=root, check=True,
                   env=environment(home, config, root))
    return home, root, config


def environment(home, config, cwd, repository_config=False):
    env = {"HOME": str(home), "XDG_CACHE_HOME": str(home / ".cache"), "CLAUDE_CONFIG_DIR": str(config),
           "PATH": os.environ.get("PATH", "/usr/bin:/bin"), "PWD": str(cwd)}
    if not repository_config:
        env["CLAUDE_PLANLAB_OVERLAY_CONFIG"] = str(home / "overlay.toml")
    return env


def run(home, config, cwd, *args, repository_config=False):
    done = subprocess.run([sys.executable, "-I", str(SCRIPT), *args], cwd=cwd, capture_output=True,
                          env=environment(home, config, cwd, repository_config))
    out = done.stdout.decode()
    return done.returncode, (out.split("\0")[:-1] if out else [])


def files(args):
    """The settings and the memory a session reads, from the rewritten args."""
    settings = json.loads(Path(args[args.index("--settings") + 1]).read_text())
    memory_dir = next(a[len("--add-dir="):] for a in args if a.startswith("--add-dir="))
    return settings, (Path(memory_dir) / "CLAUDE.md").read_text()


if want("O2"):  # inside one: settings and the memory directory lead, the launch's args follow
    home, root, config = world("O2")
    code, args = run(home, config, root / "application", "--effort", "high", "-p", "x")
    ok("O2 exit", 0, code)
    ok("O2 args", ["--settings", "--add-dir=", "--effort", "high", "-p", "x"],
       [a.split("=")[0] + "=" if a.startswith("--add-dir=") else a for a in args if not a.startswith("/")])
    settings, memory = files(args)
    ok("O2 the team AGENTS.md import is excluded", [str(root / ".claude" / "CLAUDE.md")], settings["claudeMdExcludes"])
    ok("O2 the added directory's CLAUDE.md is loaded", "1", settings["env"]["CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD"])
    ok("O2 only skills outside the keep-set are hidden",
       {"pl-bench-tasks": "user-invocable-only", "pl-customer-service-transcripts": "user-invocable-only",
        "pl-demo-video-edit": "user-invocable-only"}, settings["skillOverrides"])
    ok("O2 a section, a paragraph and a line are cut", [False] * 4, [t in memory for t in (
        "Optional session transcript sharing", "Offer transcript sharing", "Track substantive coding work",
        "hub/AGENTS.md")])
    ok("O2 the rest stays", [True] * 7, [t in memory for t in (
        "Merge a PR only when", "## Dependencies", "Intro line.", "- `packages/loopy/AGENTS.md` — purity.\n",
        "- `delivery-team/demo-materials", "## Shared workflows", "## Fixture note")])
    for name in ("pl-ui-patterns", "pl-deploy-site", "pl-internal-workspace", "pl-steward",
                 "pl-deploy-something-new", "pl-local-bugbot-cycle", "pl-customer-reply-style", "xer-handling"):
        path = root / ".claude/skills" / name
        path.mkdir()
        (path / "SKILL.md").write_text(f"---\nname: {name}\n---\n")
    (root / ".claude/skills/pl-pr/SKILL.md").write_text("Use `pl-demo-video-edit`.")
    team = root / ".claude/skills"
    (team / "pl-pr/route.md").write_text("Load xer-handling. Read [pl-deploy-site](../pl-deploy-site/SKILL.md).")
    (team / "pl-pr/other.md").write_text("Call pl-deploy-something-new")
    (team / "pl-deploy-something-new/SKILL.md").write_text("---\ndisable-model-invocation: true\n---\n")
    (root.parent / "CLAUDE.local.md").write_text("Private marker")
    preview = subprocess.check_output([sys.executable, "-I", SCRIPT, "--show"], cwd=root,
                                      env=environment(home, config, root, True), text=True)
    ok("O2 audit connects a hidden dependency to its caller without exposing private text", (True, False),
       ("team: pl-demo-video-edit from pl-pr/SKILL.md" in preview, "Private marker" in preview))
    ok("O2 scan sibling guides and skip file routes and self-hidden commands", (True, False, False),
       tuple("team: " + name + " from " in preview for name in ["xer-handling", "pl-deploy-site", "pl-deploy-something-new"]))
    code, args = run(home, config, root, "-p", "x", repository_config=True)
    ok("O2 the repository's config loads and overlays", (0, "--settings", True),
       (code, args[0] if args else None, any(a.startswith("--add-dir=/") for a in args)))

    settings, memory = files(args)
    overrides = settings["skillOverrides"]
    ok("O2 UI loads normally and dependencies remain callable", [None, "name-only", "name-only", "name-only"],
       [overrides.get(n) for n in ("pl-ui-patterns", "pl-internal-workspace", "pl-local-bugbot-cycle", "pl-customer-reply-style")])
    ok("O2 new deployment tools stay manual and Steward stays hidden",
       ["user-invocable-only", "user-invocable-only", "off"],
       [overrides.get(n) for n in ("pl-deploy-site", "pl-deploy-something-new", "pl-steward")])
    ok("O2 workspace creation still reaches the team guide", True, "pl-internal-workspace" in memory)

if want("O3"):  # a given --settings is merged in, its keys winning, and leaves the args
    home, root, config = world("O3")
    given = home / "mine.json"
    given.write_text(json.dumps({"skillOverrides": {"pl-bench-tasks": "on"}, "claudeMdExcludes": ["/x/CLAUDE.md"],
                                 "env": {"MINE": "1"}}))
    code, args = run(home, config, root, "--settings", '{"fastMode":true}', f"--settings={given}", "-c")
    settings, _ = files(args)
    ok("O3 exit", 0, code)
    ok("O3 one --settings left", 1, args.count("--settings") + sum(a.startswith("--settings=") for a in args))
    ok("O3 fastMode carried", True, settings.get("fastMode"))
    ok("O3 the given override wins", "on", settings["skillOverrides"]["pl-bench-tasks"])
    ok("O3 exclusions add up", [str(root / ".claude" / "CLAUDE.md"), "/x/CLAUDE.md"], settings["claudeMdExcludes"])
    ok("O3 env merges", {"CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD": "1", "MINE": "1"}, settings["env"])
    ok("O3 other args stay", ["-c"], args[3:])

if want("O12"):  # personal skills: linked into the added directory alone, never into the team checkout
    home, root, config = world("O12")
    code, args = run(home, config, root, "-p", "x")
    memory_dir = Path(next(a[len("--add-dir="):] for a in args if a.startswith("--add-dir=")))
    skills = memory_dir / ".claude" / "skills"
    source = home / "personal-skills" / "pl-closeout"
    ok("O12 the personal skill is linked into the added directory", True,
       (skills / "pl-closeout").is_symlink() and (skills / "pl-closeout").resolve() == source.resolve())
    ok("O12 the checkout's own skills are untouched", False, (root / ".claude" / "skills" / "pl-closeout").exists())

if want("O13"):  # launches at once after an AGENTS.md change all get the overlay
    home, root, config = world("O13")
    env = environment(home, config, root)
    refused = []
    for round_ in range(12):   # each round a fresh memory directory, which every launch links into at once
        (root / "AGENTS.md").write_text(AGENTS + f"\n<!-- round {round_} -->\n")
        launches = [subprocess.Popen([sys.executable, "-I", str(SCRIPT), "-p", "x"], cwd=root, env=env,
                                     stdout=subprocess.DEVNULL, stderr=subprocess.PIPE) for _ in range(12)]
        refused += [p.stderr.read().decode() for p in launches if p.wait() != 0]
    ok("O13 simultaneous launches each get the overlay", [], refused[:1])

if want("O14"):  # run the actual Codex hook definition, including its stowed command and context limit
    home, root, config = world("O14")
    env = environment(home, config, root)
    env.update(GIT_CONFIG_NOSYSTEM="1", GIT_CONFIG_GLOBAL=os.devnull)
    script = home / ".local/bin/planlab-overlay"
    script.parent.mkdir(parents=True)
    script.symlink_to(SCRIPT.with_name("planlab-overlay"))
    shared = SCRIPT.parents[3] / "twin/.config/twin/codex/shared.toml"
    hooks = tomllib.loads(shared.read_text())["hooks"]["SessionStart"]
    hook, = [h for group in hooks for h in group["hooks"] if "planlab-overlay" in h["command"]]
    local = root.parent / "CLAUDE.local.md"
    local.write_text("Private workspace rules")

    def git(at, *args):
        subprocess.run(["git", *args], cwd=at, env=env, check=True, capture_output=True)

    def session(at):
        return subprocess.run(["/bin/sh", "-c", hook["command"]], cwd=at, env=env,
                              capture_output=True, text=True, input=json.dumps({"cwd": str(at)}))

    git(root, "init", "-q")
    git(root, "-c", "user.name=Fixture", "-c", "user.email=test@example.org",
        "commit", "--allow-empty", "-qm", "fixture")
    worktree = home / "dev/.worktrees/main/topic/one"
    git(root, "worktree", "add", "-q", "--detach", str(worktree))
    result = session(root / "application")
    ok("O14 main and worktree get the same context", (0, result.stdout),
       (result.returncode, session(worktree).stdout))
    held = worktree.with_name("removed")
    held.mkdir()
    ok("O14 a session in the empty directory gwt leaves of its worktree keeps the context", (0, result.stdout),
       (session(held).returncode, session(held).stdout))
    (held / "file").write_text("x")
    ok("O14 a directory with files and no Git there gets nothing", (0, ""),
       (session(held).returncode, session(held).stdout))
    folder = SCRIPT.parents[1] / "share/dotfiles"
    choices = tomllib.loads((folder / "planlab-overlay.toml").read_text())
    rules = [(folder / "planlab-rules" / name).read_text().strip() for name in choices["agents"]["rules"]]
    ok("O14 hook carries shared note, fixture rules and both personal skill paths",
       True, all(text in result.stdout for text in [*rules,
              local.read_text(), "pl-closeout/SKILL.md", "pl-colleague-pr/SKILL.md"])
       and len(result.stdout.encode()) < hook["additionalContextLimit"])
    ok("O14 Codex never promotes project text or emits Claude launch settings", False,
       "Intro line." in result.stdout or "--settings" in result.stdout or (home / ".cache").exists())
    # Exercise the actual zsh wrapper with only the vendor binary replaced.
    agy = script.with_name("agy")
    agy.write_text('#!/bin/sh\necho "$PWD" > "$HOME/agy-cwd"\nprintf "%s\\n" "$@"\n')
    agy.chmod(0o700)
    wrapper = SCRIPT.parents[3] / "zsh/.config/zsh/agy.zsh"

    def launch(at, *args):
        return subprocess.run(["/bin/zsh", "-f", "-c", 'source "$1"; shift; agy "$@"', "test",
                               str(wrapper), *args], env={**env, "PWD": str(at), "PATH": f"{agy.parent}:{env['PATH']}"},
                              cwd=at, capture_output=True, text=True, check=True).stdout.splitlines()

    args = launch(worktree, "-p", "a prompt")
    cache = Path(args[3])
    ok("O14 agy rules scoped below cache", home / ".cache/agy-planlab", cache.parent)
    ok("O14 agy attaches and trusts the private cache", ("--settings", [str(worktree), str(cache)],
       ["--add-dir", str(cache), "-p", "a prompt"]),
       (args[0], json.loads(args[1])["trustedWorkspaces"], args[2:]))
    guide = cache / "AGENTS.md"
    ok("O14 agy stages exactly the context from the Codex hook, privately", (result.stdout, 0o600),
       (guide.read_text(), guide.stat().st_mode & 0o777))
    ok("O14 explicit agy settings bypass the wrapper", ["--settings", "{}"], launch(root, "--settings", "{}"))
    alias = home / "linked"
    alias.symlink_to(worktree)
    through_link = launch(alias, "--prompt-interactive", "a prompt")
    ok("O14 agy's PWD matches the trusted checkout through a symlink",
       json.loads(through_link[1])["trustedWorkspaces"][0], (home / "agy-cwd").read_text().strip())
    ok("O14 a literal settings argument after -- keeps agy context", args[:4] + ["--", "--settings"],
       launch(worktree, "--", "--settings"))
    expired = cache.parent / ("a" * 16)
    expired.mkdir()
    (expired / "AGENTS.md").write_text("obsolete")
    legacy = cache.parent / "AGENTS.md"
    legacy.write_text("legacy")
    for entry in (expired, legacy):
        os.utime(entry, (1, 1))
    local.write_text("Changed rules")
    other = launch(worktree, "-p", "a prompt")
    ok("O14 old private cache entries expire", (False, False), (legacy.exists(), expired.exists()))
    ok("O14 simultaneous contexts keep their own rules", (True, True, True),
       (other[3] != args[3], guide.read_text() == result.stdout,
        "Changed rules" in (Path(other[3]) / "AGENTS.md").read_text()))

    # Envoy launches a command directly, without zsh functions.
    headroom = script.with_name("headroom")
    headroom.write_text(agy.read_text())
    headroom.chmod(0o700)
    def envoy(at, provider, *args):
        return subprocess.check_output([script, "--envoy-" + provider, *args], cwd=at, text=True,
            env={**env, "PATH": f"{agy.parent}:{env['PATH']}"}).splitlines()

    voice = ["--append-system-prompt-file", "voice.md"]
    command = envoy(root, "claude", "-p", *voice)
    ok("O14 headroom gets overlaid Claude and the independent voice", (["launch", "--", "--settings"], voice),
       (command[:3], command[-2:]))
    ok("O14 Envoy agy retains both private and voice directories", [other[3], "voice"],
       [a for a in envoy(worktree, "agy", "--add-dir", "voice") if a in (other[3], "voice")])
    (home / "overlay.toml").write_text("invalid")
    ok("O14 failed overlay keeps the native Claude launch and the voice", ["launch", "--", *voice],
       envoy(root, "claude", *voice))
    git(root / "application", "init", "-q")
    ok("O14 nested repo keeps native Claude", ["launch", "--", *voice],
       envoy(root / "application", "claude", *voice))
    ok("O14 other agy projects keep their launch unchanged", ["--add-dir", "voice"],
       envoy(home, "agy", "--add-dir", "voice"))
    for at in [root / "application", home, worktree.parent]:
        result = session(at)
        ok("O14 no private context in other repositories or parent folders", (0, ""), (result.returncode, result.stdout))
        ok("O14 agy never attaches a stale cache outside Planlab", False, "--add-dir" in launch(at))
    local.unlink()
    ok("O14 failed render leaves agy to the global fallback", False, "--add-dir" in launch(root))
    result = session(root)
    ok("O14 missing private rules cannot produce a partial overlay", (1, "", True),
       (result.returncode, result.stdout, "CLAUDE.local.md" in result.stderr))

if want("O9"):  # the real cache was never reached: no file under it names the sandbox
    leaked = []
    for directory, _, names in os.walk(REAL_CACHE):
        for name in names:
            path = Path(directory) / name
            if not path.is_symlink() and str(SANDBOX).encode() in path.read_bytes():
                leaked.append(str(path))
    ok("O9 no entry under the real cache names the sandbox", [], leaked)

if os.environ.get("KEEP"):
    print(f"kept {SANDBOX}")
elif SANDBOX.is_absolute() and SANDBOX.name.startswith("planlab-overlay-test."):
    shutil.rmtree(SANDBOX)

print(f"PASS {PASS}  FAIL {FAIL}" + (f"  ({' '.join(FAILED)})" if FAILED else ""))
sys.exit(1 if FAIL else 0)
