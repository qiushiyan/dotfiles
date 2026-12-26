#!/usr/bin/env python3
# workspace-trust trusts the roots' repositories in every account and Codex, rewrites nothing settled, honours Claude Code's lock, and keeps other state intact.
# covers: scripts/.local/bin/workspace-trust
"""Usage: python3 test_workspace_trust.py [W1 W5 ...]

ISOLATION. HOME is the script's only input, and every case gives it a fresh
temporary one, so the real accounts are never read. The suite runs from a
scratch directory. W9 asserts that no real Claude Code or Codex file names a
sandbox path (a digest would trip on live launches, which rewrite them).
"""

import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import tomllib

SCRIPT = Path(__file__).resolve().parents[3] / "bin" / "workspace-trust"
REAL_HOME = Path.home()
ONLY = sys.argv[1:]
PASS = FAIL = 0
FAILED = []

SANDBOX = Path(tempfile.mkdtemp(prefix="workspace-trust-test.")).resolve()
os.chdir(SANDBOX)


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest() if path.is_file() else None


CODEX_CONFIG = '''model = "gpt-test"

[mcp_servers.context7]
  command = "npx"
  args = ["-y", "ctx7"]

[projects]
  [projects."{home}"]
    trust_level = "trusted"
  [projects."{home}/dev/alpha"]
    trust_level = "untrusted"
  [projects."/private/tmp"]
    trust_level = "trusted"
  [projects."{home}/old-machine/gone"]
    trust_level = "trusted"

[shell_environment_policy]
  inherit = "all"

[projects."{home}/dev/by-hand"]
trust_level = "trusted"
'''


def ok(name, expected, actual):
    global PASS, FAIL
    if expected == actual:
        PASS += 1
    else:
        FAIL += 1
        FAILED.append(name)
        print(f"  FAIL {name}\n    expected: {expected!r}\n    actual:   {actual!r}")


def repo(path):
    (path / ".git").mkdir(parents=True)


def home(case):
    """A home with every root, repositories at several depths, a linked
    worktree, a primary and one extra account for each vendor."""
    h = SANDBOX / case
    repo(h / "dev" / "alpha")
    repo(h / "dev" / "group" / "main")
    repo(h / "dev" / "alpha" / "apps" / "nested")
    repo(h / "dev" / "a" / "b" / "c" / "d" / "too-deep")
    repo(h / "dev" / "alpha" / "node_modules" / "vendored")
    repo(h / "dotfiles")
    repo(h / "wiki")
    repo(h / "courses" / "algebra")
    repo(h / "Downloads" / "sample")
    (h / "dev" / "by-hand").mkdir()
    (h / "dev" / ".worktrees" / "alpha" / "feat").mkdir(parents=True)
    (h / "dev" / ".worktrees" / "alpha" / "feat" / ".git").write_text(
        f"gitdir: {h}/dev/alpha/.git/worktrees/feat\n")
    (h / "elsewhere").mkdir()

    state = {
        "numStartups": 7,
        "oauthAccount": {"emailAddress": "a@example.com"},
        "projects": {
            str(h): {"hasTrustDialogAccepted": False},
            str(h / "dev" / "alpha"): {"hasTrustDialogAccepted": False, "lastCost": 1.25},
            str(h / "elsewhere"): {"hasTrustDialogAccepted": True, "mcpServers": {"x": {}}},
            str(h / "dev" / "deleted"): {"hasTrustDialogAccepted": True},
            "/Volumes/unplugged/project": {"hasTrustDialogAccepted": True},
        },
    }
    (h / ".claude-accounts" / "b@example.com").mkdir(parents=True)
    (h / ".claude-accounts" / "c@example.com.lock").mkdir()
    (h / ".claude-accounts" / "empty@example.com").mkdir()
    for f in (h / ".claude.json", h / ".claude-accounts" / "b@example.com" / ".claude.json"):
        f.write_text(json.dumps(state, indent=2))
        f.chmod(0o600)

    (h / ".codex").mkdir()
    (h / ".codex" / "config.toml").write_text(CODEX_CONFIG.format(home=h))
    (h / ".codex" / "config.toml").chmod(0o600)
    (h / ".codex-accounts" / "b@example.com").mkdir(parents=True)
    (h / ".codex-accounts" / "b@example.com" / "config.toml").symlink_to(h / ".codex" / "config.toml")
    return h


def run(h, *args):
    return subprocess.run(
        [sys.executable, str(SCRIPT), *args], capture_output=True, text=True,
        env={"HOME": str(h), "PATH": "/usr/bin:/bin"}, cwd=SANDBOX,
    )


def overlay_cache(h):
    return str(h / ".cache" / "claude-planlab-overlay")


def claude(h, account=None):
    f = h / ".claude-accounts" / account / ".claude.json" if account else h / ".claude.json"
    return json.loads(f.read_text())


def trusted(projects):
    return sorted(p for p, e in projects.items() if e.get("hasTrustDialogAccepted") is True)


def codex(h):
    return tomllib.loads((h / ".codex" / "config.toml").read_text())


def codex_projects(h):
    return codex(h).get("projects", {})


def expected_dirs(h):
    return sorted(str(h / p) for p in (
        "dev", "dev/alpha", "dev/alpha/apps/nested", "dev/group/main", "dotfiles", "wiki",
        "courses", "courses/algebra", "Downloads", "Downloads/sample"))


