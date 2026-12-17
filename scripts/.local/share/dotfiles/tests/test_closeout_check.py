#!/usr/bin/env python3
# A merged PR's lines never claim done or go where a read failed, a person decides, or a post is unsettled; reads only.
# covers: scripts/.local/share/dotfiles/planlab-skills/pl-closeout/scripts/closeout_check.py scripts/.local/share/dotfiles/planlab-skills/pl-closeout/domains/*
"""
Usage: python3 test_closeout_check.py [C1 C4 ...]

ISOLATION. The check's commands go through a fake runner that answers from
canned output and records every argv, so no gh, planlab, brief or git call
reaches the network or this machine's state. It runs from a temporary
directory, which is no checkout, so the check falls back to HOME, a
temporary directory too.
"""

from datetime import date
import importlib.util
import json
import os
from pathlib import Path
import sys
import tempfile

SCRIPT = Path(__file__).resolve().parents[1] / "planlab-skills" / "pl-closeout" / "scripts" / "closeout_check.py"
spec = importlib.util.spec_from_file_location("closeout_check", SCRIPT)
cc = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cc)

ONLY = sys.argv[1:]
PASS = FAIL = 0
FAILED = []
SANDBOX = Path(tempfile.mkdtemp(prefix="closeout-check-test.")).resolve()
os.chdir(SANDBOX)
HOME = SANDBOX / "home"
HOME.mkdir()

SHA = "9747bcdf7e874616160cce850e8c746511c3fa05"
HEAD_SHA = "1111111111111111111111111111111111111111"
PR = {"number": 12139, "state": "MERGED", "mergedAt": "2026-11-22T13:03:00Z", "mergeCommit": {"oid": SHA},
      "headRefName": "loopy/memory-saves", "headRefOid": HEAD_SHA, "baseRefName": "develop",
      "isCrossRepository": False, "title": "feat(loopy): keep what a planner asks", "url": "u"}


def ok(name, expected, actual):
    global PASS, FAIL
    if expected == actual:
        PASS += 1
    else:
        FAIL += 1
        FAILED.append(name)
        print(f"FAIL {name}\n  expected: {expected!r}\n  actual:   {actual!r}")


BEFORE_HOLD, HELD = date(2027, 1, 3), date(2027, 1, 4)
_check = cc.check
cc.check = lambda *args, today=BEFORE_HOLD: _check(*args, today)  # no case reads the machine's date


def want(case):
    return not ONLY or case in ONLY


def fake(answers):
    """A runner answering each argv by the first key it starts with; every call recorded."""
    calls = []

    def runner(argv, cwd=None):
        calls.append(argv)
        joined = " ".join(argv)
        for key, answer in answers.items():
            if joined.startswith(key) or key in joined:
                return (*answer, "")[:3]
        return 1, "", ""
    return runner, calls


def base(**over):
    answers = {
        "gh pr view": (0, json.dumps(PR)),
        "gh pr diff": (0, "packages/loopy/src/agent/x.ts\napplication/src/app/page.tsx\ndocs/loopy/specs/s.md\n"),
        "backstage loopy status": (0, json.dumps({"ref": {"app": {"contains": True}, "master": {"contains": False}}})),
        "owed_reads.py": (0, json.dumps({"reads": [
            {"name": "driven", "state": "open", "history": []},
            {"name": "week", "state": "open", "history": [{"verdict": "partial"}], "lookAgain": "5 days after it serves",
             "ifShort": "drive one on a lane"},
            {"name": "old", "state": "closed", "history": [{"verdict": "confirmed"}]}]})),
        "backstage loopy announce": (0, json.dumps([{"id": "a1", "state": "draft", "title": "Loopy remembers", "notify": ["U1"]}])),
        "git ls-remote": (0, f"{HEAD_SHA}\trefs/heads/loopy/memory-saves\n"),
        "brief closeout": (0, json.dumps({"anchor": {"slug": "loopy/memory-saves"}, "candidates": [],
                                          "cleanup": [{"step": "brief", "command": "brief delete memory-saves"},
                                                      {"step": "worktree", "command": "gwt remove /w/loopy/memory-saves --keep-branch --expect-head x"},
                                                      {"step": "branch", "hold": "the local tip x is not the merged PR's head y"}]})),
    }
    answers.update(over)
    return answers


