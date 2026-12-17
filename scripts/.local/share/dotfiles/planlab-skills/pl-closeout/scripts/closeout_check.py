#!/usr/bin/env python3
"""What a merged Planlab PR still owes its closeout, one line per area.

  closeout_check.py <PR> [--json]
  closeout_check.py --domains

Reads the PR, the paths its merge changed, whether each surface those paths
reach serves the merge commit in each production region, the PR's owed
production reads, its saved announcement, whether its head branch still sits
on `origin`, and what `brief closeout` says of its branch. Each line is

  <area>  <state>  <what>  [-> <note>]

state is one of: done; owes (this session can act now); judge (the check
cannot tell, and the note says how to); waits (a condition or a person
releases it, and the report names which). The note is a file beside SKILL.md.
Run it from any directory: it finds the Planlab checkout from the current
directory, else ~/dev/planlab/main. Exit 0 once it has printed, 2 when the PR
is not merged or cannot be read. Every command it runs is read-only.

The domain map below is the closeout's one declaration of which paths make
which domain; `--domains` prints it.
"""

import argparse
import json
import os
import re
import shlex
import subprocess
import sys
from datetime import date, datetime
from pathlib import Path
from zoneinfo import ZoneInfo

# (domain, path prefixes, surfaces it serves on). A changed file takes the
# first domain whose prefix it starts with; order matters. A path the map
# cannot place leans toward serving: a needless serving read costs one call,
# a missed release ships nothing.
DOMAINS = (
    ("loopy", ("packages/loopy", "services/loopy", "application/src/lib/loopy/",
               "application/src/universal-index/"), ("app", "master")),
    ("taodesk", ("taodesk/",), ("taodesk",)),
    ("frozen", ("services/steward/", "bench/src/app/api/steward/", "bench/src/app/steward/",
                "bench/src/components/steward/", "bench/src/lib/steward/", "bench/tests/api/steward/"), ()),
    ("bench", ("bench/",), ("bench",)),
    ("search-contract", ("packages/search-contract/",), ("app", "master", "search")),
    ("search", ("services/search/", ".github/workflows/release-search.yml", ".github/workflows/release-search-us.yml"), ("search",)),
    ("site", ("site/", ".github/workflows/release-site.yml"), ("site",)),
    ("distro", ("infra/distro/", "distributions/nextera/", ".github/workflows/release-distro.yml"), ("distro",)),
    ("infra", ("infra/production/", "infra/common/terraform/", "infra/terraform/"), ("infra",)),
    ("tooling", (".agents/", ".claude/", ".tabtype.toml", "scripts/", ".githooks/", "AGENTS.md",
                 "CLAUDE.md", "docs/technical/", "codebase-health/", "bugbot/", "packages/dev-host/",
                 "packages/lane/", "packages/lane-client/", "packages/planlab/", "infra/devpool/",
                 "infra/development/"), ()),
    ("app", ("application/", "packages/", "distributions/backstage/", "distributions/session-replay/",
             "services/wiki-relay/"), ("app",)),
    ("docs", ("docs/", "user-docs/", "README.md", "STRUCTURE.md"), ()),
)
NOTES = {"loopy": "domains/loopy.md", "app": "domains/app.md", "taodesk": "domains/taodesk.md",
         "bench": "domains/bench.md", "tooling": "domains/tooling.md"}
TIMEOUT = 120

# The main app and the Loopy master run in each region, released separately: (`--region` name, label).
REGIONS = (("eu", "EU"), ("us", "US"))
# From this UK date a closeout releases EU alone, and US waits for the user's word (domains/app.md
# § Which regions): Burns & McDonnell's people start on the US stack that week.
US_HELD_FROM = date(2027, 1, 4)


def uk_today():
    return datetime.now(ZoneInfo("Europe/London")).date()


