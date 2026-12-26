#!/usr/bin/env python3
"""PreToolUse(Bash) hook: stop the first `gh pr create` of a session once when
the branch diff warrants a review or prompt check that claude-steps has not
recorded.

In a project listed in PROJECTS, two independent asks pair diff facts from
`git diff --numstat <base>...HEAD` with absent labels from
`claude-steps show <session id> --json`:

- **Review:** added non-doc, non-test, non-generated lines >= REVIEW_FLOOR and
  the `review` label has no step. Model-facing files (skills, prompts,
  CLAUDE.md, AGENTS.md) count as reviewable behaviour, not docs. When `verify`
  has no step either, `pl-verify` rides alongside the review ask; `verify`
  never refuses on its own.
- **Prompt check:** at least one model-facing file changed and the `prompts`
  label has no step.

PRs whose `--title` / `-t` starts with `docs:` / `docs(...):` pass silently
before touching git or claude-steps. Docs-only, test-only, pure-deletion, and
small (< REVIEW_FLOOR) non-prompt diffs pass silently before calling
claude-steps.

Advisory and fail-open. It speaks once per session: a marker file named by the
session id under ${XDG_STATE_HOME:-~/.local/state}/claude-hooks/pr-stage-check/
lets every later `gh pr create` of that session through, so retrying passes
immediately. The marker holds JSON naming the missing asks and the diff facts
the hook saw, so later audits do not have to reconstruct them from transcripts.
Whatever it cannot establish passes in silence with no marker: an unresolvable
`cd` before `gh`, a dynamic `--base`, a failed or slow `git diff` or
`claude-steps`, a partial/unreadable/missing view, labels lacking the checked
name, or a marker that cannot be written.

Shell reading uses block-dangerous-git.py's lexer beside this file, following
literal `cd` commands while keeping subshell `cd`s scoped. Quoted text, quoted
heredoc bodies, and comments stay inert; `--help`, `-h`, and `--dry-run` pass.
Exit 2 refuses (stderr goes to the model).
"""
import importlib.util
import json
import os
import re
import subprocess
import sys

# One entry per project. The session is in the project when the resolved repo
# directory is one of `checkouts` or below it. `base` is the default target
# branch when `gh pr create` omits `--base`.
PROJECTS = (
    {
        "name": "Planlab",
        "checkouts": ("~/dev/planlab/main", "~/dev/.worktrees/main"),
        "base": "develop",
        "verify": "pl-verify",
        "prompt_check": "revise-prompt",
        "prompt_guide": "docs/loopy/prompting-guide.md",
    },
)

REVIEW_FLOOR = 200  # added non-doc, non-test, non-generated lines (drive-session/EVIDENCE.md)
LIMIT = 5           # seconds git or claude-steps has to answer
SESSION_ID = re.compile(r"[A-Za-z0-9][A-Za-z0-9._-]*")  # a file name, never an option
DOCS_TITLE = re.compile(r"^docs(\([^)]*\))?!?:", re.IGNORECASE)
DYNAMIC_SHELL = re.compile(r"\$[A-Za-z_{(]|`")
UNSAFE_CD = re.compile(r"[$`*?[]")
RENAME_BRACE = re.compile(r"\{[^{}]* => ([^{}]*)\}")
HERE = os.path.dirname(os.path.realpath(__file__))

# File classification for `git diff --numstat`, checked in this order:
# generated -> test -> model-facing -> doc -> code. Model-facing files are
# checked before doc so skills/prompts markdown counts as behaviour, not docs;
# the scripts and settings kept beside them are code.
GENERATED_FILE = re.compile(
    r"(^|/)(pnpm-lock\.yaml|package-lock\.json|yarn\.lock|Cargo\.lock|go\.sum)$"
    r"|\.lock$|\.snap$|(^|/)generated/|\.gen\.|\.generated\.|/migrations/.*\.sql$"
)
TEST_FILE = re.compile(
    r"\.(test|spec)\.[^/]+$|(^|/)__tests__/|(^|/)fixtures?/"
)
MODEL_FACING_FILE = re.compile(
    r"(^|/)(SKILL|CLAUDE|AGENTS)\.md$"
    r"|(^|/)(skills|prompts)/"
    r"|(^|/)\.(agents|claude)/"
    r"|(^|/)\.tabtype(\.local)?\.toml$"
)
AGENT_CODE_FILE = re.compile(
    r"(^|/)\.(agents|claude)/.*\.(json|py|sh|ts|js|mjs|cjs)$"
)
DOC_FILE = re.compile(
    r"\.mdx?$|(^|/)(docs|user-docs)/"
)

