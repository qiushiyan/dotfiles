#!/usr/bin/env python3
# claude-sessions where: newest existing directory at its checkout root, else a removed worktree's unique main checkout, else nothing; list marks sessions a live process holds.
# covers: scripts/.local/bin/claude-sessions
"""Usage: python3 test_claude_sessions.py [C5 C6 C7]

ISOLATION. HOME is the script's only input, and every case gives it a fresh
temporary one holding fixture transcripts, registries and gwt config, so
the real store is never read. The suite runs from a scratch directory.
"""

import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import time
import uuid

SCRIPT = Path(__file__).resolve().parents[3] / "bin" / "claude-sessions"
ONLY = sys.argv[1:]
PASS = FAIL = 0
FAILED = []

SANDBOX = Path(tempfile.mkdtemp(prefix="claude-sessions-test.")).resolve()
os.chdir(SANDBOX)
CHILDREN = []


def ok(name, expected, actual):
    global PASS, FAIL
    if expected == actual:
        PASS += 1
    else:
        FAIL += 1
        FAILED.append(name)
        print(f"  FAIL {name}\n    expected: {expected!r}\n    actual:   {actual!r}")


def want(case):
    return not ONLY or case in ONLY


def home(case):
    h = SANDBOX / case
    (h / ".claude" / "projects").mkdir(parents=True)
    return h


def sid():
    return str(uuid.uuid4())


def message(session, cwd):
    """A user message as Claude Code records an interactive one."""
    return {"parentUuid": None, "isSidechain": False, "userType": "external",
            "entrypoint": "cli", "cwd": cwd, "sessionId": session, "version": "2.1.332",
            "gitBranch": "main", "type": "user", "uuid": str(uuid.uuid4()),
            "timestamp": "2026-11-20T10:00:00.000Z",
            "message": {"role": "user", "content": "hello"}}


def folder(cwd):
    return re.sub(r"[^A-Za-z0-9]", "-", str(cwd))


def transcript(h, session, records, started_in):
    """A transcript filed under the folder of started_in."""
    d = h / ".claude" / "projects" / folder(started_in)
    d.mkdir(parents=True, exist_ok=True)
    # Compact, as Claude Code writes it: the reader looks for "cwd":" and the like.
    (d / f"{session}.jsonl").write_text(
        "".join(json.dumps(r, separators=(",", ":")) + "\n" for r in records))


def checkout(path):
    (path / ".git").mkdir(parents=True)
    return path


def run(h, *args):
    return subprocess.run([sys.executable, str(SCRIPT), *args], capture_output=True, text=True,
                          env={"HOME": str(h), "PATH": "/usr/bin:/bin", "NO_COLOR": "1",
                               "PYTHONDONTWRITEBYTECODE": "1"},
                          cwd=SANDBOX)


def rows(h):
    """list's lines as (id, pid, row) triples."""
    r = run(h, "list")
    return [tuple(l.split("\t")) for l in r.stdout.splitlines()]


def live_process():
    """A running process and the epoch second ps says it started."""
    p = subprocess.Popen(["sleep", "120"])
    CHILDREN.append(p)
    out = subprocess.run(["ps", "-o", "lstart=", "-p", str(p.pid)], capture_output=True,
                         text=True, env={**os.environ, "LC_ALL": "C"}).stdout.strip()
    return p.pid, time.mktime(time.strptime(out, "%a %b %d %H:%M:%S %Y"))


def registry(h, account, pid, session, started_s, cwd):
    d = h / ".claude-accounts" / account / "sessions"
    d.mkdir(parents=True, exist_ok=True)
    (d / f"{pid}.json").write_text(json.dumps({
        "pid": pid, "sessionId": session, "cwd": cwd, "startedAt": int(started_s * 1000),
        "kind": "interactive", "entrypoint": "cli"}))


if want("C5"):  # where: the newest directory that exists, at its checkout's root
    h = home("C5")
    repo = checkout(h / "dev" / "alpha")
    (repo / "apps" / "web").mkdir(parents=True)
    s, earlier = sid(), sid()
    transcript(h, s, [message(s, str(repo)), message(s, str(repo / "apps" / "web"))], repo)
    transcript(h, earlier, [message(earlier, str(repo)),
                            message(earlier, str(h / "dev" / "removed"))], repo)
    r = run(h, "where", s)
    ok("C5 a subdirectory resumes at its checkout", (0, f"{repo}\n", ""), (r.returncode, r.stdout, r.stderr))
    r = run(h, "where", earlier)
    ok("C5 the last gone, an earlier one", (0, f"{repo}\n"), (r.returncode, r.stdout))

if want("C6"):  # a removed worktree: its main checkout, by gwt's placement
    h = home("C6")
    main = checkout(h / "dev" / "planlab" / "main")
    (h / ".config" / "gwt").mkdir(parents=True)
    (h / ".config" / "gwt" / "config.toml").write_text(
        'base = "HEAD"\nworktree_root = "~/dev/.worktrees"\n')
    wt = h / "dev" / ".worktrees" / "main" / "feat" / "x"
    s, twice = sid(), sid()
    transcript(h, s, [message(s, str(wt)), message(s, str(wt / "packages" / "a"))], wt)
    # Two main checkouts answer to one name: no guess.
    checkout(h / "dev" / "other" / "dup")
    checkout(h / "dev" / "more" / "dup")
    transcript(h, twice, [message(twice, str(h / "dev" / ".worktrees" / "dup" / "b"))], wt)
    r = run(h, "where", s)
    ok("C6 the main checkout of the worktree's name", (0, f"{main}\n"), (r.returncode, r.stdout))
    r = run(h, "where", twice)
    ok("C6 two candidates is none", (1, ""), (r.returncode, r.stdout))

if want("C7"):  # open: a registry, under an extra account, whose pid's process started when it says
    h = home("C7")
    repo = checkout(h / "dev" / "alpha")
    opened = sid()
    transcript(h, opened, [message(opened, str(repo))], repo)
    pid, began = live_process()
    registry(h, "a@example.com", pid, opened, began + 2, cwd=str(repo))
    pids = {r[0]: r[1] for r in rows(h)}
    ok("C7 a running process's session carries its pid", str(pid), pids.get(opened))

for p in CHILDREN:
    p.kill()
    p.wait()

if os.environ.get("KEEP"):
    print(f"kept {SANDBOX}")
elif SANDBOX.is_absolute() and SANDBOX.name.startswith("claude-sessions-test."):
    shutil.rmtree(SANDBOX)

print(f"PASS {PASS}  FAIL {FAIL}" + (f"  ({' '.join(FAILED)})" if FAILED else ""))
sys.exit(1 if FAIL else 0)