def run(argv, cwd=None):
    """(exit status, stdout, stderr) of a read-only command; 127 when it cannot start or times out."""
    try:
        done = subprocess.run(argv, cwd=cwd, capture_output=True, text=True, timeout=TIMEOUT,
                              stdin=subprocess.DEVNULL)
        return done.returncode, done.stdout, done.stderr
    except (OSError, subprocess.TimeoutExpired):
        return 127, "", ""


def checkout(start, home):
    """The Planlab checkout holding start, else the main one under home."""
    code, out, _ = run(["git", "-C", str(start), "rev-parse", "--show-toplevel"])
    top = Path(out.strip()) if code == 0 and out.strip() else None
    if top and (top / ".agents/skills/pl-loopy-handoff-distill").is_dir():
        return top
    return home / "dev/planlab/main"


# Files no build ships, wherever they sit: coding-agent instructions and readmes.
BY_NAME = {"AGENTS.md": "tooling", "CLAUDE.md": "tooling", "README.md": "docs"}


def domains_of(paths):
    """{domain: [paths]} for the changed paths, unmatched ones under "unmapped"."""
    found = {}
    for path in paths:
        name = BY_NAME.get(Path(path).name) or next(
            (d for d, prefixes, _ in DOMAINS if any(path.startswith(p) for p in prefixes)), "unmapped")
        found.setdefault(name, []).append(path)
    return found


def line(area, state, what, note=None):
    return {"area": area, "state": state, "what": what, "note": note}


def region_ref(region, sha, repo, runner):
    """What one region's app and master serve against the merge commit, or None when the region could not be read."""
    _, out, _ = runner(["planlab", "--region", region, "backstage", "loopy", "status", "--ref", sha, "--json"], repo)
    try:
        ref = json.loads(out)["ref"]
    except (ValueError, KeyError, TypeError):
        return None
    return ref if isinstance(ref, dict) else None


def behind(held, ahead, repo, runner):
    """", N commits and M migrations behind EU", or "" when git cannot say."""
    if not held or not ahead:
        return ""
    code, out, _ = runner(["git", "rev-list", "--count", f"{held}..{ahead}"], repo)
    if code != 0 or not out.strip().isdigit():
        return ""
    commits = int(out)
    code, out, _ = runner(["git", "diff", "--name-only", "--diff-filter=A", f"{held}..{ahead}", "--",
                           "packages/db-schema/prisma/schema/migrations"], repo)
    migrations = sum(1 for p in out.splitlines() if p.endswith("migration.sql")) if code == 0 else None
    crossed = "" if migrations is None else f" and {migrations} migration{'' if migrations == 1 else 's'}"
    return f", {commits} commit{'' if commits == 1 else 's'}{crossed} behind EU"


def serving(pr, domains, repo, runner, today=None):
    """A line per surface the merge reaches, in each region that serves it."""
    surfaces = []
    for name, _, serves in DOMAINS:
        if name in domains:
            surfaces += [s for s in serves if s not in surfaces]
    lines = []
    sha = pr["mergeCommit"]["oid"]
    if {"app", "master"} & set(surfaces):
        refs = {region: region_ref(region, sha, repo, runner) for region, _ in REGIONS}
        is_us_held = (today or uk_today()) >= US_HELD_FROM
        for region, label in REGIONS:
            for surface in ("app", "master"):
                if surface not in surfaces:
                    continue
                note = NOTES["loopy" if surface == "master" or "loopy" in domains else "app"]
                at = (refs[region] or {}).get(surface)
                if not isinstance(at, dict) or at.get("contains") is None:
                    lines.append(line("ship", "judge", f"{label} {surface}: serving unread (`planlab --region {region} "
                                      f"backstage loopy status --ref {sha[:11]}`)", note))
                elif at["contains"]:
                    lines.append(line("ship", "done", f"{label} {surface} serves {sha[:11]}"))
                elif region == "us" and is_us_held:
                    eu = (refs["eu"] or {}).get(surface)
                    gap = behind(at.get("target"), eu.get("target") if isinstance(eu, dict) else None, repo, runner)
                    lines.append(line("ship", "waits", f"{label} {surface} does not serve {sha[:11]}{gap}: "
                                      "US releases wait for the user's word", NOTES["app"]))
                else:
                    lines.append(line("ship", "owes", f"{label} {surface} does not serve {sha[:11]} yet", note))
    if "search" in surfaces:
        lines.append(line("ship", "judge", "search: for each region with the tier enabled, check the release's "
                          "Search service result and order (pl-deploy-main-app-prod § F). An app SHA alone "
                          "does not establish the serving search build. Respect the region hold.", NOTES["app"]))
    if "site" in surfaces:
        lines.append(line("ship", "judge", "site: check the live commit. Release only if owed and explicitly approved "
                          "(.agents/skills/pl-deploy-site/SKILL.md). Public changelog entries also need staff approval."))
    if "infra" in surfaces or "distro" in surfaces:
        target = ("Check the instance and its search tier in infra/distro/README.md. "
                  "EU and US releases do not cover this installation. " if "distro" in surfaces else "")
        lines.append(line("ship", "judge", target + "Identify each target. Each infrastructure apply and "
                          "instance release needs separate approval. Honor deferrals and leave unapproved steps to the owner."))
    for surface in ("taodesk", "bench"):
        if surface in surfaces:
            lines.append(line("ship", "judge", f"{surface}: a merge does not deploy it; its note says how to ship and confirm", NOTES[surface]))
    return lines


