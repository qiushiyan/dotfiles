#!/usr/bin/env python3
"""PreToolUse(Bash) hook: refuse git commands that destroy work for good or
overwrite remote history, and a macOS pkill with an option after its pattern.

Policy: Claude may push any branch, force-with-lease and remote ref deletes
included, and delete any local branch, `git branch -D` included. Unconditional
overwrites (--force, -f, +refspec, --mirror) and clean -f are refused. A worktree for a new branch (worktree add -b/-B) at a real path is
refused and pointed at gwt, which places it where gwt's listing, removal and a
session's move find it; a detached checkout, a temp or scratch path, and a
relative or computed path pass.

A discard (reset --hard, a forced checkout or switch, a checkout or worktree
restore of a whole-tree pathspec: `.`, `..`, `*`, `:/`, `:(top)` and their
spellings) passes when the shell's git() will save what it loses first
(git.zsh): the command word is a plain `git`, and GIT_SAVES_DISCARDS is in this
hook's environment. git.zsh exports it, so a session that has it started after
that git() existed; an older session's shell snapshot still holds the git()
from its own start, whatever git.zsh says now. `command git`, `env git` and
/usr/bin/git skip the function and are refused.

pkill: macOS takes no option after the pattern. It reads one there, and the
words after it, as more patterns, and signals every process any of them
matches. Only that order is refused; killing by name or command line passes.

A command that names a file of saved tokens is judged by token_files.py, here
so that it costs no process of its own.

The command is split the way the shell splits it, into simple commands on
; && || | & ( ) ` and newlines, and each git argv is judged whatever its flag
order, behind keywords, VAR=value prefixes and precommand wrappers (env, sudo,
nice, timeout, exec, ...) with their options and operands. A command
substitution runs wherever the shell expands it, so one inside a double-quoted
string or an unquoted heredoc body is judged too. The rest of quoted text,
quoted heredoc bodies (<<'EOF') and comments stay inert, so a commit message
that mentions `git push --force` passes.

Accident prevention, not a sandbox. Out of scope, because the text that runs
is decided by another program or at run time: strings handed to another
interpreter (bash -c, eval, env -S, ssh, watch), xargs and find -exec,
aliases, functions, scripts, git aliases, commands or pathspecs held in
variables or files, and a pathspec that names the repository root by its
absolute path. Exit 2 refuses (stderr goes to the model); unreadable input
passes.
"""
import json
import os
import re
import shlex
import sys

SEPARATORS = {";", "&", "&&", "|", "||", "|&", ";;", "(", ")", "`", "\n"}
OPERATORS = sorted(SEPARATORS | {
    "<", ">", ">>", "<&", ">&", ">|", "<>", "&>", "&>>", "<<<",
}, key=len, reverse=True)
WORD_END = " \t\n;&|()<>`"
KEYWORDS = {"if", "then", "elif", "else", "do", "while", "until", "!", "{"}
# Precommand wrappers that run the rest of their argv: (short options and long
# options that take the next word as their value, operands before the command).
WRAPPERS = {
    "command": ("", (), 0), "builtin": ("", (), 0), "nohup": ("", (), 0),
    "noglob": ("", (), 0), "nocorrect": ("", (), 0),
    "exec": ("a", (), 0),
    "time": ("fo", ("--format", "--output"), 0),
    "env": ("CPSu", ("--chdir", "--split-string", "--unset"), 0),
    "sudo": ("CDgprTtUu", ("--chdir", "--chroot", "--close-from", "--command-timeout",
                           "--group", "--host", "--other-user", "--prompt", "--role",
                           "--type", "--user"), 0),
    "doas": ("Cu", (), 0),
    "nice": ("n", ("--adjustment",), 0),
    "timeout": ("ks", ("--kill-after", "--signal"), 1),
    "gtimeout": ("ks", ("--kill-after", "--signal"), 1),
    "stdbuf": ("eio", ("--error", "--input", "--output"), 0),
    "caffeinate": ("tw", (), 0),
}
ASSIGNMENT = re.compile(r"[A-Za-z_][A-Za-z0-9_]*=")
# macOS pkill's options that take a value, and the signal it reads only first.
PKILL_VALUES = "FGPUdgtu"
PKILL_SIGNAL = re.compile(r"-(\d+|[A-Z][A-Z0-9]+)")
# Files of saved tokens: token_files.py judges a command that names one.
TOKEN_FILES = re.compile(r"\.planlab\b(?!\.)|\.secrets\b|\.bench\b")
EXPANDED = re.compile(r"[$`]|^~")
# git's global options that take the next word as their value.
GIT_GLOBAL_ARG = {"-C", "-c", "--git-dir", "--work-tree", "--namespace",
                  "--config-env", "--super-prefix", "--exec-path"}


