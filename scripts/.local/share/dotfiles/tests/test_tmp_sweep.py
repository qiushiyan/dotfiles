#!/usr/bin/env python3
# Only untouched, unopened scratch, inactive .next*, and unlocked fixtures past their age go; links go as links; low-space snapshot thinning honors TMP_SWEEP_THIN_CMD; bad roots are refused.
# covers: scripts/.local/bin/tmp-sweep
"""
Usage: python3 test_tmp_sweep.py [T1 T4 ...]

ISOLATION. Every case passes explicit sandbox target flags (--root,
--private-tmp, --next-root, --fixtures-dir, --thin-below-gib) inside this
suite's temporary sandbox, so the real temp folder, /private/tmp, ~/dev,
and Time Machine are never touched. Each sandbox also holds an aged loopy-*
entry beside the root, which T9 asserts survives every case.
"""

import fcntl
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time

SCRIPT = Path(__file__).resolve().parents[3] / "bin" / "tmp-sweep"
ONLY = sys.argv[1:]
PASS = FAIL = 0
FAILED = []
DAY = 86400

SANDBOX = Path(tempfile.mkdtemp(prefix="tmp-sweep-test.")).resolve()
os.chdir(SANDBOX)
OUTSIDE = []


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


def age(path, days):
    """Backdate path and everything inside it by days."""
    t = time.time() - days * DAY
    if os.path.isdir(path) and not os.path.islink(path):
        for top, dirs, files in os.walk(path):
            for n in dirs + files:
                os.utime(os.path.join(top, n), (t, t), follow_symlinks=False)
    os.utime(path, (t, t), follow_symlinks=False)


def entry(root, name, days, files=("a.txt",)):
    p = root / name
    p.mkdir(parents=True, exist_ok=True)
    for f in files:
        (p / f).write_text("x" * 100)
    age(p, days)
    return p


def root(case):
    r = SANDBOX / case / "T"
    r.mkdir(parents=True)
    # An aged match beside the root: a sweep that escapes --root deletes it.
    OUTSIDE.append(entry(SANDBOX / case, "loopy-outside", 30))
    return r


def sweep(*args, env=None):
    run_env = os.environ.copy()
    run_env.setdefault("TMP_SWEEP_THIN_CMD", "")
    if env:
        run_env.update(env)
    return subprocess.run([sys.executable, "-I", str(SCRIPT), *args],
                          capture_output=True, text=True, timeout=120, env=run_env)


def names(r):
    return sorted(os.listdir(r))


def wait_for(cond, deadline=10.0):
    end = time.time() + deadline
    while time.time() < end:
        if cond():
            return True
        time.sleep(0.02)
    return False


def holds(pid, path):
    out = subprocess.run(["lsof", "-a", "-p", str(pid), "-Fn"],
                         capture_output=True, text=True).stdout
    return f"n{os.path.realpath(path)}" in out.splitlines()


if want("T1"):  # prompt-lab diffs go after 2 days
    r = root("T1")
    entry(r, "loopy-prompt-lab-diff-old", 3)
    entry(r, "loopy-prompt-lab-diff-new", 1)
    p = sweep("--root", str(r))
    ok("T1 exit", 0, p.returncode)
    ok("T1 kept", ["loopy-prompt-lab-diff-new"], names(r))

if want("T2"):  # test/eval prefixes go after 2 days; recent stays
    r = root("T2")
    entry(r, "loopy-sandbox-old", 3)
    entry(r, "loopy-sandbox-new", 1)
    entry(r, "planlab-analyzer-old", 3)
    entry(r, "health-ratchet-old", 3)
    entry(r, "e2e-skills-old", 3)
    entry(r, "steward-old", 3)
    (r / "loopy-capstone.json").write_text("{}")
    age(r / "loopy-capstone.json", 3)
    sweep("--root", str(r))
    ok("T2 kept", ["loopy-sandbox-new"], names(r))