def by_area(lines):
    return [(l["area"], l["state"]) for l in lines]


if want("C1"):  # a Loopy merge: both surfaces on the merge commit, reads by verdict, the brief and a held cleanup
    runner, calls = fake(base())
    lines, error = cc.check(12139, SANDBOX, HOME, runner)
    ok("C1 no error", None, error)
    ok("C1 in each region the app serves and the master owes", [("ship", "done"), ("ship", "owes")] * 2,
       [x for x in by_area(lines) if x[0] == "ship"])
    ok("C1 reads: unjudged, waiting on a clause, done",
       [("check", "judge"), ("check", "waits"), ("check", "done")], [x for x in by_area(lines) if x[0] == "check"])
    checks = {l["what"].split(":")[0]: l["what"] for l in lines if l["area"] == "check"}
    ok("C1 a read short of its criterion carries its own look-again and fallback; an older read asks for when",
       (True, True, True, False),
       ("look again 5 days after it serves" in checks["read week"], "if short: drive one on a lane" in checks["read week"],
        "when to look again" in checks["read driven"], "if short" in checks["read driven"]))
    ok("C1 the spent brief owes", True, ("handoffs", "owes") in by_area(lines))
    held = [l for l in lines if l["area"] == "cleanup"]
    ok("C1 remote branch delete owes first, then worktree command owes and branch hold is judged",
       [("cleanup", "owes"), ("cleanup", "owes"), ("cleanup", "judge")],
       [(l["area"], l["state"]) for l in held])
    ok("C1 remote delete uses force-with-lease on the merged head before gwt remove", True,
       held[0]["what"].startswith(f"git push origin --force-with-lease=refs/heads/loopy/memory-saves:{HEAD_SHA} --delete loopy/memory-saves")
       and held[1]["what"].startswith("gwt remove"))
    ok("C1 the brief closeout runs on the PR's head branch", True,
       ["brief", "closeout", "loopy/memory-saves", "--json"] in calls)
    ok("C1 the serving read is the merge commit, in each region", True,
       all(["planlab", "--region", region, "backstage", "loopy", "status", "--ref", SHA, "--json"] in calls for region in ("eu", "us")))

if want("C2"):  # EU serves and US does not: never one "serves"; from 4 January US waits for a person, saying how far behind
    def serves(app, target):
        return (0, json.dumps({"ref": {"app": {"contains": app, "target": target}, "master": {"contains": app, "target": target}}}))
    split = base(**{"gh pr diff": (0, "application/src/app/page.tsx\n"),
                    "--region eu backstage loopy status": serves(True, "eu0"), "--region us backstage loopy status": serves(False, "us0"),
                    "git rev-list --count us0..eu0": (0, "12\n"),
                    "git diff --name-only --diff-filter=A us0..eu0": (0, "packages/db-schema/prisma/schema/migrations/1_a/migration.sql\n")})
    del split["backstage loopy status"]
    for name, today, state in (("the day before", BEFORE_HOLD, "owes"), ("from 4 January", HELD, "waits")):
        runner, calls = fake(split)
        lines, error = cc.check(12139, SANDBOX, HOME, runner, today=today)
        ships = [l for l in lines if l["area"] == "ship"]
        ok(f"C2 {name}", [("EU", "done"), ("US", state)], [(l["what"][:2], l["state"]) for l in ships])
    ok("C2 a held US says its gap and points at the rule", (True, "domains/app.md"),
       ("12 commits and 1 migration behind EU" in ships[1]["what"], ships[1]["note"]))
    unread = {**split, "--region us backstage loopy status": (1, "no token")}
    for today in (BEFORE_HOLD, HELD):
        lines, error = cc.check(12139, SANDBOX, HOME, fake(unread)[0], today=today)
        ok(f"C2 an unread US on {today} is judged, never done or held", "judge",
           next(l["state"] for l in lines if l["what"].startswith("US app")))

if want("C4"):  # an unmerged PR is refused, and nothing after the PR read runs
    runner, calls = fake(base(**{"gh pr view": (0, json.dumps({**PR, "state": "OPEN"}))}))
    lines, error = cc.check(12139, SANDBOX, HOME, runner)
    ok("C4 refused", (None, True), (lines, "open" in (error or "")))
    ok("C4 only the PR was read", 1, len(calls))