def heredoc(src, i, pending):
    """At a heredoc opener (<<WORD, not <<<), queue (delimiter, strip tabs,
    body expands) and return the index after the word; otherwise None. Any
    quoting in the word makes the body literal."""
    if not src.startswith("<<", i) or src.startswith("<<<", i):
        return None
    n, j = len(src), i + 2
    strip = src.startswith("-", j)
    j += strip
    while j < n and src[j] in " \t":
        j += 1
    if j == n or src[j].isdigit():          # $((1<<2)) is arithmetic
        return None
    start, word, quoted = j, [], False
    while j < n and src[j] not in WORD_END:
        c = src[j]
        if c in "'\"":
            k = src.find(c, j + 1)
            k = n if k < 0 else k
            word.append(src[j + 1:k]); quoted = True; j = k + 1
        elif c == "\\":
            word.append(src[j + 1:j + 2]); quoted = True; j += 2
        else:
            word.append(c); j += 1
    if j == start:
        return None
    pending.append(("".join(word), strip, not quoted))
    return min(j, n)


def skip_bodies(src, i, pending, subs):
    """At the start of a line, skip the bodies of the pending heredocs. The
    command substitutions of an expanding body go to `subs` (unless None)."""
    n = len(src)
    for delim, strip_tabs, expands in pending:
        start = end = i
        while i < n:
            j = src.find("\n", i)
            j = n if j < 0 else j
            line, end, i = src[i:j], i, j + 1
            if (line.lstrip("\t") if strip_tabs else line) == delim:
                break
        else:
            end = n
        if expands and subs is not None:
            expansions(src[start:end], 0, None, subs)
    pending.clear()
    return i


def expansions(src, i, stop, subs):
    """Scan expanding text from i: a double-quoted string's inside when `stop`
    is '"', a heredoc body when it is None. Return the index after `stop`. The
    source of each $(...) and `...` goes to `subs` (unless None)."""
    n = len(src)
    while i < n and src[i] != stop:
        if src[i] == "\\":
            i += 2
        elif src.startswith("$(", i):
            j = skip_substitution(src, i + 2)
            if subs is not None:
                subs.append(src[i + 2:j - 1] if src[j - 1:j] == ")" else src[i + 2:j])
            i = j
        elif src[i] == "`":
            j = i + 1
            while j < n and src[j] != "`":
                j += 2 if src[j] == "\\" else 1
            if subs is not None:
                subs.append(re.sub(r'\\([\\`$"])', r"\1", src[i + 1:j]))
            i = j + 1
        else:
            i += 1
    return i + 1


def skip_substitution(src, i):
    """From just inside $(, return the index after its matching )."""
    n, depth, pending = len(src), 1, []
    while i < n:
        c = src[i]
        if c == "\\":
            i += 2
        elif c == "'":
            j = src.find("'", i + 1)
            i = n if j < 0 else j + 1
        elif c == '"':
            i = expansions(src, i + 1, '"', None)
        elif c == "<" and (j := heredoc(src, i, pending)):
            i = j
        elif c == "\n":
            i = skip_bodies(src, i + 1, pending, None)
        else:
            depth += {"(": 1, ")": -1}.get(c, 0)
            i += 1
            if depth == 0:
                break
    return min(i, n)