def stamps(h):
    files = [h / ".claude.json", h / ".claude-accounts" / "b@example.com" / ".claude.json",
             h / ".codex" / "config.toml"]
    return [(f.stat().st_ino, f.stat().st_mtime_ns) for f in files]


def want(case):
    return not ONLY or case in ONLY


if want("W1"):  # a plain run trusts the roots and their repositories everywhere
    h = home("W1")
    r = run(h)
    ok("W1 exit", 0, r.returncode)
    want_dirs = expected_dirs(h)
    hand = [str(h / "dev" / "deleted"), str(h / "elsewhere"), "/Volumes/unplugged/project"]
    for account in (None, "b@example.com"):
        data = claude(h, account)
        ok(f"W1 claude trusted {account}", sorted(want_dirs + hand + [overlay_cache(h)]),
           trusted(data["projects"]))
        ok(f"W1 claude other state {account}",
           (7, "a@example.com", 1.25),
           (data["numStartups"], data["oauthAccount"]["emailAddress"],
            data["projects"][str(h / "dev" / "alpha")]["lastCost"]))
    projects = codex_projects(h)
    ok("W1 codex trusted",
       sorted(want_dirs + [str(h), str(h / "dev" / "by-hand"), str(h / "old-machine" / "gone"),
                           "/private/tmp"]),
       sorted(p for p, e in projects.items() if e == {"trust_level": "trusted"}))
    ok("W1 codex rest", ("gpt-test", ["-y", "ctx7"], "all"),
       (codex(h)["model"], codex(h)["mcp_servers"]["context7"]["args"],
        codex(h)["shell_environment_policy"]["inherit"]))

if want("W2"):  # a settled state is not rewritten
    h = home("W2")
    run(h)
    before = stamps(h)
    r = run(h)
    ok("W2 exit", 0, r.returncode)
    ok("W2 files not rewritten", before, stamps(h))

if want("W3"):  # --prune takes back trust outside the roots but keeps each entry's state
    h = home("W3")
    r = run(h, "--prune")
    ok("W3 exit", 0, r.returncode)
    data = claude(h, "b@example.com")
    ok("W3 claude trusted", sorted(expected_dirs(h) + ["/Volumes/unplugged/project", overlay_cache(h)]),
       trusted(data["projects"]))
    ok("W3 claude outside keeps its state",
       {"hasTrustDialogAccepted": False, "mcpServers": {"x": {}}},
       data["projects"][str(h / "elsewhere")])

if want("W5"):  # a file Claude Code holds locked is skipped; the rest is written
    h = home("W5")
    lock = h / ".claude.json.lock"
    lock.mkdir()
    before = digest(h / ".claude.json")
    r = run(h)
    ok("W5 exit", 1, r.returncode)
    ok("W5 locked file untouched", before, digest(h / ".claude.json"))
    ok("W5 the lock is still its owner's", True, lock.is_dir())
    ok("W5 other account written", expected_dirs(h),
       [p for p in trusted(claude(h, "b@example.com")["projects"]) if p in expected_dirs(h)])

if want("W6"):  # Codex: only the projects tables move; link, mode and the rest stay
    h = home("W6")
    run(h, "--prune")
    text = (h / ".codex" / "config.toml").read_text()
    head, _, tail = text.partition("[projects]\n")
    ok("W6 text before the block", CODEX_CONFIG.format(home=h).partition("[projects]\n")[0], head)
    ok("W6 text after the block", '\n[shell_environment_policy]\n  inherit = "all"\n',
       tail[tail.index("\n[shell_environment_policy]"):].rstrip("\n") + "\n")
    ok("W6 one projects block", 1, text.count("[projects]"))
    ok("W6 extra home still links", True,
       (h / ".codex-accounts" / "b@example.com" / "config.toml").is_symlink())
    ok("W6 modes kept", (0o600, 0o600),
       ((h / ".codex" / "config.toml").stat().st_mode & 0o777, (h / ".claude.json").stat().st_mode & 0o777))

if want("W7"):  # what cannot be rewritten safely is refused whole
    h = home("W7")
    inline = 'model = "m"\nprojects = { "/x" = { trust_level = "trusted" } }\n'
    (h / ".codex" / "config.toml").write_text(inline)
    (h / ".claude.json").write_text("{ not json")
    r = run(h)
    ok("W7 exit", 1, r.returncode)
    ok("W7 codex untouched", inline, (h / ".codex" / "config.toml").read_text())
    ok("W7 claude untouched", "{ not json", (h / ".claude.json").read_text())
    ok("W7 the readable account is still written", expected_dirs(h),
       [p for p in trusted(claude(h, "b@example.com")["projects"]) if p in expected_dirs(h)])

if want("W9"):  # the real homes were never reached
    real = [REAL_HOME / ".claude.json", *REAL_HOME.glob(".claude-accounts/*/.claude.json"),
            REAL_HOME / ".codex" / "config.toml"]
    ok("W9 no real claude or codex file names the sandbox", [],
       [str(f) for f in real if f.is_file() and str(SANDBOX) in f.read_text(errors="replace")])

if os.environ.get("KEEP"):
    print(f"kept {SANDBOX}")
elif SANDBOX.is_absolute() and SANDBOX.name.startswith("workspace-trust-test."):
    shutil.rmtree(SANDBOX)

print(f"PASS {PASS}  FAIL {FAIL}" + (f"  ({' '.join(FAILED)})" if FAILED else ""))
sys.exit(1 if FAIL else 0)