if want("C5"):  # unreadable sources become judge lines, never a crash; unmapped paths are named
    runner, calls = fake(base(**{"gh pr diff": (0, "packages/loopy/a.ts\nwebsite/index.html\n"),
                                 "backstage loopy status": (1, "not logged in"),
                                 "owed_reads.py": (1, ""), "backstage loopy announce": (1, ""),
                                 "git ls-remote": (1, ""), "brief closeout": (1, "")}))
    lines, error = cc.check(12139, SANDBOX, HOME, runner)
    ok("C5 no error", None, error)
    ok("C5 every unread source is a judge line", True,
       all(l["state"] == "judge" for l in lines if l["area"] in ("check", "tell", "handoffs", "cleanup") or l["what"].startswith(("EU", "US"))))
    ok("C5 the unmapped top directory is named", True, any("paths no domain names: website" in l["what"] for l in lines))

if want("C6"):  # every command the check runs is one of its reads, whatever the merge touched
    READS = (["gh", "pr", "view"], ["gh", "pr", "diff"], ["planlab", "--region", "eu", "backstage", "loopy", "status"],
             ["planlab", "--region", "us", "backstage", "loopy", "status"], ["git", "rev-list", "--count"], ["git", "diff", "--name-only"],
             ["python3", ".agents/skills/pl-loopy-handoff-distill/scripts/owed_reads.py"],
             ["planlab", "--region", "eu", "backstage", "loopy", "announce", "list"], ["brief", "closeout"],
             ["git", "ls-remote", "--heads", "origin"], ["bench", "tasks", "get"])
    every = "\n".join(p for _, prefixes, _ in cc.DOMAINS for p in prefixes) + "\nwebsite/x\n"
    runner, calls = fake(base(**{"gh pr view": (0, json.dumps({**PR, "body": "Fixes NIC-11"})),
                                 "gh pr diff": (0, every)}))
    cc.check(12139, SANDBOX, HOME, runner)
    ok("C6 nothing but its reads", [], [a for a in calls if not any(a[:len(r)] == r for r in READS)])

if want("C9"):  # no marker names the PR: done, not a failed read; a partial read of verdicts: judged
    runner, calls = fake(base(**{"owed_reads.py": (1, "", "no `**Closing read owed** (#12139)` marker on origin/develop")}))
    lines, error = cc.check(12139, SANDBOX, HOME, runner)
    ok("C9 no marker is done", [("check", "done")], [x for x in by_area(lines) if x[0] == "check"])
    runner, calls = fake(base(**{"owed_reads.py": (1, "", "Traceback (most recent call last):")}))
    lines, error = cc.check(12139, SANDBOX, HOME, runner)
    ok("C9 a crash is not taken for no marker", [("check", "judge")], [x for x in by_area(lines) if x[0] == "check"])
    runner, calls = fake(base(**{"owed_reads.py": (1, json.dumps({"reads": [{"name": "driven", "state": "open", "history": []}]}))}))
    lines, error = cc.check(12139, SANDBOX, HOME, runner)
    ok("C9 an unread verdict is a judge line beside the reads", [("check", "judge"), ("check", "judge")],
       [x for x in by_area(lines) if x[0] == "check"])

def ship_done(lines):
    return [l["what"] for l in lines if l["area"] == "ship" and l["state"] == "done"]


if want("C10"):  # "no deployed surface" only when every changed path was read and none can serve
    for name, diff in (("unread paths", (1, "")), ("an unmapped service", (0, "services/meeting-relay/x.ts\n")),
                       ("infra alone", (0, "infra/production/x.tf\n"))):
        runner, calls = fake(base(**{"gh pr diff": diff}))
        lines, error = cc.check(12139, SANDBOX, HOME, runner)
        ok(f"C10 {name} is not called surface-free", [], [w for w in ship_done(lines) if w.startswith("no deployed surface")])

if want("C12"):  # a failed fetch leaves "no marker" unproven
    runner, calls = fake(base(**{"owed_reads.py": (1, "", "git fetch failed, reading a possibly stale origin/develop: x\n"
                                                         "no `**Closing read owed** (#12139)` marker on origin/develop")}))
    lines, error = cc.check(12139, SANDBOX, HOME, runner)
    ok("C12 a stale develop is judged", [("check", "judge")], [x for x in by_area(lines) if x[0] == "check"])