# Valued flags of `gh pr create` so option values (e.g. --body) are never read
# as flags or operands.
GH_VALUED_LONG = {
    "--assignee", "--base", "--body", "--body-file", "--head", "--label",
    "--milestone", "--project", "--recover", "--repo", "--reviewer",
    "--template", "--title",
}
GH_VALUED_SHORT = set("aBbFHlmpRrTt")

REVIEW_ITEM = (
    "- Review: `/review` — for multi-module logic, "
    "unpinned behaviour, or model-facing text.\n"
)
VERIFY_ITEM = (
    "- Verification: `{verify}` skill — when tests cannot reach the real "
    "runtime, model, or data.\n"
)
BOTH_HINT = (
    "\nWhen both review and verification apply, run `/review` in the background "
    "while verifying with `{verify}`.\n"
)
PROMPT_ITEM = (
    "- Prompt check: `{prompt_check}` skill (with `{prompt_guide}`) — review "
    "the prompt, skill, or tool text changes on this branch.\n"
)
CLOSING = (
    "\nNothing in the blocked command ran: a file it was going to write, such "
    "as the PR body, does not exist yet. Run any step this change still needs, "
    "then run the whole command again. If what applies already ran outside the "
    "tracked skills or the user asked to skip it, run the whole command again "
    "now — this check only runs once.\n"
)


def load_shell():
    spec = importlib.util.spec_from_file_location(
        "shell_reading", os.path.join(HERE, "block-dangerous-git.py"))
    sh = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(sh)
    return sh


def project_of(path):
    """The PROJECTS entry whose checkouts hold `path`, else None."""
    here = os.path.realpath(path)
    for project in PROJECTS:
        for checkout in project["checkouts"]:
            root = os.path.realpath(os.path.expanduser(checkout))
            if here == root or here.startswith(root + os.sep):
                return project
    return None


def resolve_cd(argv, current):
    """Directory after a simple `cd`/`pushd` argv, or None when unresolvable."""
    i = 1
    while i < len(argv) and argv[i].startswith("-") and argv[i] != "-":
        if argv[i] == "--":
            i += 1
            break
        i += 1
    if i >= len(argv):
        return os.path.expanduser("~")
    target = argv[i]
    if target == "-" or UNSAFE_CD.search(target):
        return None
    if target == "~" or target.startswith("~/"):
        return os.path.normpath(os.path.expanduser(target))
    if target.startswith("~"):
        return None
    if os.path.isabs(target):
        return os.path.normpath(target)
    if current is None:
        return None
    return os.path.normpath(os.path.join(current, target))


def parse_gh_pr_create(argv):
    """If `argv` runs `gh pr create` / `gh pr new` (without --help/-h/--dry-run),
    return {'title': str|None, 'base': str|None, 'dynamic_base': bool}, else None."""
    if not argv or os.path.basename(argv[0]) != "gh":
        return None
    args = argv[1:]
    operands = []
    title = None
    base = None
    dynamic_base = False
    i = 0
    stop_opts = False
    while i < len(args):
        a = args[i]
        if stop_opts:
            operands.append(a)
            i += 1
            continue
        if a == "--":
            stop_opts = True
            i += 1
            continue
        if a in ("--help", "-h", "--dry-run"):
            return None
        if a.startswith("--"):
            if "=" in a:
                opt, val = a.split("=", 1)
                if opt == "--title":
                    title = val
                elif opt == "--base":
                    base = val
                i += 1
            elif a in GH_VALUED_LONG:
                val = args[i + 1] if i + 1 < len(args) else ""
                if a == "--title":
                    title = val
                elif a == "--base":
                    base = val
                i += 2
            else:
                i += 1
            continue
        if a.startswith("-") and len(a) > 1:
            for k, ch in enumerate(a[1:], 2):
                if ch == "h":
                    return None
                if ch in GH_VALUED_SHORT:
                    if k < len(a):
                        val = a[k:]
                        i += 1
                    else:
                        val = args[i + 1] if i + 1 < len(args) else ""
                        i += 2
                    if ch == "t":
                        title = val
                    elif ch == "B":
                        base = val
                    break
            else:
                i += 1
            continue
        operands.append(a)
        i += 1
    if operands[:2] not in (["pr", "create"], ["pr", "new"]):
        return None
    if title is not None and DYNAMIC_SHELL.search(title):
        title = None
    if base is not None and DYNAMIC_SHELL.search(base):
        base = None
        dynamic_base = True
    return {"title": title, "base": base, "dynamic_base": dynamic_base}