if want("T3"):  # one recent file deep inside keeps the whole entry
    r = root("T3")
    p = entry(r, "loopy-prompt-lab-diff-busy", 10)
    deep = p / "a" / "b"
    deep.mkdir(parents=True)
    age(p, 10)
    (deep / "fresh.log").write_text("still writing")
    os.utime(p, (time.time() - 10 * DAY,) * 2)
    sweep("--root", str(r))
    ok("T3 kept", ["loopy-prompt-lab-diff-busy"], names(r))

if want("T4"):  # names that do not match stay however old
    r = root("T4")
    entry(r, "consult-old", 60)
    entry(r, "xloopy-old", 60)
    sweep("--root", str(r))
    ok("T4 kept", ["consult-old", "xloopy-old"], names(r))

if want("T5"):  # an open file or a working directory inside keeps an entry
    r = root("T5")
    held = entry(r, "loopy-held", 30)
    cwd = entry(r, "loopy-cwd", 30)
    entry(r, "loopy-free", 30)
    holder = subprocess.Popen([sys.executable, "-c",
                               "import sys,time; f=open(sys.argv[1]); time.sleep(60)",
                               str(held / "a.txt")])
    worker = subprocess.Popen(["/bin/sleep", "60"], cwd=cwd)
    try:
        wait_for(lambda: holds(holder.pid, held / "a.txt"))
        wait_for(lambda: holds(worker.pid, cwd))
        sweep("--root", str(r))
        ok("T5 kept", ["loopy-cwd", "loopy-held"], names(r))
    finally:
        holder.kill()
        worker.kill()
        holder.wait()
        worker.wait()

if want("T6"):  # a symlink is removed as a link; its target stays
    r = root("T6")
    target = entry(SANDBOX / "T6", "target-dir", 30)
    link = r / "loopy-link"
    link.symlink_to(target)
    os.utime(link, (time.time() - 30 * DAY,) * 2, follow_symlinks=False)
    sweep("--root", str(r))
    ok("T6 link gone", [], names(r))
    ok("T6 target intact", ["a.txt"], sorted(os.listdir(target)))

if want("T8"):  # an unusable root is refused before anything is read
    r = root("T8")
    entry(r, "loopy-old", 30)
    for bad in ("", "relative/dir", str(Path.home()), "/", str(r / "missing")):
        p = sweep("--root", bad)
        ok(f"T8 refused {bad!r}", 2, p.returncode)
    ok("T8 untouched", ["loopy-old"], names(r))

if want("T10"):  # /private/tmp: claude-<uid>, s/*, and inactive planlab-lane-*-dev
    ptmp = SANDBOX / "T10" / "tmp"
    ptmp.mkdir(parents=True)
    uid = os.getuid()
    cdir = ptmp / f"claude-{uid}"
    entry(cdir, "old-top", 3)
    entry(cdir, "fresh-top", 1)
    entry(cdir / "s", "old-sess", 3)
    entry(cdir / "s", "fresh-sess", 1)
    entry(ptmp, "planlab-lane-10-dev", 3)
    active_lane = entry(ptmp, "planlab-lane-7-dev", 3)
    entry(ptmp, "unrelated-old", 30)
    worker = subprocess.Popen(["/bin/sleep", "60"], cwd=active_lane)
    try:
        wait_for(lambda: holds(worker.pid, active_lane))
        p = sweep("--private-tmp", str(ptmp))
        ok("T10 exit", 0, p.returncode)
        ok("T10 top tmp kept", [f"claude-{uid}", "planlab-lane-7-dev", "unrelated-old"], names(ptmp))
        ok("T10 claude top kept", ["fresh-top", "s"], names(cdir))
        ok("T10 claude s kept", ["fresh-sess"], names(cdir / "s"))
    finally:
        worker.kill()
        worker.wait()