if want("C13"):  # an error answered as JSON is an unread source, never a crash or a clean result
    runner, calls = fake(base(**{"backstage loopy announce": (1, json.dumps({"error": "unauthorized"})),
                                 "brief closeout": (1, json.dumps({"error": "no folder"}))}))
    lines, error = cc.check(12139, SANDBOX, HOME, runner)
    ok("C13 announcement error is judged", [("tell", "judge")], [x for x in by_area(lines) if x[0] == "tell"])
    ok("C13 brief error is judged", [("handoffs", "judge")], [x for x in by_area(lines) if x[0] == "handoffs"])

if want("C14"):  # a retired anchor is the sweep's call, not owed forever
    runner, calls = fake(base(**{"brief closeout": (0, json.dumps({
        "anchor": {"slug": "memory-saves", "done": True, "retired": "2026-11-23"}, "candidates": [],
        "cleanup": [{"step": "worktree", "command": "gwt remove /w --expect-head x", "note": "this session is inside it — run from /m"}]}))}))
    lines, error = cc.check(12139, SANDBOX, HOME, runner)
    ok("C14 retired anchor is judged", [("handoffs", "judge")], [x for x in by_area(lines) if x[0] == "handoffs"])

if want("C15"):  # each state a source can be in has its line
    runner, calls = fake(base(**{
        "gh pr diff": (0, "packages/loopy/a.ts\nbench/b.ts\nservices/steward/c.ts\ninfra/production/d.tf\n.agents/skills/e/SKILL.md\n"
                          "taodesk/app/page.tsx\n"),
        "owed_reads.py": (0, json.dumps({"reads": [{"name": "waiver", "state": "for a person", "history": []}]})),
        "backstage loopy announce": (0, json.dumps([
            {"id": "a1", "state": "posted", "message": {"permalink": "https://slack/p1"}},
            {"id": "a2", "state": "draft", "title": "internal", "notify": ["none"]}])),
        "brief closeout": (0, json.dumps({"anchor": None, "candidates": [{"slug": "next-one"}], "cleanup": []}))}))
    lines, error = cc.check(12139, SANDBOX, HOME, runner)
    ok("C15 read for a person waits", [("check", "waits")], [x for x in by_area(lines) if x[0] == "check"])
    ok("C15 posted done, untagged judged", [("tell", "done"), ("tell", "judge")], [x for x in by_area(lines) if x[0] == "tell"])
    ok("C15 a candidate brief is judged", [("handoffs", "judge")], [x for x in by_area(lines) if x[0] == "handoffs"])
    notes = {l["note"] for l in lines if l["area"] == "ship" and l["state"] == "judge"}
    ok("C15 bench, tooling and taodesk each point at their note", True,
       {"domains/bench.md", "domains/tooling.md", "domains/taodesk.md"} <= notes)
    ok("C15 no Steward release is routed", False, any("steward" in l["what"] for l in lines if l["area"] == "ship"))
    ok("C15 infrastructure needs a decision", True, any("apply" in l["what"] and l["state"] != "done" for l in lines))

if want("C24"):
    frozen = "bench/src/app/api/steward/commands/route.ts"
    ok("C24 only active Bench paths route to Bench", {"frozen": [frozen], "bench": ["bench/a.ts"]},
       cc.domains_of([frozen, "bench/a.ts"]))
    runner, calls = fake(base(**{"gh pr diff": (0, "packages/search-contract/src/operations.ts")}))
    lines, error = cc.check(12139, SANDBOX, HOME, runner)
    ok("C24 the contract reaches both callers and the service", {"EU app", "EU master", "search:"},
       {prefix for prefix in ("EU app", "EU master", "search:") if any(l["what"].startswith(prefix) for l in lines)})
    for product, domain in [("backstage", "app"), ("session-replay", "app"), ("future", "unmapped")]:
        path = f"distributions/{product}/src/x"
        ok("C24 only known app distributions trigger regional checks " + product, {domain: [path]}, cc.domains_of([path]))
    for path, domain in (("services/search/x", "search"), ("infra/common/terraform/main.tf", "infra"),
                         ("infra/distro/x", "distro"), ("site/content/x", "site"),
                         ("distributions/nextera/src/server.ts", "distro"),
                         (".github/workflows/release-distro.yml", "distro")):
        runner, calls = fake(base(**{"gh pr diff": (0, path)}))
        lines, error = cc.check(12139, SANDBOX, HOME, runner)
        ok("C24 classify " + path, {domain: [path]}, cc.domains_of([path]))
        if domain == "distro":
            ok("C24 one distribution decision for " + path, 1, sum(l["area"] == "ship" for l in lines))
        ok("C24 never clear " + path + " by default", ([], True),
           (ship_done(lines), any(l["area"] == "ship" and l["state"] in ("judge", "waits") for l in lines)))