def find_pr_create(command, cwd):
    """Find the first `gh pr create` / `gh pr new` the shell would run,
    returning {'repo_dir': str|None, 'title': str|None, 'base': str|None,
    'dynamic_base': bool}, or None if none is run."""
    sh = load_shell()

    def scan(src, start_dir):
        subs = []
        items = sh.lex(src, subs)
        dir_stack = [start_dir]
        argv = []
        skip_redir = False

        def handle_cmd():
            if not argv:
                return None
            _, stripped = sh.strip_prefix(argv)
            if not stripped:
                return None
            cmd = os.path.basename(stripped[0])
            if cmd in ("cd", "pushd"):
                dir_stack[-1] = resolve_cd(stripped, dir_stack[-1])
                return None
            parsed = parse_gh_pr_create(stripped)
            if parsed is not None:
                parsed["repo_dir"] = dir_stack[-1]
                return parsed
            return None

        for kind, val in items:
            if kind == "op":
                if val in sh.SEPARATORS:
                    found = handle_cmd()
                    argv = []
                    if found is not None:
                        return found
                    if val == "(":
                        dir_stack.append(dir_stack[-1])
                    elif val == ")" and len(dir_stack) > 1:
                        dir_stack.pop()
                skip_redir = val not in sh.SEPARATORS
            elif skip_redir:
                skip_redir = False
            else:
                argv.append(val)
        found = handle_cmd()
        if found is not None:
            return found
        for sub in subs:
            found = scan(sub, dir_stack[-1])
            if found is not None:
                return found
        return None

    return scan(command, cwd)


def dest_path(raw):
    """Destination path from a `git diff --numstat` path (handling renames)."""
    if " => " not in raw:
        return raw
    if "{" in raw and "}" in raw:
        return re.sub(r"/+", "/", RENAME_BRACE.sub(r"\1", raw)).lstrip("/")
    return raw.split(" => ", 1)[1]


def classify_numstat(output):
    """Summarize `git diff --numstat` stdout into added_code, files, prompt_files."""
    added_code = 0
    files = 0
    prompt_files = 0
    for line in output.splitlines():
        parts = line.split("\t")
        if len(parts) != 3:
            continue
        added_s, _, raw_path = parts
        files += 1
        added = 0 if added_s == "-" else int(added_s)
        path = dest_path(raw_path)
        if GENERATED_FILE.search(path):
            continue
        if TEST_FILE.search(path):
            continue
        if MODEL_FACING_FILE.search(path) and not AGENT_CODE_FILE.search(path):
            prompt_files += 1
            added_code += added
            continue
        if DOC_FILE.search(path):
            continue
        added_code += added
    return {
        "added_code": added_code,
        "files": files,
        "prompt_files": prompt_files,
    }


def diff_stats(repo_dir, base):
    """Run `git diff --numstat <base>...HEAD` in `repo_dir`, or None on failure."""
    if not os.path.isdir(repo_dir):
        return None
    candidates = (base,) if base.startswith("origin/") else (f"origin/{base}", base)
    for ref in candidates:
        res = subprocess.run(
            ["git", "-c", "core.quotepath=false", "-C", repo_dir,
             "diff", "--numstat", f"{ref}...HEAD"],
            stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
            timeout=LIMIT,
        )
        if res.returncode == 0:
            return classify_numstat(res.stdout.decode("utf-8", errors="replace"))
    return None