def look_again(read):
    """The read's own `Look again:` and `If short:` (owed_reads.py's `lookAgain`, `ifShort`), or the ask
    to name when; past that date its fallback is taken, or a new plan given (distill § The owed reads)."""
    when = f"look again {read['lookAgain']}" if read.get("lookAgain") else "when to look again"
    return when + (f"; once passed, if short: {read['ifShort']}" if read.get("ifShort") else "")


def reads(number, repo, runner):
    code, out, err = runner(["python3", ".agents/skills/pl-loopy-handoff-distill/scripts/owed_reads.py",
                        "--pr", str(number), "--json"], repo)
    if "git fetch failed" in err:
        return [line("check", "judge", f"`owed_reads.py --pr {number}` read a develop it could not fetch, "
                     "so a marker the merge added may be missing; fetch and rerun", NOTES["loopy"])]
    if code == 1 and "Closing read owed" in err:   # its own words when no marker names this PR
        return [line("check", "done", f"no owed-read marker for #{number} on develop")]
    try:
        found = json.loads(out)["reads"]
    except (ValueError, KeyError, TypeError):
        return [line("check", "judge", f"owed reads unread (`owed_reads.py --pr {number}` exited {code})", NOTES["loopy"])]
    lines = [] if code == 0 else [line("check", "judge", f"`owed_reads.py --pr {number}` could not read every verdict; "
                                       "run it by hand before trusting an open read", NOTES["loopy"])]
    for read in found:
        name = read.get("name") or Path(read.get("path") or read.get("id", "?")).name
        verdicts = [h.get("verdict") for h in read.get("history") or [] if isinstance(h, dict)]
        if read.get("state") == "closed":
            lines.append(line("check", "done", f"read {name}: {verdicts[-1] if verdicts else 'closed'}"))
        elif read.get("state") == "for a person":
            lines.append(line("check", "waits", f"read {name}: a person's to waive"))
        elif verdicts:
            lines.append(line("check", "waits", f"read {name}: last verdict {verdicts[-1]}; take it again once its clause can be seen, "
                              f"else report the clause, how far it has got and {look_again(read)}", NOTES["loopy"]))
        else:
            lines.append(line("check", "judge", f"read {name}: open; take it if its ready-when holds, else report its exit criterion, "
                              f"how far it has got and {look_again(read)}", NOTES["loopy"]))
    return lines


def _is_test_path(path):
    parts = Path(path).parts
    name = parts[-1] if parts else ""
    return (any(p in ("__tests__", "tests", "test-support", "fixtures") for p in parts)
            or ".test." in name or ".spec." in name)