if want("T11"):  # inactive .next* caches go after 3d; active parent app dir protects .next
    wt = SANDBOX / "T11" / "wt"
    stale_app = wt / "feat" / "idle" / "application"
    active_app = wt / "feat" / "live" / "application"
    fresh_app = wt / "feat" / "fresh" / "application"
    entry(stale_app, ".next", 4)
    entry(stale_app, ".next-smoke", 4)
    entry(stale_app, ".next-custom", 4)
    entry(active_app, ".next", 4)
    entry(fresh_app, ".next", 1)
    # Inside node_modules must be pruned and untouched
    nm_next = entry(stale_app / "node_modules" / "pkg", ".next", 10)
    worker = subprocess.Popen(["/bin/sleep", "60"], cwd=active_app)
    try:
        wait_for(lambda: holds(worker.pid, active_app))
        # Dry-run deletes nothing
        p_dry = sweep("-n", "--next-root", str(wt))
        ok("T11 dry exit", 0, p_dry.returncode)
        ok("T11 dry keeps .next", True, (stale_app / ".next").exists())
        p = sweep("--next-root", str(wt))
        ok("T11 exit", 0, p.returncode)
        ok("T11 stale .next gone", False, (stale_app / ".next").exists())
        ok("T11 stale .next-smoke gone", False, (stale_app / ".next-smoke").exists())
        ok("T11 stale .next-custom gone", False, (stale_app / ".next-custom").exists())
        ok("T11 active .next kept", True, (active_app / ".next").exists())
        ok("T11 fresh .next kept", True, (fresh_app / ".next").exists())
        ok("T11 node_modules pruned", True, nm_next.exists())
    finally:
        worker.kill()
        worker.wait()

if want("T12"):  # skill-evals local-fixtures: lock mtime protects daily-used fixtures; staging dirs swept; -n is read-only
    fdir = SANDBOX / "T12" / "local-fixtures"
    fdir.mkdir(parents=True)
    entry(fdir, "old-unlocked", 4)
    entry(fdir, "old-locked", 4)
    entry(fdir, "old-used-recently", 5)
    entry(fdir, "recent-fixture", 1)
    entry(fdir, ".orphan.building-abc123", 4)
    entry(fdir, ".orphan.old-def456", 4)
    entry(fdir, ".active.building-999999", 1)
    # Touch lock file 1d ago to simulate a rollout cloning an older fixture
    used_lock = fdir / ".old-used-recently.lock"
    used_lock.write_text("")
    age(used_lock, 1)
    # Dry-run (-n) must not delete anything and must not create missing lock files
    p_dry = sweep("-n", "--fixtures-dir", str(fdir))
    ok("T12 dry exit", 0, p_dry.returncode)
    ok("T12 dry deletes nothing", True, (fdir / "old-unlocked").exists())
    ok("T12 dry creates no lock", False, (fdir / ".old-unlocked.lock").exists())

    lock_file = fdir / ".old-locked.lock"
    with open(lock_file, "a+") as lf:
        fcntl.flock(lf, fcntl.LOCK_SH)
        p = sweep("--fixtures-dir", str(fdir))
        ok("T12 exit", 0, p.returncode)
        ok("T12 unlocked gone", False, (fdir / "old-unlocked").exists())
        ok("T12 locked kept", True, (fdir / "old-locked").exists())
        ok("T12 recently-used kept", True, (fdir / "old-used-recently").exists())
        ok("T12 recent kept", True, (fdir / "recent-fixture").exists())
        ok("T12 orphan building gone", False, (fdir / ".orphan.building-abc123").exists())
        ok("T12 orphan old gone", False, (fdir / ".orphan.old-def456").exists())
        ok("T12 active building kept", True, (fdir / ".active.building-999999").exists())

