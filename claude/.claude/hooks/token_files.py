#!/usr/bin/env python3
"""Refuse a command, or a Read, that would print a file of saved tokens, and
answer with what the agent was after: which tokens there are.

A printed token is in the transcript for good and has to be replaced. Agents
printed ~/.planlab/.env four times in December 2026, each time to see which
tokens exist, and each time through a sed or grep of their own that missed the
<host>:<workspace>:<secret> form.

Two callers, and no process of its own on an ordinary command:
block-dangerous-git.py, which already runs on every Bash command, imports this
when the command names one of the files; and settings.json runs it on a Read
whose `if` pattern names one.

Refused is what puts values in the output: a reader (cat, grep, sed, awk, ...)
given the file, its directory, or a variable holding either, whose output
nothing captures. Everything that uses a token passes: sourcing the file,
--env-file, NAME=$(grep ... file), a pipeline that ends in a program or a file,
the planlab CLI; so does what shows names alone (cut -d= -f1, grep -c, a sed
that drops the value). A script that reads the file and prints it is not seen:
this stops the accident, not an agent that means to.
"""
import importlib.util
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.realpath(__file__))
FILE = re.compile(r"(?:^|[/=:])\.(?:planlab(?=/|$)|secrets(?:\.shared|\*)?$|bench(?:/\.env|/?$))")
HOLDS = re.compile(r"\.planlab|\.secrets|\.bench")
READERS = {"cat", "bat", "less", "more", "head", "tail", "grep", "egrep", "fgrep", "ggrep", "rg", "ag", "sed", "gsed",
           "awk", "gawk", "cut", "sort", "uniq", "nl", "tac", "rev", "tr", "strings", "xxd", "od", "hexdump", "base64",
           "column", "paste", "fold", "tee", "diff", "perl"}
GREPS = {"grep", "egrep", "fgrep", "ggrep", "rg", "ag"}
SHELLS = {"sh", "bash", "zsh", "dash"}


def shell():
    """block-dangerous-git.py's lexer, the one reading of a command line here."""
    spec = importlib.util.spec_from_file_location("shell_reading", os.path.join(HERE, "block-dangerous-git.py"))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def pipelines(items, separators):
    """Each pipeline as [(argv, inputs, writes a file)]. What $(...), `...` and
    <(...) run is left out: its output goes to the command around it."""
    line, argv, inputs, writes, redirect = [], [], [], False, None
    depth, tick, last = 0, False, None
    for kind, v in items:
        before, last = last, (kind, v)
        if tick or depth:
            if v == "`" and kind == "op":
                tick = False
            elif kind == "op" and depth:
                depth += {"(": 1, ")": -1}.get(v, 0)
            continue
        if kind == "w":
            if redirect is None:
                argv.append(v)
            elif redirect.startswith("<"):
                inputs.append(v)
            elif redirect != ">&" and not v.startswith(("/dev/std", "/dev/tty")):
                writes = True
            redirect = None
        elif v == "`":
            tick = True
        elif v == "(" and before and (before[0] == "w" and before[1].endswith("$") or before[1] in ("<", ">")):
            depth, redirect = 1, None
        elif v not in separators:
            redirect = v
        else:
            if argv or inputs:
                line.append((argv, inputs, writes))
            argv, inputs, writes = [], [], False
            if v not in ("|", "|&") and line:
                yield line
                line = []
    if argv or inputs:
        line.append((argv, inputs, writes))
    if line:
        yield line


def operands(name, args):
    """The reader's file arguments: without the pattern of a grep or the
    script of a sed or awk, which may mention a path it does not open."""
    if name not in GREPS | {"sed", "gsed", "awk", "gawk", "perl"} or any(re.match(r"-\w*[ef]$", a) for a in args):
        return args
    k = next((k for k, a in enumerate(args) if not a.startswith("-") and not a.isdigit()), len(args))
    return args[:k] + args[k + 1:]


def names_only(name, args):
    """The reader's output holds no value: names, a count, or an expiry."""
    flags = "".join(a[1:] for a in args if re.match(r"-[A-Za-z]", a))
    text = " ".join(args)
    script = next((a for a in args if not a.startswith("-") and a != "="), "")
    if name in GREPS:
        if any(a in ("--quiet", "--count", "--files-with-matches") for a in args) or re.search(r"[qclL]", flags):
            return True
        if "o" in flags:
            return bool(re.match(r"\^[^.=]*=?$", script)) and "[^" not in script
        return "v" not in flags and "TOKEN" not in script and bool(re.search(r"LOGIN|EXPIRES|MINTED|SAVED|VISIBILITY", script))
    if name in ("sed", "gsed"):
        if re.search(r"(^| )-i", text):
            return True                             # edits in place, prints nothing
        m = re.search(r"s([/|#,])([^=]*)=\.\*\$?\1(.*?)\1", text)
        return bool(m) and "&" not in m[3] and (not m[2] or "n" in flags)
    if name == "cut":
        return bool(re.search(r"-d ?=", text) and re.search(r"-f ?1(?!\S)", text))
    if name in ("awk", "gawk"):
        shown = re.sub(r"length\([^)]*\)", "", script)
        return bool(re.search(r"-F ?=", text)) and "{" in shown and set(re.findall(r"\$\w+", shown)) == {"$1"} \
            and not re.search(r"print *[;}]", shown)
    return False