SUPPORT_TICKET_URL_RE = re.compile(r"https://support\.planlab\.ai/(?:staff/)?t/([A-Z][A-Z0-9]+-\d+)")
BENCH_CARD_RE = re.compile(r"\b([A-Z]{3}-\d+)\b")
NON_BENCH_PREFIXES = frozenset({
    "AES", "ALB", "API", "AWS", "CDN", "CLI", "CPU", "CSS", "CSV", "CVE", "DNS",
    "DOM", "ECS", "EKS", "GCP", "GIF", "IAM", "ISO", "JPG", "JWT", "KMS", "NLB",
    "OOM", "PDF", "PNG", "QPS", "RAM", "RDS", "RFC", "RPM", "RSA", "SDK", "SHA",
    "SLA", "SLI", "SLO", "SNS", "SQL", "SQS", "SSM", "SSO", "SVG", "TAR", "TLS",
    "TSV", "TTL", "URL", "UTF", "VPC", "WAF", "XER", "XML", "ZIP",
})


def extract_refs(pr, repo, runner):
    """(bench_cards, support_tickets) found in the PR title/body and any linked Bench cards."""
    text = f"{pr.get('title') or ''}\n{pr.get('body') or ''}"
    tickets = list(dict.fromkeys(SUPPORT_TICKET_URL_RE.findall(text)))
    ticket_set = set(tickets)
    cards = []
    for match in BENCH_CARD_RE.findall(text):
        prefix = match.split("-", 1)[0]
        if prefix in NON_BENCH_PREFIXES or match in ticket_set or match in cards:
            continue
        cards.append(match)
    for card in cards[:3]:
        code, out, _ = runner(["bench", "tasks", "get", card, "--json"], repo)
        if code != 0 or not out:
            continue
        for ref in SUPPORT_TICKET_URL_RE.findall(out):
            if ref not in ticket_set:
                tickets.append(ref)
                ticket_set.add(ref)
    return cards, tickets


def _ref_hint(cards, tickets):
    parts = []
    if cards:
        parts.append("cards: " + ", ".join(cards[:5]))
    if tickets:
        parts.append("ticket: " + ", ".join(f"https://support.planlab.ai/staff/t/{t}" for t in tickets[:3]))
    return f" ({'; '.join(parts)})" if parts else ""


def announcement(number, repo, runner, has_runtime=True, cards=(), tickets=()):
    code, out, err = runner(["planlab", "--region", "eu", "backstage", "loopy", "announce", "list", "--pr", str(number), "--json"], repo)
    try:
        drafts = json.loads(out) if code == 0 else None
    except ValueError:
        drafts = None
    if not isinstance(drafts, list) or not all(isinstance(d, dict) for d in drafts):
        return [line("tell", "judge", f"announcement unread (`announce list --pr {number}` exited {code})", NOTES["loopy"])]
    hint = _ref_hint(cards, tickets)
    if not drafts:
        if not has_runtime:
            return [line("tell", "done", "no announcement saved; Loopy paths are tests only")]
        return [line("tell", "judge", f"no announcement saved; send one if users will notice or must act, else skip{hint}", NOTES["loopy"])]
    lines = []
    for d in drafts:
        title = (d.get("title") or "")[:60]
        st = d.get("state")
        if st == "posted":
            link = (d.get("message") or {}).get("permalink") or d.get("id")
            lines.append(line("tell", "done", f"announcement posted: {link}"))
        elif st == "retracted":
            lines.append(line("tell", "done", f"announcement {d.get('id')} retracted: \"{title}\""))
        elif st in ("sending", "unknown"):
            msg = d.get("message") or {}
            posts = d.get("posts") or []
            pid = msg.get("postId") or (posts[-1].get("id") if posts and isinstance(posts[-1], dict) else None)
            cmd = f"planlab --region eu backstage loopy posts settle {pid}" if pid else "planlab --region eu backstage loopy posts list"
            lines.append(line("tell", "owes", f"announcement {d.get('id')} ({st}) \"{title}\": settle before sending again (`{cmd}`)", NOTES["loopy"]))
        else:
            notify = d.get("notify") or []
            if "channel" in notify:
                state, why = "waits", "tags channel: hold for the user's word"
            else:
                state, why = "judge", f"check § The announcement: send if clear, discard if internal, hold on uncertainty{hint}"
            lines.append(line("tell", state, f"announcement {d.get('id')} ({st}) \"{title}\": {why}", NOTES["loopy"]))
    return lines


