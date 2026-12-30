#!/usr/bin/env python3
"""What an upgrade pass has to look at: upstream changes, program versions, holds.

  check.py                        compare everything with upstream; changes nothing
  check.py diff <name> [<since>]  what upstream changed in one adapted copy since the
                                  commit we last read, or since another one

Installed skills come from the Skills CLI lockfile, whose folder hash is GitHub's
tree id. Adapted copies are every tracked .upstream/PINNED.txt, read from its lines

  Upstream: <owner>/<repo> <path> @ <commit>     one or more; what our copy is based on.
      A held one ends in "reviewed <commit>", how far we have read past it.
  Hold: <owner>/<repo>#<number> <what waits>     any number; name each release it
      rules out somewhere in the file, since a release it does not name is work

Exit 2 when something could not be checked; it is never reported as unchanged.
"""
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import tomllib

REPO = Path(__file__).resolve().parents[4]
LOCK = REPO / "claude/.agents/.skill-lock.json"
# The programs the skills run, that are not built from a ~/dev project (twin has those).
PROGRAMS = {
    "obelisk": ("npm", "@obelisk-apps/cli"),
    "agent-browser": ("npm", "agent-browser"),
    "gh": ("brew", "gh"),
}
UPSTREAM = re.compile(r"^Upstream: ([\w.-]+/[\w.-]+) (\S+) @ ([0-9a-f]{7,40})(?: reviewed ([0-9a-f]{7,40}))?$", re.M)
HOLD = re.compile(r"^Hold: ([\w.-]+/[\w.-]+)#(\d+) (.+)$", re.M)


def run(*command, timeout=60, **kwargs):
    done = subprocess.run(command, capture_output=True, text=True, timeout=timeout, **kwargs)
    if done.returncode:
        raise RuntimeError(f"{command[0]}: {(done.stderr or done.stdout).strip()[:300]}")
    return done.stdout


def read_pins(files):
    """{name: {"upstream": [(repo, path, commit, reviewed or "")], "holds": [(repo, number, what)]}}"""
    pins = {}
    for file in files:
        text = file.read_text()
        name = file.parent.parent.name
        upstream = UPSTREAM.findall(text)
        if not upstream or len(upstream) != len(re.findall(r"^Upstream:", text, re.M)):
            raise ValueError(f"{file}: needs lines of the form 'Upstream: owner/repo path @ commit'")
        if len(HOLD.findall(text)) != len(re.findall(r"^Hold:", text, re.M)):
            raise ValueError(f"{file}: a hold reads 'Hold: owner/repo#number what waits'")
        pins[name] = {"upstream": upstream, "holds": HOLD.findall(text), "text": text}
    return pins


def pin_files():
    listed = run("git", "-C", str(REPO), "ls-files", "*/.upstream/PINNED.txt").split()
    return [REPO / path for path in listed]


def ask_github(objects, issues):
    """Object ids for (repo, expression) and states for (repo, number), in one query."""
    parts, keys = [], {}
    for index, (repo, what) in enumerate([*objects, *issues]):
        owner, name = repo.split("/")
        keys[f"q{index}"] = (repo, what)
        field = (f"o:object(expression:{json.dumps(what)}){{oid}}" if isinstance(what, str) else
                 f"o:issueOrPullRequest(number:{what}){{... on PullRequest{{state mergedAt}} ... on Issue{{state closedAt}}}}")
        parts.append(f"q{index}:repository(owner:{json.dumps(owner)},name:{json.dumps(name)}){{{field}}}")
    # gh exits 1 when any one repository is unreadable, and still prints the rest.
    done = subprocess.run(["gh", "api", "graphql", "-f", f"query={{{' '.join(parts)}}}"],
                          capture_output=True, text=True, timeout=60)
    try:
        data = json.loads(done.stdout)["data"]
    except (ValueError, KeyError, TypeError):
        raise RuntimeError(f"GitHub: {done.stderr.strip()[:300]}") from None
    # None: the repository could not be read. False: it could, and the object is not there.
    return {key: None if data.get(alias) is None else (data[alias]["o"] or False) for alias, key in keys.items()}