if want("C18"):  # an @channel draft waits for the owner; an ordinary one is judged
    runner, calls = fake(base(**{"backstage loopy announce": (0, json.dumps([
        {"id": "d1", "state": "draft", "title": "Model switch", "notify": ["channel"]},
        {"id": "d2", "state": "draft", "title": "Fix bell", "notify": ["none"]},
    ]))}))
    lines, error = cc.check(12139, SANDBOX, HOME, runner)
    tells = [l for l in lines if l["area"] == "tell"]
    ok("C18 channel draft waits, ordinary draft is judged", [("tell", "waits"), ("tell", "judge")],
       [(l["area"], l["state"]) for l in tells])

if want("C19"):  # unsettled (sending/unknown) and retracted announcements are not treated as drafts to send/discard
    runner, calls = fake(base(**{"backstage loopy announce": (0, json.dumps([
        {"id": "u1", "state": "unknown", "title": "Uncertain", "notify": ["none"], "message": {"postId": "p99"}},
        {"id": "s1", "state": "sending", "title": "In flight", "notify": ["channel"], "message": {"postId": "p98"}},
        {"id": "r1", "state": "retracted", "title": "Pulled back", "notify": ["none"]},
    ]))}))
    lines, error = cc.check(12139, SANDBOX, HOME, runner)
    tells = [l for l in lines if l["area"] == "tell"]
    ok("C19 states: unknown owes settle, sending owes settle, retracted done",
       [("tell", "owes"), ("tell", "owes"), ("tell", "done")], [(l["area"], l["state"]) for l in tells])
    ok("C19 unsettled posts name posts settle with postId", True,
       "posts settle p99" in tells[0]["what"] and "posts settle p98" in tells[1]["what"])

if want("C20"):  # direct support ticket URL in PR body surfaces a ticket line and tells the announcement step
    pr_with_ticket = {**PR, "body": "Origin: https://support.planlab.ai/t/CC-28 and UTF-8 fix"}
    runner, calls = fake(base(**{
        "gh pr view": (0, json.dumps(pr_with_ticket)),
        "backstage loopy announce": (0, json.dumps([])),
    }))
    lines, error = cc.check(12139, SANDBOX, HOME, runner)
    tickets = [l for l in lines if l["area"] == "ticket"]
    tells = [l for l in lines if l["area"] == "tell"]
    ok("C20 emits one canonical staff ticket line", 1, len(tickets))
    ok("C20 canonicalizes /t/ to /staff/t/", True,
       "https://support.planlab.ai/staff/t/CC-28" in tickets[0]["what"])
    ok("C20 tell line carries the ticket hint and ignores UTF-8", True,
       "https://support.planlab.ai/staff/t/CC-28" in tells[0]["what"] and "UTF-8" not in tells[0]["what"])