def printed(src, sh, held=()):
    """The word naming a token file whose contents `src` would print, or None."""
    held = set(held)                                # variables holding such a path
    inside = False                                  # cd'd into such a directory
    hits, groups = [], []                           # printed so far; where each open { or do began

    def names(word):
        if FILE.search(word) or (inside and re.match(r"(\./)?(\.env|\.|\*)$", word)):
            return True
        return any(re.search(r"\$\{?" + v + r"(?!\w)", word) for v in held)

    src = re.sub(r"(?<![\w$])2>>?\s*(?:&[1-]|[^\s;|&()]+)", " ", src)     # stderr's own redirect
    for line in pipelines(sh.lex(src, []), sh.SEPARATORS):
        source = None
        for stage, (argv, inputs, writes) in enumerate(line):
            words = [w for w in argv if w not in sh.KEYWORDS]
            if argv[:1] in (["{"], ["do"]):
                groups.append(len(hits))
            if words[:1] == ["for"] and any(names(w) for w in words[3:]):
                held.add(words[1])
            for w in words:
                if not sh.ASSIGNMENT.match(w):
                    break
                if names(w.partition("=")[2]):
                    held.add(w.partition("=")[0])
            _, words = sh.strip_prefix(argv)
            name, args = (os.path.basename(words[0]), words[1:]) if words else ("", [])
            hit = next((w for w in operands(name, args) + inputs if names(w)), None)
            if name in ("}", "done"):               # the group's output goes where this stage sends it
                since = groups.pop() if groups else 0
                hit = hits[since] if len(hits) > since else None
                del hits[since:]
            elif name in ("cd", "pushd"):
                inside, hit = hit is not None, None
            elif name in SHELLS and any(re.match(r"-\w*c$", a) for a in args):
                k = next(k for k, a in enumerate(args) if re.match(r"-\w*c$", a))
                hit = printed(args[k + 1], sh, held) if len(args) > k + 1 else None
            elif name == "ssh":
                hit = next((h for h in (printed(a, sh) for a in args if " " in a) if h), None)
            elif name == "find":
                hit = hit if any(os.path.basename(a) in READERS for a in args) else None
            elif name not in READERS:
                hit = None
                source = None if name else source   # a program took the pipe's input
            source = hit or source
            if name in READERS and names_only(name, args):
                source = None
            if writes and stage == len(line) - 1:   # zsh sends `> file | next` to both
                source = None
        if source:
            hits.append(source)
    return hits[0] if hits else None


def saved_names(path):
    try:
        lines = open(os.path.expanduser(path)).read().splitlines()
    except OSError:
        return []
    found = [re.match(r"\s*(?:export\s+)?([A-Za-z_]\w*)=.", line) for line in lines]
    return sorted({m[1] for m in found if m})


def refusal(word):
    """What the refused agent reads: the inventory it wanted, and how to use one."""
    if ".planlab" in word or not HOLDS.search(word):
        tool = os.path.join(HERE, "../../../scripts/.local/bin/planlab-tokens")
        try:
            listed = subprocess.run([tool, "list"], capture_output=True, text=True, timeout=4).stdout.rstrip()
        except (OSError, subprocess.SubprocessError):
            listed = ""
        listed = listed or "\n".join("  " + n for n in saved_names("~/.planlab/.env"))
        what = "~/.planlab/.env holds (`planlab-tokens list` prints this):\n\n" + listed
        use = ("The `planlab` CLI reads the file itself: --token <name>, --workspace <sub> or --region <region> picks one.\n"
               "A script can source it, take it as --env-file, or capture one: T=$(grep '^NAME=' ~/.planlab/.env | cut -d= -f2-).")
    elif ".bench" in word:
        what = "~/.bench/.env holds " + (", ".join(saved_names("~/.bench/.env")) or "the bench login") + "."
        use = "The `bench` CLI reads it itself."
    else:
        keys = saved_names("~/.secrets.shared") + saved_names("~/.secrets")
        what = "~/.secrets.shared and ~/.secrets hold:\n\n  " + "\n  ".join(keys)
        use = "To run a program with one in its environment: with-secrets NAME -- <command>"
    return ("BLOCKED: this would print saved tokens into the transcript, so nothing in the command ran.\n\n"
            + what + "\n\n" + use + "\n")


def check(command, sh):
    """The refusal for a Bash command, or None."""
    if not HOLDS.search(command):
        return None
    word = printed(command, sh)
    return refusal(word) if word else None


def main():
    try:
        tool_input = json.load(sys.stdin)["tool_input"]
    except Exception:
        return 0
    path = tool_input.get("file_path") if isinstance(tool_input, dict) else None
    if not isinstance(path, str) or not FILE.search(path):
        return 0
    sys.stderr.write(refusal(path))
    return 2


if __name__ == "__main__":
    sys.exit(main())