def lex(src, subs):
    """Words and operators of a shell command line. Quotes are removed from a
    word; heredoc bodies and comments are dropped; a redirect's fd number (the
    2 in 2>&1) is not a word. The source of each command substitution inside
    a double-quoted word or an expanding heredoc body goes to `subs`; one in
    plain text is lexed in place, its ( ) and ` being separators."""
    items, word, inword, pending = [], [], False, []
    i, n = 0, len(src)

    def flush():
        nonlocal word, inword
        if inword:
            items.append(("w", "".join(word)))
        word, inword = [], False

    while i < n:
        c = src[i]
        if c == "\\":
            if not src.startswith("\n", i + 1):     # \<newline> joins lines
                word.append(src[i + 1:i + 2]); inword = True
            i += 2
        elif c == "'":
            j = src.find("'", i + 1)
            j = n if j < 0 else j
            word.append(src[i + 1:j]); inword = True; i = j + 1
        elif c == '"':
            j = expansions(src, i + 1, '"', subs)
            word.append(re.sub(r'\\([$`"\\])', r"\1", src[i + 1:j - 1])); inword = True; i = j
        elif c == "#" and not inword:
            j = src.find("\n", i)
            i = n if j < 0 else j                   # comment; keep the newline
        elif c in " \t":
            flush(); i += 1
        elif c == "<" and (j := heredoc(src, i, pending)):
            flush(); i = j
        elif c in ";&|()<>`\n":
            op = next(o for o in OPERATORS if src.startswith(o, i))
            if op not in SEPARATORS and inword and "".join(word).isdigit():
                word, inword = [], False            # fd number of a redirect
            flush()
            items.append(("op", op)); i += len(op)
            if op == "\n":
                i = skip_bodies(src, i, pending, subs)
        else:
            word.append(c); inword = True; i += 1
    flush()
    return items


def simple_commands(items):
    """The argv of each simple command; a redirect's target is not an argument."""
    argv, skip = [], False
    for kind, v in items:
        if kind == "op":
            if v in SEPARATORS and argv:
                yield argv
                argv = []
            skip = v not in SEPARATORS
        elif skip:
            skip = False
        else:
            argv.append(v)
    if argv:
        yield argv


def commands(src):
    """The argv of every simple command `src` runs, substitutions included."""
    subs = []
    yield from simple_commands(lex(src, subs))
    for sub in subs:
        yield from commands(sub)


def skip_options(argv, i, short_values, long_values, operands):
    """Index of the command a wrapper runs: past the options from argv[i]
    (with the values they take), then past `operands` operands."""
    while i < len(argv) and argv[i].startswith("-"):
        a = argv[i]
        i += 1
        if a == "--":
            break
        if a.startswith("--"):
            i += "=" not in a and any(is_long(a, o) for o in long_values)
        else:
            for k, ch in enumerate(a[1:], 2):
                if ch in short_values:
                    i += k == len(a)                # value is the next word
                    break
    return i + operands


def strip_prefix(argv):
    """Drop keywords, VAR=value prefixes and wrappers; return (env, argv)."""
    env, i = {}, 0
    while i < len(argv):
        w = argv[i]
        if ASSIGNMENT.match(w):
            k, _, v = w.partition("=")
            env[k] = v
            i += 1
        elif w in KEYWORDS:
            i += 1
        elif w in WRAPPERS:
            i = skip_options(argv, i + 1, *WRAPPERS[w])
        else:
            break
    return env, argv[i:]


def is_long(arg, name):
    """`arg` spells long option `name`; git accepts any unique prefix."""
    opt = arg.split("=", 1)[0]
    return len(opt) > 3 and name.startswith(opt)


def short_flags(args, takes_value=""):
    """Letters of the short-option clusters in `args` (-fu gives f and u). A
    letter in `takes_value` ends its cluster: the rest of the word is its value."""
    letters = set()
    for a in args:
        if a.startswith("-") and not a.startswith("--"):
            for ch in a[1:]:
                letters.add(ch)
                if ch in takes_value:
                    break
    return letters