def verdict(before, now):
    if before is None or now is None:
        return "unreadable"
    if not now:
        return "gone"
    return "same" if before and before["oid"] == now["oid"] else "changed"


def newest_stable(versions):
    stable = [v for v in versions if re.fullmatch(r"\d+(\.\d+)*", v)]
    return max(stable, key=lambda v: [int(n) for n in v.split(".")], default=None)


def latest(kind, package):
    """(newest stable version, a note)"""
    if kind == "brew":
        return json.loads(run("curl", "-sf", f"https://formulae.brew.sh/api/formula/{package}.json"))["versions"]["stable"], ""
    info = json.loads(run("pnpm", "view", package, "dist-tags", "versions", "--json", cwd=tempfile.gettempdir()))
    tag, stable = info["dist-tags"]["latest"], newest_stable(info["versions"])
    return stable, "" if tag == stable else f"npm's `latest` is {tag}"


def installed(machine, alias):
    """{program: version or None}, or a string saying why the machine did not answer."""
    script = "\n".join(f"echo {name}=$({name} --version 2>/dev/null </dev/null | head -1)" for name in PROGRAMS)
    here = Path.home() / ".config/machine"
    local = here.exists() and here.read_text().strip() == machine
    command = ["zsh", "-l", "-s"] if local else ["ssh", "-o", "BatchMode=yes", "-o", "ConnectTimeout=5", alias, "zsh -l -s"]
    try:
        out = run(*command, input=script, timeout=40)
    except (RuntimeError, subprocess.TimeoutExpired) as error:
        return str(error)[:120]
    found = dict(line.split("=", 1) for line in out.splitlines() if "=" in line)
    return {name: (re.search(r"\d+\.\d+[\w.-]*", found.get(name, "")) or [None])[0] for name in PROGRAMS}


def check():
    pins = read_pins(pin_files())
    skills = json.loads(LOCK.read_text())["skills"]
    machines = tomllib.loads((Path.home() / ".config/twin/twin.toml").read_text())["machines"]
    objects = [(s["source"], "HEAD:" + str(Path(s["skillPath"]).parent)) for s in skills.values()]
    for pin in pins.values():
        for repo, path, commit, reviewed in pin["upstream"]:
            objects += [(repo, f"{at}:{path}") for at in (commit, reviewed or commit, "HEAD")]
    issues = [(repo, int(number)) for pin in pins.values() for repo, number, _ in pin["holds"]]
    with ThreadPoolExecutor() as pool:
        github = pool.submit(ask_github, objects, issues)
        news = {name: pool.submit(latest, *source) for name, source in PROGRAMS.items()}
        boxes = {name: pool.submit(installed, name, box["ssh"]) for name, box in machines.items()}
        github, boxes = github.result(), {name: box.result() for name, box in boxes.items()}

    todo, failed = 0, 0

    def section(title, rows, show_all=False):
        nonlocal todo, failed
        print(f"\n{title}")
        for state, name, detail in rows:
            todo += state in ("changed", "gone", "behind", "cleared")
            failed += state == "unreadable"
            if state != "same" or show_all:
                print(f"  {'ok' if state == 'same' else state:<11}{name:<31}{detail}")
        if not show_all:
            print(f"  {sum(state == 'same' for state, *_ in rows)} of {len(rows)} up to date")

    section("Installed skills", [
        (verdict({"oid": s["skillFolderHash"]}, github[(s["source"], "HEAD:" + str(Path(s["skillPath"]).parent))]),
         name, f"{s['source']} {s['skillPath']}") for name, s in sorted(skills.items())])

    rows = []
    for name, pin in sorted(pins.items()):
        for repo, path, commit, reviewed in pin["upstream"]:
            now = github[(repo, f"HEAD:{path}")]
            state = verdict(github[(repo, f"{reviewed or commit}:{path}")], now)
            if state == "same" and verdict(github[(repo, f"{commit}:{path}")], now) == "changed":
                state = "held"
            rows.append((state, name, f"{repo} {path} since {(reviewed or commit)[:7]}"))
    section("Adapted copies", rows)

    rows = []
    for name in PROGRAMS:
        try:
            stable, note = news[name].result()
        except (RuntimeError, ValueError, KeyError, subprocess.TimeoutExpired) as error:
            rows.append(("unreadable", name, str(error)[:160]))
            continue
        have = {box: found[name] for box, found in boxes.items() if isinstance(found, dict)}
        state = "same" if all(version == stable for version in have.values()) else "behind"
        pin = pins.get(name, {"holds": []})
        waiting = any((github[(repo, int(number))] or {}).get("state") == "OPEN" for repo, number, _ in pin["holds"])
        # A hold covers the releases its PINNED.txt names; a newer one has not been tried.
        if (state == "behind" and waiting and len(set(have.values())) == 1 and None not in have.values()
                and re.search(rf"(?<![\w.-]){re.escape(stable)}(?![\w-]|\.\d)", pin["text"])):
            state = "held"
        rows.append((state, name,
                     f"stable {stable}; " + ", ".join(f"{box} {version or 'missing'}" for box, version in have.items())))
        if note:
            rows.append(("note", name, note))
    section("Programs", [row for row in rows if row[0] != "note"], show_all=True)
    for _, name, note in (row for row in rows if row[0] == "note"):
        print(f"  note       {name:<31}{note}, a prerelease: not an upgrade")
    for box, found in boxes.items():
        if isinstance(found, str):
            failed += 1
            print(f"  unreadable {box:<31}{found}")

    holds = [(name, *hold) for name, pin in sorted(pins.items()) for hold in pin["holds"]]
    if holds:
        print("\nHolds")
    for name, repo, number, what in holds:
        answer = github[(repo, int(number))]
        state = "unreadable" if not answer else "waiting" if answer["state"] == "OPEN" else "cleared"
        todo, failed = todo + (state == "cleared"), failed + (state == "unreadable")
        when = answer and (answer.get("mergedAt") or answer.get("closedAt"))
        print(f"  {state:<11}{name:<31}{repo}#{number} {answer['state'].lower() if answer else ''}{f' {when[:10]}' if when else ''}: {what}")

    print(f"\n{todo} to look at." if todo else "\nNothing to upgrade.", f"{failed} could not be checked." if failed else "")
    return 2 if failed else 0


