#!/usr/bin/env python3
"""PreToolUse(Bash) hook: stop the first `gh pr create` of a session that has
no recorded review, verification, or docs step, once, and note what is missing.

In a project listed in PROJECTS a pull request normally follows review,
verification, and a docs pass where the change needs them, and the session
decides which apply. When a Bash command run from one of the project's
checkouts opens a pull request, the hook asks claude-steps what the session
has run (`claude-steps show <session id> --json`). If the session was read
whole (`status` is ok) and its `review`, `verify`, or `docs` label has no step,
the call is refused once with a short checklist naming only the missing steps
(plus the prompt check when `prompts` has no step either). A label the view
lacks says nothing either way.

Advisory. It speaks once per session: a marker file named by the session id,
under ${XDG_STATE_HOME:-~/.local/state}/claude-hooks/pr-stage-check/, lets
every later `gh pr create` of that session through, so retrying the command
passes immediately (including when steps ran outside the tracked skills or the
user asked to skip them). The marker holds JSON naming what was missing, so a
later pass can count the refusals by kind. Whatever it cannot establish passes
in silence: a payload without a session id or a cwd, no claude-steps on PATH,
an answer slower than LIMIT seconds or one that is not the JSON `claude-steps
show --help` documents, a view that is partial, unreadable or missing, labels
without `review`, `verify`, or `docs`, and a marker that cannot be written,
since a refusal it could not remember would repeat.

The shell reading is block-dangerous-git.py's lexer, loaded from beside this
file, so `gh pr create` counts wherever the shell would run it (behind
`cd … &&`, VAR=value prefixes and wrappers, inside a command substitution)
and nowhere else: quoted text, quoted heredoc bodies and comments stay inert.
`gh pr new` is the same command; with `--help` or `--dry-run` it opens
nothing and passes. Out of scope, as there: gh aliases, `gh api`, and strings
handed to another interpreter. Only the payload's cwd places the command; a
`cd` inside it is not followed. Exit 2 refuses (stderr goes to the model).
"""
import importlib.util
import json
import os
import re
import subprocess
import sys

# One entry per project. The session is in the project when its cwd is one of
# `checkouts` or below it. `verify`, `docs`, and `prompt_check` name the skills
# the session can load directly; `prompt_guide` names the project guide passed
# alongside `prompt_check`.
PROJECTS = (
    {
        "name": "Planlab",
        "checkouts": ("~/dev/planlab/main", "~/dev/.worktrees/main"),
        "verify": "pl-verify",
        "docs": "pl-loopy-handoff",
        "docs_fallback": "or `update-docs` outside Loopy",
        "prompt_check": "revise-prompt",
        "prompt_guide": "docs/loopy/prompting-guide.md",
    },
)

LIMIT = 5   # seconds claude-steps has to answer
SESSION_ID = re.compile(r"[A-Za-z0-9][A-Za-z0-9._-]*")  # a file name, and never an option
HERE = os.path.dirname(os.path.realpath(__file__))

STEP_LABEL = {
    "review": "review",
    "verify": "verification",
    "docs": "docs",
}
OPENING = (
    "Pre-PR check (once per session): no recorded {missing_list} step in this session.\n\n"
)
ITEMS = {
    "review": (
        "- Review: `/review` (`astra full review`) — for multi-module logic, "
        "unpinned behaviour, or model-facing text.\n"
    ),
    "verify": (
        "- Verification: `{verify}` skill — when tests cannot reach the real "
        "runtime, model, or data.\n"
    ),
    "docs": (
        "- Docs: `{docs}` skill ({docs_fallback}) — dedicated doc pass on this "
        "branch before opening the PR.\n"
    ),
}
BOTH = (
    "\nWhen both review and verification apply, run `/review` in the background "
    "while verifying with `{verify}`.\n"
)
PROMPT_CHECK = (
    "\nAlso, if this branch edits prompts, skills, or tool text, run the "
    "`{prompt_check}` skill (with `{prompt_guide}`) first.\n"
)
CLOSING = (
    "\nRun any step this change still needs, then retry the command. "
    "If what applies already ran outside the tracked skills, the user asked to "
    "skip it, or the change does not need it (e.g. a docs-only or trivial fix), "
    "retry the command as-is — this check only runs once.\n"
)


def format_missing(missing):
    """Readable list of missing step names, e.g. 'review, verification, or docs'."""
    names = [STEP_LABEL[name] for name in missing]
    if len(names) == 1:
        return names[0]
    if len(names) == 2:
        return f"{names[0]} or {names[1]}"
    return ", ".join(names[:-1]) + f", or {names[-1]}"


def project_of(cwd):
    """The PROJECTS entry whose checkouts hold `cwd`, else None."""
    here = os.path.realpath(cwd)
    for project in PROJECTS:
        for checkout in project["checkouts"]:
            root = os.path.realpath(os.path.expanduser(checkout))
            if here == root or here.startswith(root + os.sep):
                return project
    return None


def opens_pull_request(command):
    """Whether a simple command the shell would run is `gh pr create`."""
    spec = importlib.util.spec_from_file_location(
        "shell_reading", os.path.join(HERE, "block-dangerous-git.py"))
    sh = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(sh)
    for argv in sh.commands(command):
        _, argv = sh.strip_prefix(argv)
        if not argv or os.path.basename(argv[0]) != "gh":
            continue
        args = argv[1:]
        if "--help" in args or "--dry-run" in args:
            continue
        # The first two operands; -R/--repo may stand before the subcommand.
        operands, i = [], 0
        while i < len(args) and len(operands) < 2:
            if args[i] in ("-R", "--repo"):
                i += 2
                continue
            if not args[i].startswith("-"):
                operands.append(args[i])
            i += 1
        if operands in (["pr", "create"], ["pr", "new"]):
            return True
    return False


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


def refusal(payload):
    """The message that refuses this call, or None to let it through."""
    command = payload["tool_input"]["command"]
    cwd, session_id = payload["cwd"], payload["session_id"]
    if not (isinstance(command, str) and isinstance(cwd, str) and isinstance(session_id, str)):
        return None
    if not os.path.isabs(cwd) or not SESSION_ID.fullmatch(session_id):
        return None
    project = project_of(cwd)
    if project is None or not opens_pull_request(command):
        return None
    state = os.environ.get("XDG_STATE_HOME") or os.path.expanduser("~/.local/state")
    marker = os.path.join(state, "claude-hooks", "pr-stage-check", session_id)
    if os.path.exists(marker):
        return None
    view = json.loads(subprocess.run(
        ["claude-steps", "show", session_id, "--json"],
        stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
        timeout=LIMIT, check=True,
    ).stdout)
    if view["status"] != "ok":
        return None
    missing = tuple(name for name in ("review", "verify", "docs") if has_step(view, name) is False)
    if not missing:
        return None
    prompts = has_step(view, "prompts")
    message = OPENING.format(missing_list=format_missing(missing))
    message += "".join(ITEMS[name].format(**project) for name in missing)
    if "review" in missing and "verify" in missing:
        message += BOTH.format(**project)
    if prompts is False:
        message += PROMPT_CHECK.format(**project)
    message += CLOSING
    # The marker is the last step that can fail, so the hook never remembers a
    # refusal it did not make. O_EXCL raises when the marker is already there.
    record = json.dumps({"missing": list(missing), "prompt_check": prompts is not False})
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
