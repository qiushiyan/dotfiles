#!/usr/bin/env python3
# Only untouched, unopened scratch and inactive .next* past their age go; links go as links; fixture pruning delegates to agent-experiments; snapshot thinning gates on TM destination and a recent backup; lsof fails closed; bad roots are refused.
# covers: scripts/.local/bin/tmp-sweep
"""
Usage: python3 test_tmp_sweep.py [T1 T4 ...]

ISOLATION. Every case passes explicit sandbox target flags (--root,
--private-tmp, --next-root, --prune-fixtures, --thin-below-gib) inside this
suite's temporary sandbox, so the real temp folder, /private/tmp, ~/dev,
agent-experiments, and Time Machine are never touched. Each sandbox also holds an aged
loopy-* entry beside the root, which T9 asserts survives every case.
"""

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
    nm_next = entry(stale_app / "node_modules" / "pkg", ".next", 10)
    worker = subprocess.Popen(["/bin/sleep", "60"], cwd=active_app)
    try:
        wait_for(lambda: holds(worker.pid, active_app))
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

if want("T12"):  # fixture pruning delegates to agent-experiments fixture prune (passing -n on dry-run)
    tdir = SANDBOX / "T12"
    tdir.mkdir(parents=True)
    log = tdir / "agent-experiments.log"
    stub = tdir / "agent-experiments-stub"
    stub.write_text(f"#!/bin/sh\necho \"$@\" >> {log}\necho \"pruned 1 entries, 1.0 GiB\"\n")
    stub.chmod(0o755)
    p_dry = sweep("-n", "--prune-fixtures", env={"TMP_SWEEP_AGENT_EXPERIMENTS_CMD": str(stub)})
    ok("T12 dry exit", 0, p_dry.returncode)
    p_run = sweep("--prune-fixtures", env={"TMP_SWEEP_AGENT_EXPERIMENTS_CMD": str(stub)})
    ok("T12 run exit", 0, p_run.returncode)
    ok("T12 calls", ["fixture prune --days 3 -n", "fixture prune --days 3"],
       log.read_text().strip().splitlines())
    ok("T12 forwards output", True, "fixtures: pruned 1 entries" in p_run.stdout)

if want("T13"):  # low-free-space thinning gates on TM destination, >=100 GiB floor, urgency 4, and -n
    tdir = SANDBOX / "T13"
    tdir.mkdir(parents=True)
    log = tdir / "thin.log"
    backups = tdir / "backups"
    stub_diskutil = tdir / "diskutil"
    stub_diskutil.write_text(f"#!/bin/sh\n[ \"$3\" = '{tdir}/T7 Backup' ] && cat {backups}\n")
    stub_diskutil.chmod(0o755)
    stub_with_dest = tdir / "tmutil-with-dest"
    stub_with_dest.write_text(
        f"#!/bin/sh\n"
        f"if [ \"$1\" = destinationinfo ]; then printf 'Name          : T7 Backup\\nMount Point   : {tdir}/T7 Backup\\n'; exit 0; fi\n"
        f"echo \"$@\" >> {log}\n"
    )
    stub_with_dest.chmod(0o755)

    def finished(hours_ago):
        backups.write_text("".join(
            time.strftime("|   Name:        com.apple.TimeMachine.%Y-%m-%d-%H%M%S.backup\n",
                          time.localtime(time.time() - h * 3600)) for h in (hours_ago + 1, hours_ago)))

    finished(1)
    with_dest = {"TMP_SWEEP_THIN_CMD": str(stub_with_dest), "TMP_SWEEP_DISKUTIL_CMD": str(stub_diskutil)}
    stub_no_dest = tdir / "tmutil-no-dest"
    stub_no_dest.write_text(
        f"#!/bin/sh\n"
        f"if [ \"$1\" = destinationinfo ]; then echo 'No destinations configured.' >&2; exit 1; fi\n"
        f"echo \"$@\" >> {log}\n"
    )
    stub_no_dest.chmod(0o755)

    # No TM destination (mac/mini): never thins even below threshold
    p_nodest = sweep("--thin-below-gib", "9999999", env={"TMP_SWEEP_THIN_CMD": str(stub_no_dest)})
    ok("T13 no-dest exit", 0, p_nodest.returncode)
    ok("T13 no-dest skips thin", False, log.exists())

    # With TM destination + dry-run: does not call thinlocalsnapshots
    p_dry = sweep("-n", "--thin-below-gib", "9999999", env=with_dest)
    ok("T13 dry exit", 0, p_dry.returncode)
    ok("T13 dry no stub call", False, log.exists())

    # With TM destination below threshold: calls thinlocalsnapshots / <>=100GiB> 4
    p = sweep("--thin-below-gib", "9999999", env=with_dest)
    ok("T13 trigger exit", 0, p.returncode)
    args_parts = log.read_text().strip().split() if log.exists() else []
    ok("T13 stub args shape", ["thinlocalsnapshots", "/", "4"],
       [args_parts[0], args_parts[1], args_parts[3]] if len(args_parts) == 4 else args_parts)
    ok("T13 stub reclaim >= 100 GiB", True,
       len(args_parts) == 4 and int(args_parts[2]) >= 100 * 2**30)

    # Above threshold or threshold 0: does not thin
    log.unlink()
    p2 = sweep("--thin-below-gib", "0.000001", env=with_dest)
    ok("T13 quiet exit", 0, p2.returncode)
    ok("T13 quiet no call", False, log.exists())
    p3 = sweep("--thin-below-gib", "0", env=with_dest)
    ok("T13 zero exit", 0, p3.returncode)
    ok("T13 zero no call", False, log.exists())

    # The last backup is stale, or the drive is gone: the snapshots are the only copy, so they stay
    finished(4)
    p_stale = sweep("--thin-below-gib", "9999999", env=with_dest)
    ok("T13 stale backup keeps snapshots", (0, False, True),
       (p_stale.returncode, log.exists(), "kept local snapshots" in p_stale.stdout))
    backups.unlink()
    p_gone = sweep("--thin-below-gib", "9999999", env=with_dest)
    ok("T13 unreadable backup keeps snapshots", (0, False, True),
       (p_gone.returncode, log.exists(), "kept local snapshots" in p_gone.stdout))

if want("T14"):  # default no-flag branch runs cleanly in dry-run with isolated HOME
    fake_home = SANDBOX / "T14" / "home"
    stale_next = fake_home / "dev" / ".worktrees" / "main" / "idle" / "application"
    entry(stale_next, ".next", 5)
    se_stub = SANDBOX / "T14" / "se-stub"
    se_log = SANDBOX / "T14" / "se.log"
    se_stub.write_text(f"#!/bin/sh\necho \"$@\" >> {se_log}\n")
    se_stub.chmod(0o755)
    tm_stub = SANDBOX / "T14" / "tm-stub"
    tm_stub.write_text("#!/bin/sh\nexit 1\n")
    tm_stub.chmod(0o755)
    p = sweep("-n", env={"HOME": str(fake_home),
                         "TMP_SWEEP_AGENT_EXPERIMENTS_CMD": str(se_stub),
                         "TMP_SWEEP_THIN_CMD": str(tm_stub)})
    ok("T14 default dry exit", 0, p.returncode)
    ok("T14 reports stale .next", True, "next:main/idle/application/.next" in p.stdout)
    ok("T14 delegated fixture prune -n", "fixture prune --days 3 -n", se_log.read_text().strip())
    ok("T14 dry keeps .next", True, (stale_next / ".next").exists())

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