def briefs(branch, repo, runner):
    code, out, err = runner(["brief", "closeout", branch, "--json"], repo)
    try:
        c = json.loads(out) if code == 0 else None
    except ValueError:
        c = None
    if not isinstance(c, dict):
        return [line("handoffs", "judge", f"`brief closeout {branch}` exited {code}", "handoffs.md")]
    lines = []
    anchor = c.get("anchor")
    if anchor and anchor.get("done"):
        lines.append(line("handoffs", "judge", f"brief {anchor.get('slug')} was retired ({anchor.get('retired') or 'kept'}); "
                          "delete it once nothing needs its text", "handoffs.md"))
    elif anchor:
        lines.append(line("handoffs", "owes", f"brief {anchor.get('slug')} is spent", "handoffs.md"))
    candidates = c.get("candidates") or []
    if candidates:
        lines.append(line("handoffs", "judge", f"{len(candidates)} brief(s) may have moved, for the sweep to admit or exclude: "
                          + ", ".join(x.get("slug", "?") for x in candidates[:5]), "handoffs.md"))
    if not anchor and not candidates:
        lines.append(line("handoffs", "done", "no brief names this branch"))
    for step in c.get("cleanup") or []:
        if step.get("step") == "brief":
            continue
        what = step.get("command") or f"hold: {step.get('hold')}"
        what += f"  # {step['note']}" if step.get("note") else ""
        lines.append(line("cleanup", "owes" if step.get("command") else "judge", what, "cleanup.md"))
    return lines


PROTECTED_BRANCHES = frozenset({"develop", "main", "master"})


def remote_branch(pr, repo, runner):
    """Whether the merged PR's head branch still sits on origin."""
    branch = pr.get("headRefName") or ""
    if not branch or pr.get("isCrossRepository") or branch in PROTECTED_BRANCHES or branch == pr.get("baseRefName"):
        return []
    ref = f"refs/heads/{branch}"
    code, out, _ = runner(["git", "ls-remote", "--heads", "origin", ref], repo)
    if code != 0:
        return [line("cleanup", "judge", f"remote branch {branch} unread (`git ls-remote --heads origin {shlex.quote(ref)}`)", "cleanup.md")]
    remote_oid = next((parts[0].strip() for row in out.splitlines()
                       if len(parts := row.split("\t", 1)) == 2 and parts[1] == ref), None)
    if not remote_oid:
        return [line("cleanup", "done", f"remote branch {branch} gone on origin")]
    head_oid = pr.get("headRefOid") or ""
    if head_oid and remote_oid == head_oid:
        lease = shlex.quote(f"{ref}:{head_oid}")
        return [line("cleanup", "owes", f"git push origin --force-with-lease={lease} --delete {shlex.quote(branch)}", "cleanup.md")]
    if head_oid:
        return [line("cleanup", "judge", f"remote branch {branch} moved past merged head {head_oid[:11]} "
                     f"(now {remote_oid[:11]}): leave if new work, else delete", "cleanup.md")]
    return [line("cleanup", "judge", f"remote branch {branch} still on origin ({remote_oid[:11]}): "
                 "delete if its commits are all in the merge", "cleanup.md")]