def whole_tree(spec):
    """The pathspec covers the whole tree, or all of the current directory:
    `.`, `..`, `*`, `:/`, `:(top)` and their spellings. An exclusion (`:!x`,
    `:(exclude)x`) covers nothing."""
    if spec.startswith(":("):
        magic, _, spec = spec[2:].partition(")")
        if "exclude" in magic.split(","):
            return False
    elif spec.startswith(":"):
        k = 1
        while spec[k:k + 1] in ("/", "!", "^"):
            k += 1
        if "!" in spec[1:k] or "^" in spec[1:k]:
            return False
        spec = spec[k + (spec[k:k + 1] == ":"):]
    return all(part in ("", ".", "..", "*", "**") for part in spec.split("/"))


def scratch(path):
    """Whether a worktree path is a throwaway place, or one the hook cannot judge."""
    if not path.startswith(("/", "~")):
        return True  # relative to a cwd the hook cannot see, or computed at run time
    path = os.path.expanduser(path)
    temp = os.environ.get("TMPDIR", "/tmp").rstrip("/") + "/"
    roots = ("/tmp/", "/private/tmp/", "/var/folders/", "/private/var/folders/", temp)
    return path.startswith(roots) or "/scratchpad/" in path


def new_branch_worktree(args):
    """The path of `git worktree add` when it makes a new branch, else None.

    git takes options on either side of the path, so every word is read.
    """
    creates, operands, i = False, [], 0
    while i < len(args):
        a = args[i]
        if a in ("-b", "-B", "--orphan", "--reason"):
            creates = creates or a != "--reason"
            i += 2
            continue
        if a == "--":
            operands += args[i + 1:]
            break
        if not a.startswith("-"):
            operands.append(a)
        i += 1
    return operands[0] if creates and operands else None


def judge(sub, args):
    """(kind, label) when `git <sub> <args>` is refused, else None."""
    if "--" in args:
        k = args.index("--")
        opts, paths = args[:k], args[k + 1:]
    else:
        opts, paths = args, [a for a in args if not a.startswith("-")]
    longs = lambda name: any(is_long(a, name) for a in opts)  # noqa: E731
    if sub == "push":
        if longs("--force") or longs("--mirror") or "f" in short_flags(opts, "o"):
            return "force", None
        if any(a.startswith("+") for a in args):
            return "force", None
    elif sub == "reset" and longs("--hard"):
        return "discard", "git reset --hard"
    elif sub == "clean" and (longs("--force") or "f" in short_flags(opts, "e")):
        return "clean", None
    elif sub == "switch":
        if longs("--discard-changes") or longs("--force") or "f" in short_flags(opts, "cC"):
            return "discard", "git switch --discard-changes"
    elif sub in ("checkout", "restore"):
        # Without --, a forced checkout's operand may be a branch: a forced
        # switch discards every local change.
        if sub == "checkout" and "--" not in args and (longs("--force") or "f" in short_flags(opts, "bB")):
            return "discard", "git checkout --force"
        flags = short_flags(opts, "s")
        unstage_only = (longs("--staged") or "S" in flags) and not (longs("--worktree") or "W" in flags)
        if sub == "restore" and unstage_only:
            return None
        for p in paths:
            if whole_tree(p):
                return "discard", f"git {sub} {p}"
    elif sub == "worktree" and args[:1] == ["add"]:
        path = new_branch_worktree(args[1:])
        if path is not None and not scratch(path):
            return "worktree", None
    return None


def misordered_pkill(args):
    """The argument list for `pkill <args>` with its options first, when one
    follows its pattern and so is read as one more pattern; else None. Several
    patterns, or a word the shell expands, become a placeholder, as the words
    here have lost their quotes; so do two signals, of which macOS reads one."""
    first, rest, late, i = [], [], [], 0
    while i < len(args):
        a = args[i]
        if a == "--":
            rest += args[i:]
            break
        if not a.startswith("-") or a == "-":
            rest.append(a)
            i += 1
            continue
        n = 1
        if not PKILL_SIGNAL.fullmatch(a) and a[-1] in PKILL_VALUES and not any(c in PKILL_VALUES for c in a[1:-1]):
            n = 2                                   # value is the next word
        (late if rest else first).append(args[i:i + n])
        i += n
    if not late:
        return None
    options = sorted(first + late, key=lambda o: not PKILL_SIGNAL.fullmatch(o[0]))
    words = [w for o in options for w in o]
    if sum(bool(PKILL_SIGNAL.fullmatch(w)) for w in words) > 1 or any(EXPANDED.search(w) for w in words):
        words = ["[options]"]
    patterns = [w for w in rest if w != "--"]
    one = len(patterns) == 1 and not EXPANDED.search(patterns[0])
    return words + (rest if one else ["<one pattern>"])