if want("C21"):  # Bench card in PR body resolves its linked support ticket, and degrades cleanly if bench fails
    pr_with_card = {**PR, "body": "Fixes NIC-11"}
    runner, calls = fake(base(**{
        "gh pr view": (0, json.dumps(pr_with_card)),
        "backstage loopy announce": (0, json.dumps([])),
        "bench tasks get NIC-11": (0, json.dumps({
            "key": "NIC-11",
            "description": "From https://support.planlab.ai/staff/t/COSTAINGROUPA1331-6",
        })),
    }))
    lines, error = cc.check(12139, SANDBOX, HOME, runner)
    tickets = [l for l in lines if l["area"] == "ticket"]
    tells = [l for l in lines if l["area"] == "tell"]
    ok("C21 resolves ticket through Bench card", True,
       len(tickets) == 1 and "COSTAINGROUPA1331-6" in tickets[0]["what"])
    ok("C21 tell line names both the card and the ticket", True,
       "cards: NIC-11" in tells[0]["what"] and "COSTAINGROUPA1331-6" in tells[0]["what"])
    runner2, _ = fake(base(**{
        "gh pr view": (0, json.dumps(pr_with_card)),
        "backstage loopy announce": (0, json.dumps([])),
        "bench tasks get NIC-11": (1, "", "not logged in"),
    }))
    lines2, error2 = cc.check(12139, SANDBOX, HOME, runner2)
    ok("C21 bench failure does not crash and still lists card on tell", (None, [], True),
       (error2, [l for l in lines2 if l["area"] == "ticket"],
        any("cards: NIC-11" in l["what"] for l in lines2 if l["area"] == "tell")))

if want("C25"):  # remote branch on origin: delete when at merged head, done when gone, judge when moved/unread, skip forks & base/protected
    no_local = {"brief closeout": (0, json.dumps({"anchor": None, "candidates": [], "cleanup": []}))}
    # Gone on origin -> done
    runner, calls = fake(base(**no_local, **{"git ls-remote": (0, "")}))
    lines, _ = cc.check(12139, SANDBOX, HOME, runner)
    ok("C25 already deleted on origin is done", [("cleanup", "done")],
       [(l["area"], l["state"]) for l in lines if l["area"] == "cleanup"])
    # Moved past merged head -> judge, never owes
    moved_oid = "2222222222222222222222222222222222222222"
    runner, _ = fake(base(**no_local, **{"git ls-remote": (0, f"{moved_oid}\trefs/heads/loopy/memory-saves\n")}))
    lines, _ = cc.check(12139, SANDBOX, HOME, runner)
    cleanups = [l for l in lines if l["area"] == "cleanup"]
    ok("C25 moved remote branch is judged and names both commits",
       ("judge", True, True),
       (cleanups[0]["state"], HEAD_SHA[:11] in cleanups[0]["what"], moved_oid[:11] in cleanups[0]["what"]))
    # Missing headRefOid -> judge, never blindly deletes
    pr_no_oid = {k: v for k, v in PR.items() if k != "headRefOid"}
    runner, _ = fake(base(**no_local, **{"gh pr view": (0, json.dumps(pr_no_oid))}))
    lines, _ = cc.check(12139, SANDBOX, HOME, runner)
    ok("C25 missing headRefOid is judged", [("cleanup", "judge")],
       [(l["area"], l["state"]) for l in lines if l["area"] == "cleanup"])
    # Cross-repo PR or protected/base branch -> skipped, never queries origin
    for label, override in (
        ("cross-repo", {"isCrossRepository": True}),
        ("protected develop", {"headRefName": "develop", "baseRefName": "main"}),
        ("same as base", {"headRefName": "release/v1", "baseRefName": "release/v1"}),
    ):
        runner, calls = fake(base(**no_local, **{"gh pr view": (0, json.dumps({**PR, **override}))}))
        lines, _ = cc.check(12139, SANDBOX, HOME, runner)
        ok(f"C25 {label} emits no remote cleanup and skips ls-remote",
           ([], False),
           ([l for l in lines if l["area"] == "cleanup"], any(a[:2] == ["git", "ls-remote"] for a in calls)))

if want("C7"):  # the map: a path takes the first domain it matches, and every note it names exists
    ok("C7 a Loopy path under application/ is Loopy, not app",
       {"loopy": ["application/src/lib/loopy/x.ts"], "app": ["application/src/app/y.tsx"]},
       cc.domains_of(["application/src/lib/loopy/x.ts", "application/src/app/y.tsx"]))
    notes_dir = SCRIPT.parents[1]
    ok("C7 every note file exists", [], [n for n in cc.NOTES.values() if not (notes_dir / n).is_file()])

print(f"\n{PASS} passed, {FAIL} failed" + (f": {' '.join(FAILED)}" if FAILED else ""))
sys.exit(1 if FAIL else 0)