def check(number, start, home, runner=run, today=None):
    """(lines, error): every area's lines, or why the PR cannot be closed out yet."""
    repo = checkout(start, home)
    code, out, err = runner(["gh", "pr", "view", str(number), "--json",
                        "number,state,mergedAt,mergeCommit,headRefName,headRefOid,baseRefName,isCrossRepository,title,body,url"], repo)
    try:
        pr = json.loads(out)
    except ValueError:
        return None, f"cannot read #{number} (`gh pr view` exited {code})"
    if pr.get("state") != "MERGED":
        return None, f"#{number} is {pr.get('state', 'unknown').lower()}; the closeout starts once it merges"
    code, out, err = runner(["gh", "pr", "diff", str(number), "--name-only"], repo)
    paths = [p for p in out.splitlines() if p.strip()] if code == 0 else []
    found = domains_of(paths)
    cards, tickets = extract_refs(pr, repo, runner)
    lines = [line("pr", "done", f"#{number} merged {str(pr.get('mergedAt'))[:16]} as {pr['mergeCommit']['oid'][:11]}, "
                  f"head branch {pr['headRefName']}: \"{pr.get('title', '')}\"")]
    if not paths:
        lines.append(line("pr", "judge", "changed paths unread (`gh pr diff --name-only`)"))
    named = [d for d in found if d != "unmapped"]
    lines.append(line("pr", "done", "domains: " + (", ".join(f"{d} ({len(found[d])})" for d in named) or "none")))
    if "unmapped" in found:
        tops = sorted({p.split("/")[0] for p in found["unmapped"]})
        lines.append(line("pr", "judge", "paths no domain names: " + ", ".join(tops) + "; say what they change"))
    if paths and not {"unmapped", "frozen"}.intersection(found) and not any(serves for name, _, serves in DOMAINS if name in found):
        lines.append(line("ship", "done", "no deployed surface: handoffs and cleanup only"))
    if "frozen" in found:
        lines.append(line("ship", "done", "frozen paths excluded from closeout"))
    if "tooling" in found:
        lines.append(line("ship", "judge", "tooling serves nowhere; a changed CLI or an owed real use is in its note", NOTES["tooling"]))
    lines += serving(pr, found, repo, runner, today)
    lines += reads(number, repo, runner)
    if "loopy" in found:
        lines.append(line("record", "judge", f"the bug-report causes #{number} fixed, and its changelog marker: the check cannot read these", NOTES["loopy"]))
        has_runtime = any(not _is_test_path(p) for p in found["loopy"])
        lines += announcement(number, repo, runner, has_runtime=has_runtime, cards=cards, tickets=tickets)
    for ref in tickets:
        lines.append(line("ticket", "judge",
                          f"linked support ticket {ref} (https://support.planlab.ai/staff/t/{ref}): "
                          "link it in any Slack post, and draft a customer reply via pl-taodesk-tickets "
                          "rather than a #loopy bugbot reply", NOTES["app"]))
    brief_lines = briefs(pr["headRefName"], repo, runner)
    lines += [item for item in brief_lines if item["area"] == "handoffs"]
    lines += remote_branch(pr, repo, runner)
    lines += [item for item in brief_lines if item["area"] != "handoffs"]
    return lines, None


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("pr", nargs="?", type=int, help="the merged PR's number")
    parser.add_argument("--json", action="store_true", help="print the lines as one JSON list")
    parser.add_argument("--domains", action="store_true", help="print the path prefixes of each domain")
    args = parser.parse_args(argv)
    if args.domains:
        for file, name in BY_NAME.items():
            print(f"{name:8} {'any ' + file + ', wherever it sits':26}")
        for name, prefixes, serves in DOMAINS:
            print(f"{name:8} {'serves on ' + ', '.join(serves) if serves else 'serves nowhere':26} {' '.join(prefixes)}")
        return 0
    if args.pr is None:
        parser.error("name the merged PR")
    lines, error = check(args.pr, Path.cwd(), Path.home(), run)
    if error:
        print(error, file=sys.stderr)
        return 2
    if args.json:
        print(json.dumps(lines, indent=1))
        return 0
    for item in lines:
        print(f"{item['area']:9} {item['state']:6} {item['what']}" + (f"  -> {item['note']}" if item["note"] else ""))
    print("\nowes: yours to do now · judge: the check cannot tell; decide by the note · waits: report what releases it")
    return 0


if __name__ == "__main__":
    sys.exit(main())