def diff(name, since=None):
    pins = read_pins(pin_files())
    if name not in pins:
        sys.exit(f"no adapted copy named {name}: {', '.join(sorted(pins))}")
    root = Path(tempfile.mkdtemp(prefix="upgrade-skills-"))
    for repo, path, commit, reviewed in pins[name]["upstream"]:
        # Two commits, not a clone: some of these repositories take most of a gigabyte.
        old, date = run("gh", "api", f"repos/{repo}/commits/{since or reviewed or commit}", "--jq", ".sha, .commit.committer.date").split()
        new = run("gh", "api", f"repos/{repo}/commits/HEAD", "--jq", ".sha").strip()
        folder = root / repo.replace("/", "_")
        git = ("git", "-C", str(folder), "-c", "credential.helper=!gh auth git-credential")
        if not folder.exists():
            run("git", "init", "-q", str(folder))
            run(*git, "remote", "add", "origin", f"https://github.com/{repo}")
        run(*git, "fetch", "-q", "--depth", "1", "--filter=blob:none", "origin", old, new, timeout=300)
        run(*git, "checkout", "-q", new, "--", path, timeout=300)
        print(f"{repo} {path}: {old} -> {new}, new files in {folder / path}")
        print(run("gh", "api", "-X", "GET", f"repos/{repo}/commits", "-f", f"path={path}", "-f", f"since={date}", "-f", "per_page=50",
                  "--jq", f'.[] | select(.sha != "{old}") | .sha[:7] + " " + .commit.committer.date[:10] + " " + (.commit.message | split("\n")[0])'))
        print(run(*git, "diff", old, new, "--", path, timeout=300))
    return 0


if __name__ == "__main__":
    if sys.argv[1:2] == ["diff"] and len(sys.argv) in (3, 4):
        sys.exit(diff(*sys.argv[2:]))
    if len(sys.argv) > 1:
        sys.exit(__doc__)
    sys.exit(check())