def runs_function(argv):
    """The command word is a plain `git`, behind nothing but keywords and
    assignments, so the shell runs its git() function and not the binary."""
    word = next((w for w in argv if w not in KEYWORDS and not ASSIGNMENT.match(w)), "")
    return word == "git"


def verdict(command):
    for argv in commands(command):
        saves = runs_function(argv) and os.environ.get("GIT_SAVES_DISCARDS") == "1"
        _, argv = strip_prefix(argv)
        name = os.path.basename(argv[0]) if argv else ""
        if name == "pkill" and sys.platform == "darwin":
            meant = misordered_pkill(argv[1:])
            if meant:
                return "pkill", " ".join(w if w in ("[options]", "<one pattern>") else shlex.quote(w) for w in ["pkill"] + meant)
        if name != "git":
            continue
        args, i = argv[1:], 0
        while i < len(args) and args[i].startswith("-"):
            i += 2 if args[i] in GIT_GLOBAL_ARG else 1
        hit = judge(args[i], args[i + 1:]) if i < len(args) else None
        if hit and not (hit[0] == "discard" and saves):
            return hit
    return None


FORCE_MSG = """\
BLOCKED: '{cmd}' is a force or mirror push.

These are NEVER bypassable from inside Claude — they overwrite remote history
unconditionally. To update a branch you rewrote, push with --force-with-lease
instead of --force, -f or a +refspec: it is allowed, and it refuses when the
remote has moved since you last fetched. A mirror push the user must run
manually after deciding the operation is intentional.
"""

DISCARD_MSG = """\
BLOCKED: '{label}' would discard uncommitted changes with no copy kept. It runs
as a plain `git ...` in a session whose shell saves them first; this spelling,
or this session, does not. Use `git merge --ff-only <ref>` to move forward, or
`git restore -- <path>` for the files you changed.
"""

CLEAN_MSG = """\
BLOCKED: git clean -f deletes untracked files, which nothing can bring back.
List them with `git clean -n`, then rm the ones you made by name.
"""

WORKTREE_MSG = """\
BLOCKED: '{cmd}' makes a new branch's worktree outside gwt's placement.

Create it with gwt, so the session can follow it and gwt can list and remove
it later:

  gwt create -n <branch> [<base>]

A throwaway checkout to read other code passes: `git worktree add --detach
<path> <commit>`, or any path under a temp directory.
"""


PKILL_MSG = """\
BLOCKED: '{cmd}' has an option after pkill's pattern.

macOS reads it, and each word after it, as one more pattern, and signals every
process that any of them matches. Put the options first, and keep one pattern,
since each matches on its own:

  {label}
"""


def main():
    try:
        command = json.load(sys.stdin)["tool_input"]["command"]
    except Exception:
        return 0
    if not isinstance(command, str):
        return 0
    if TOKEN_FILES.search(command):
        sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
        import token_files
        refused = token_files.check(command, sys.modules[__name__])
        if refused:
            sys.stderr.write(refused)
            return 2
    hit = verdict(command)
    if not hit:
        return 0
    kind, label = hit
    msg = {"force": FORCE_MSG, "discard": DISCARD_MSG, "clean": CLEAN_MSG, "worktree": WORKTREE_MSG,
           "pkill": PKILL_MSG}[kind]
    sys.stderr.write(msg.format(cmd=command, label=label))
    return 2


if __name__ == "__main__":
    sys.exit(main())
