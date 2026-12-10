# Tests

This repo is mostly configuration, so there is no build. `make test` runs the
suites the changes since `origin/main` reach (`scripts/test.sh`):

```bash
make test                 # the suites the changes reach; names the changed files no suite covers
make test ALL=1           # every suite: before a push, and after a tool upgrade (Rex, Claude Code)
make test T="rex zsh"     # the suites whose path holds a word
scripts/test.sh -l [-a]   # what would run, and why
scripts/test.sh -b HEAD   # only uncommitted changes
```

By hand, from a scratch directory, never this checkout: `cd "$(mktemp -d)" &&
bash ~/dotfiles/<suite> [case ids]`. Most bash suites take case ids.

## A suite's header is its entry

A suite is a tracked file named `*.test.zsh`, `test-*.sh`, `test_*.py` or
`test-*.py`, or a mod's `tests/*.test.ts(x)`. `scripts/test.sh` finds it by
name, so no list of suites is kept anywhere. Its first comment lines say what
it guards and what should run it:

```bash
# Rex shell command reports: working, done or error with status, one line Rex keeps.
# covers: zsh/.config/zsh/rex.zsh
```

`covers:` takes shell patterns against repo-relative paths, `*` crossing `/`;
the suite's own file always runs it. List what the suite really exercises,
including config it loads whole (`nvim/.config/nvim/*`), and nothing it never
reads. The runner refuses a suite without a `covers:` line, and a change to
`scripts/test.sh` or the `Makefile` runs every suite. Read the suite for its
cases; this doc does not list them.

The runner starts the longest suites first by their last recorded time
(`~/.local/state/dotfiles-test/times`), runs each in a new session with no
controlling terminal, kills a suite and its process group after 300 seconds,
and lets one run at a time per machine: a second waits, because suites that
guard live state see each other's side effects. A failed run's directory is
kept for a day.

## What earns a test

This is a personal toolkit. A case earns its place only with a failure that is
both plausible, because the code around it changes or broke before, and costly:
it destroys or corrupts data or live state, lets a destructive command through
a safety hook, or silently breaks a daily workflow or the wiring between
processes. A failure that shows itself the first time you use the thing needs
no test.

So there are no cases for:

- an old implementation, name or flag being absent;
- edges nobody hits, except a safety bypass;
- wording, colours or layout that no program or model parses;
- legacy tools: tmux and Ghostty (docs/rex.md);
- an external binary's own behaviour. That belongs in the binary's repo;
  this repo's suites test only its wiring.

`~/.config/lessons/testing/test-quality.md` names the low-value shapes, and the
`test-audit` skill prunes against this bar.

## A test that escapes its sandbox corrupts live state

This is the constraint that governs every suite here. The repo's files _are_
the live configuration, so a test that reaches past its sandbox doesn't fail:
it quietly damages the running system. Every escape route is silent, so a new
case has to close them deliberately.

**Give every case a throwaway `HOME`, and servers a private socket or
directory.** headroom reads and writes the account dirs and the session store
under `$HOME`, the launchers run `workspace-trust`, and Rex keeps its socket and
block records under it. A call that reaches the default server or the real
`HOME` no-ops against a test's ids or edits the live machine. Either way the
assertions can pass for the wrong reason. A green suite that tested nothing is
the failure mode to fear.

**Strip the caller's identity.** A suite run from a Rex block or a Claude Code
session inherits `REX_BLOCK`, `REX_SERVER`, `TERM_PROGRAM=rex` and
`CLAUDE_PID`, and each one routes production code somewhere real: the Rex
variables send a shell down its Rex branch or a `rex` call to the live server,
and `CLAUDE_PID` makes `rex-agent` write to the live session's terminal. A case
that builds its own environment with `env VAR=…` still passes the rest
through, so it names what it drops (`env -u TERM_PROGRAM -u REX_BLOCK …`). A
stand-in that holds a `script(1)` pty and keeps running needs `script -F`:
macOS flushes the recorded output only every 30 seconds otherwise.

**Give a spawned side effect a three-way lever, not an off switch**, in the
shape of `CLAUDE_CTX_REFRESH_CMD` (`statusline-chip.sh`): unset means
production, set-but-empty disables the spawn, and set to a path substitutes a
stub. A lever that could only disable would buy isolation by leaving the
trigger and the throttle permanently unexercised.

**Never delete through a path read from state.** A store directory, an option
or a manifest field is empty exactly when the thing under test failed, and
`Path("")` is `.`, the process's working directory. A negative control run
from the checkout once reached `shutil.rmtree(Path(""))` and emptied the
repository, `.git` included. Before a delete, check that the path is non-empty,
absolute and inside the sandbox, and run suites from a scratch directory so a
relative path can only land there.

**Guard the sandbox by its traces, not by the live state's stillness.** A case
asserting that the real clipboard, state directory or config is byte-for-byte
unchanged fails whenever you, a live agent or another suite touches it during
the run. Assert instead that nothing the suite made reached it: no sandbox
path or marker in the real file, no entry for the suite's socket, and that
the stub took the call that the real tool would otherwise have taken.

**Watch what runs _inside_ the sandbox, too.** A shell a test starts may load
production hooks with opinions of their own, such as a `precmd` that clears
state when a prompt returns. That shell becomes a second writer, racing the
case for the same state and winning whenever it finishes loading last. Give a
test pane a non-shell process, or a shell started with `-f`.