def has_step(view, name):
    """True or False for a label of the view; None when it has no such label,
    which says nothing either way. A latest step that is only a prompt naming
    the label's skill (kind `mention`) ran nothing, so it counts as none.
    claude-steps dates a label by its latest run whenever one exists, so a
    mention is the latest step only when nothing under the label ran."""
    for label in view["labels"]:
        if label["name"] == name:
            latest = label.get("latest")
            return latest is not None and latest.get("kind") != "mention"
    return None


def decide(diff, view, project):
    """Pure decision from diff facts, claude-steps view, and project entry.
    Returns (missing_tuple, message) or ((), None) to let the call through."""
    labels = view["labels"]
    if not isinstance(labels, list) or not all(isinstance(l, dict) and "name" in l for l in labels):
        raise ValueError("unreadable labels")
    need_review = diff["added_code"] >= REVIEW_FLOOR and has_step(view, "review") is False
    need_prompts = diff["prompt_files"] > 0 and has_step(view, "prompts") is False
    if not need_review and not need_prompts:
        return (), None
    also_verify = need_review and has_step(view, "verify") is False

    missing = []
    facts = []
    if need_review:
        missing.append("review")
        facts.append(f"+{diff['added_code']} non-test lines")
    if also_verify:
        missing.append("verify")
    if need_prompts:
        missing.append("prompts")
        n = diff["prompt_files"]
        facts.append(f"{n} model-facing file" + ("" if n == 1 else "s"))

    if need_review and need_prompts:
        missing_phrase = "review or prompt-check"
    elif need_review:
        missing_phrase = "review"
    else:
        missing_phrase = "prompt-check"

    message = (
        f"Pre-PR check (once per session): {' and '.join(facts)}, "
        f"with no recorded {missing_phrase} step.\n\n"
    )
    if need_review:
        message += REVIEW_ITEM
    if also_verify:
        message += VERIFY_ITEM.format(**project)
    if need_prompts:
        message += PROMPT_ITEM.format(**project)
    if need_review and also_verify:
        message += BOTH_HINT.format(**project)
    message += CLOSING
    return tuple(missing), message


def refusal(payload):
    """The message that refuses this call, or None to let it through."""
    command = payload["tool_input"]["command"]
    cwd, session_id = payload["cwd"], payload["session_id"]
    if not (isinstance(command, str) and isinstance(cwd, str) and isinstance(session_id, str)):
        return None
    if not os.path.isabs(cwd) or not SESSION_ID.fullmatch(session_id):
        return None
    pr = find_pr_create(command, cwd)
    if pr is None or pr["repo_dir"] is None or pr["dynamic_base"]:
        return None
    repo_dir = pr["repo_dir"]
    project = project_of(repo_dir)
    if project is None:
        return None
    if pr["title"] and DOCS_TITLE.match(pr["title"].strip()):
        return None
    state = os.environ.get("XDG_STATE_HOME") or os.path.expanduser("~/.local/state")
    marker = os.path.join(state, "claude-hooks", "pr-stage-check", session_id)
    if os.path.exists(marker):
        return None
    base = pr["base"] or project["base"]
    diff = diff_stats(repo_dir, base)
    if diff is None:
        return None
    if diff["added_code"] < REVIEW_FLOOR and diff["prompt_files"] == 0:
        return None
    view = json.loads(subprocess.run(
        ["claude-steps", "show", session_id, "--json"],
        stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
        timeout=LIMIT, check=True,
    ).stdout)
    if view["status"] != "ok":
        return None
    missing, message = decide(diff, view, project)
    if not message:
        return None
    # The marker is the last step that can fail, so the hook never remembers a
    # refusal it did not make. O_EXCL raises when the marker is already there.
    record = json.dumps({
        "missing": list(missing),
        "added_code": diff["added_code"],
        "files": diff["files"],
        "prompt_files": diff["prompt_files"],
        "repo": repo_dir,
    })
    os.makedirs(os.path.dirname(marker), exist_ok=True)
    fd = os.open(marker, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o644)
    try:
        os.write(fd, record.encode() + b"\n")
    finally:
        os.close(fd)
    return message


def main():
    try:
        message = refusal(json.load(sys.stdin))
    except Exception:
        return 0
    if not message:
        return 0
    sys.stderr.write(message)
    return 2


if __name__ == "__main__":
    sys.exit(main())