if want("T13"):  # low-free-space thinning trigger uses TMP_SWEEP_THIN_CMD
    tdir = SANDBOX / "T13"
    tdir.mkdir(parents=True)
    log = tdir / "thin.log"
    stub = tdir / "tmutil-stub"
    stub.write_text(f"#!/bin/sh\necho \"$@\" >> {log}\n")
    stub.chmod(0o755)
    # Dry-run does not invoke thinning stub
    p_dry = sweep("-n", "--thin-below-gib", "9999999", "--space-path", str(tdir),
                  env={"TMP_SWEEP_THIN_CMD": str(stub)})
    ok("T13 dry exit", 0, p_dry.returncode)
    ok("T13 dry no stub call", False, log.exists())
    # Huge threshold forces trigger against sandbox filesystem with >=100 GiB floor and urgency 4
    p = sweep("--thin-below-gib", "9999999", "--space-path", str(tdir),
              env={"TMP_SWEEP_THIN_CMD": str(stub)})
    ok("T13 trigger exit", 0, p.returncode)
    args_parts = log.read_text().strip().split() if log.exists() else []
    ok("T13 stub args shape", ["thinlocalsnapshots", "/", "4"],
       [args_parts[0], args_parts[1], args_parts[3]] if len(args_parts) == 4 else args_parts)
    ok("T13 stub reclaim >= 100 GiB", True,
       len(args_parts) == 4 and int(args_parts[2]) >= 100 * 2**30)
    # Tiny threshold does not trigger
    log.unlink()
    p2 = sweep("--thin-below-gib", "0.000001", "--space-path", str(tdir),
               env={"TMP_SWEEP_THIN_CMD": str(stub)})
    ok("T13 quiet exit", 0, p2.returncode)
    ok("T13 stub not called", False, log.exists())
    # Empty TMP_SWEEP_THIN_CMD disables trigger even when below threshold
    p3 = sweep("--thin-below-gib", "9999999", "--space-path", str(tdir),
               env={"TMP_SWEEP_THIN_CMD": ""})
    ok("T13 disabled exit", 0, p3.returncode)
    ok("T13 disabled no call", False, log.exists())

if want("T14"):  # default no-flag branch runs cleanly in dry-run with isolated HOME
    fake_home = SANDBOX / "T14" / "home"
    stale_next = fake_home / "dev" / ".worktrees" / "main" / "idle" / "application"
    entry(stale_next, ".next", 5)
    fdir = fake_home / "dev" / "skill-evals" / "local-fixtures"
    entry(fdir, "stale-fx", 5)
    p = sweep("-n", env={"HOME": str(fake_home), "TMP_SWEEP_THIN_CMD": ""})
    ok("T14 default dry exit", 0, p.returncode)
    ok("T14 reports stale .next", True, "next:main/idle/application/.next" in p.stdout)
    ok("T14 reports stale fixture", True, "fixture:stale-fx" in p.stdout)
    ok("T14 dry keeps .next", True, (stale_next / ".next").exists())
    ok("T14 dry keeps fixture", True, (fdir / "stale-fx").exists())
    ok("T14 dry creates no lock", False, (fdir / ".stale-fx.lock").exists())

if want("T15"):  # fail closed when lsof returns empty/error; summary reports free & unmatched tmp
    r = root("T15")
    entry(r, "loopy-old", 5)
    entry(r, "unmatched-big", 5)
    empty_lsof = SANDBOX / "T15" / "empty-lsof"
    empty_lsof.write_text("#!/bin/sh\nexit 0\n")
    empty_lsof.chmod(0o755)
    p_fail = sweep("--root", str(r), env={"TMP_SWEEP_LSOF_CMD": str(empty_lsof)})
    ok("T15 empty lsof exits 2", 2, p_fail.returncode)
    ok("T15 nothing deleted on lsof failure", True, (r / "loopy-old").exists())
    p_ok = sweep("--root", str(r))
    ok("T15 normal exit", 0, p_ok.returncode)
    ok("T15 summary has free & unmatched", True,
       "free " in p_ok.stdout and "unmatched tmp " in p_ok.stdout)

if want("T9"):  # guard: nothing beside any root was touched
    ok("T9 outside intact", [True] * len(OUTSIDE), [o.exists() for o in OUTSIDE])

shutil.rmtree(SANDBOX)
print(f"tmp-sweep: {PASS} passed, {FAIL} failed" + (f" ({' '.join(FAILED)})" if FAILED else ""))
sys.exit(1 if FAIL else 0)
