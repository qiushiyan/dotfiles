# Zsh configuration

Package: `zsh/` → `~/.zshrc`, `~/.zshenv`, `~/.zlogin`, `~/.config/zsh/`.

## Startup files

Which file a change belongs in is most of the work, because each runs for a
different kind of shell:

- **`.zshenv`** — _every_ zsh invocation, including scripts and `ssh host cmd`.
  Sets `typeset -U path`, sources `toolchain.zsh`, which puts Homebrew and the
  other tools on `PATH` (the system `/etc/zprofile` only fires for login
  shells, so `ssh host cmd` and mosh-server would otherwise miss them), forces
  a UTF-8 locale for the same reason, then sources every other
  `~/.config/zsh/*.zsh` so functions and aliases exist everywhere, then this
  machine's host file (§ Machines), then takes `FORCE_HYPERLINK` out of the
  shells Claude Code runs its tools in and sets global options such as
  `EQUALS` off.
  It must end with status 0 (§ Lessons learned).
- **`.zprofile`** — login shells only; each machine's own (below).
- **`.zshrc`** — interactive shells only. oh-my-zsh (with `zstyle ':omz:update'
  mode disabled` so interactive update prompts never block `drive open`'s
  `zsh -lic` launches), syntax highlighting, completions, Oh My Posh
  prompt, fzf/zoxide, the lazy `nvm` stub.
- **`.zlogin`** — login shells only, after the other startup files. Reapplies
  the shared tool paths so login profiles cannot shadow the selected Node.

They load `.zshenv` → `.zprofile` → `.zshrc` → `.zlogin`, skipping files that
do not apply to the shell's mode.

**`~/.zprofile` is not in this repo.** It is each machine's own: OrbStack's
installer adds its line, and a machine adds what is its alone (the minis'
`AWS_PROFILE`). It needs no `brew shellenv` line, since `toolchain.zsh` sets
Homebrew's environment; a machine that still has one works the same, pays its
fork, and exports `FPATH`, which `.zshrc` undoes (§ Completion dump).
`/etc/zprofile`'s `path_helper` puts `/usr/bin` first in a login shell, where
macOS's Python 3.9 would shadow Homebrew's, so `.zshrc` reapplies
`toolchain.zsh` after plugin setup and `.zlogin` does for login shells,
including non-interactive `zsh -lc`.

`toolchain.zsh` owns CLI install directories for every shell mode. Add new
tool paths there, not to a static `PATH` in Codex's `shell_environment_policy`:
Codex inherits its environment (`inherit = "all"`) and `.zshenv` supplies the
paths even when the app starts from the GUI.

```text
symptom → an agent shell reports `command not found` for a CLI the terminal runs
owner   → toolchain.zsh, sourced by .zshenv and reapplied by .zshrc and .zlogin
causes  → the tool's directory is added only by .zshrc, which a non-interactive
          shell skips; or a static PATH in Codex's shell_environment_policy.set
          omits it
```

To see which startup mode loses the tool, probe each one from a bare `PATH`:

```zsh
for mode in -c -lc -ic -lic; do
  print -r -- "mode=$mode"
  /usr/bin/env PATH=/usr/bin:/bin:/usr/sbin:/sbin /bin/zsh "$mode" \
    'whence -p <cli> node pnpm'
done
```

Only the interactive modes finding it means path setup misplaced in `.zshrc`.
A login mode selecting Homebrew's Node means the `.zlogin` reapplication is
missing. Every mode finding it while the agent still fails means the agent's
own environment override or a stale shell snapshot, which restarting the app
refreshes. The setup shares installed-tool paths only: exports, credentials
and a virtualenv activated in another terminal do not travel.

## Modules

Sourced by `.zshenv`; `toolchain.zsh` first, then the rest in glob order.
Every module therefore runs in every zsh, non-interactive ones included, so it
depends on neither zle nor anything `.zshrc` sets up.

```
zsh/.config/zsh/
  toolchain.zsh    # shared CLI paths, pnpm globals, default Node via nvm
  aliases.zsh
  git.zsh          # git aliases, worktree helpers, the one git() wrapper
  nav.zsh          # jumps and pulls: p/pp [--cd] (planlab checkout + handoff briefs), y
  utils.zsh        # loc, dotadd, cpwd, the mobile `agents` session, …
  theme.zsh        # the $TERMINAL_THEME switch
  cwd-guard.zsh    # deleted-cwd defenses: _cwd_guard at startup, zshreload (tests/ has its harness)
  claude.zsh       # multi-account launchers (x, x-<name>) — see claude-accounts.md
  codex.zsh        # Codex and Astra launchers through Headroom (agent-clis.md § Codex launchers)
  agy.zsh          # agy() trusts the launch folder for that session; neon() names Neon from models.toml (antigravity-cli.md)
  xcode.zsh
  rex.zsh          # inside Rex: starts rexd, reports long commands as status (docs/rex.md)
  cout.zsh        # execution boundaries for the cout recorder (~/dev/cout)
  grokbot.zsh      # in the Grok Bot app's shells only: logs each command, an EXIT trap, for grokbot-transcript
  proxy.zsh
  hosts/<machine>.zsh  # one machine's identity (§ Machines); outside the glob
  tests/           # suites (docs/testing.md); outside the glob
```

## Machines

The laptop and the two office minis (`docs/qiushi-mini.md`,
`docs/qiushi-mini-2.md`) stow this same package, so all run one `.zshenv`,
`.zshrc` and `.zlogin` and every module.
A new module reaches every machine without a list to update. Two rules keep
that working:

- **Check for the tool, not the machine.** A line that needs something a
  machine may lack guards on it: `[[ -r ~/.cargo/env ]]`, or a `(N/)` glob
  qualifier on a completion directory. The GCP variables are set only where `gcloud` is
  installed, and the lazy `nvm` stub loads Homebrew's nvm or the installer's
  copy, whichever exists. A `toolchain.zsh` PATH entry for a directory a
  machine lacks is a harmless miss. A module that only defines functions
  (`xcode`, `proxy`) needs no guard: its functions just fail where the tool is
  absent.
- **Only identity is per machine.** What is about being a particular
  machine, such as its prompt badge, its SSH client quirks or the account its
  `~/.claude` is logged in to, goes in `hosts/<name>.zsh`. `.zshenv` sources it last, in every shell, when the
  untracked one-word `~/.config/machine` names it, so it can override a
  module. The markers are `mac`, `mini` and `mini2`; a machine
  without a marker loads no host file. A marker naming a missing file warns
  in interactive shells only, since stderr in a non-interactive shell lands
  in tool output. The same marker tells a Claude Code session in this
  repository which machine it is on (`.claude/hooks/machine-context.sh`).
  `$HOST` is not the key because the mini reports a DHCP name (`Mac.lan`).

Per-machine state stays out of both: `~/.secrets`, `~/.zprofile`, logins,
and headroom's generated account launchers. `tests/portability.test.zsh`
starts the package on a bare `$HOME` and fails on startup noise, a module
that did not load, or a host file that did not load from its marker.

## Toolchain conventions

- **Node** — nvm, default `lts/*`, lazy-loaded (below). `toolchain.zsh` resolves
  the default version's `bin` into `$NVM_BIN` without spawning a subprocess.
- **Python** — `python` is a _function_ delegating to `command python3`
  (Homebrew's), never an alias, so an active virtualenv still wins.
- **Package manager** — pnpm preferred over npm.
- **Editing** — `set -o vi`; vim keybindings everywhere.
- **Secrets** — untracked, mode `600`, read by `.zshrc` from two files:
  `~/.secrets.shared`, the keys every machine uses, which `twin` carries
  between them, then `~/.secrets`, this machine's own, which never leaves it.
  A key's reach is decided by the file it is written in. **No program inherits
  a key**: agents printed them into transcripts with `env` and `ps eww`.
  `$NAME` works at the prompt. A program gets a key in a checkout that
  the table in `secrets.zsh` gives it to, or through `with-secrets NAME -- <command>`,
  which `pi`, `ctx7` and Codex's context7 server already go through. A new
  tool that reads a key from its environment needs one or the other. An app,
  pane or server started before 30 December 2026 keeps the old environment
  until it restarts.

## Completion dump

oh-my-zsh keeps compinit's dump in `~/.zcompdump-<host>-<version>` and deletes
it whenever the fpath recorded there differs from the current one; a rebuild
adds 200–350 ms to that shell's start. So `.zshrc` gives every interactive shell
the same fpath before it sources oh-my-zsh: it drops inherited `$ZSH/*`
entries, deduplicates (`typeset -U`), pins Homebrew's and OrbStack's
completion directories, and unexports `FPATH`.

The export is the trap. A `brew shellenv` line in `~/.zprofile` runs
`export FPATH`, so without the unexport a child shell (nested `zsh`, `zshreload`, a pane whose server
captured the variable) inherits its parent's oh-my-zsh entries and adds them
again; each such context has a different fpath and rewrites the shared dump.
The pinned directories are the ones only a login shell's `~/.zprofile` may
add; without the pin another shell lacks `brew`, `docker` and
`orb` completions and records yet another fpath. A new completion directory belongs in that pin,
guarded with `(N/)`, not on an exported `FPATH`. `tests/portability.test.zsh`
checks that an inherited `FPATH` changes nothing and does not leak.

## Copying a command and its output

`cout [N]`, in a Rex block, copies a completed command and its terminal
output to the clipboard of the machine whose app shows the block, through
`toclip` when it is installed (`docs/qiushi-mini.md` § Clipboard), else
`pbcopy`. Usage belongs to `cout --help`; Rex has no copy key yet
(`docs/rex.md` § Open questions).

The engine is the `cout` CLI (`~/dev/cout`, built into `~/.local/bin` on each
machine). Its README owns the block's recorder (a detached recorder on Rex's
data stream), the marker protocol, completed records and indexes, retention
and its limits, and replay.

`zsh/.config/zsh/cout.zsh` owns execution boundaries and shell identity:
`preexec` saves the exact command text and the working directory, then marks
the start, `precmd`/`zshexit` mark the end, and `zsh/.zshrc` registers these
hooks after Oh My Posh consumes the exit status. Standalone copies and empty
or cancelled prompts create no record. The hooks record only where
`TERM_PROGRAM` is `rex`, which Rex sets for its own children, so a
`REX_BLOCK` inherited elsewhere records nothing. A shell publishes whether it
is at a prompt, and its latest command, as the store's `state` file, renamed
into place with zsh/files' `zf_mv` (loaded alone, so the user's `mv` stays the
command).

Every active execution receives output, so a parent `zsh` or `ssh` record
contains the nested interaction; a local child shell has its own index, and
`exec zsh` starts a new one. Shared history and prompt themes do not determine
boundaries.

Recordings live under `${XDG_CACHE_HOME:-~/.cache}/cout` (700/600); oldest
records expire first. Leave cleanup to the recorder: deleting an active cache
interrupts recording and prompts for a reload.

`zshreload` picks up changed shell hooks but reuses the block's live
recorder, so a new `cout` build or changed retention needs a new block. After a
recorder failure, reload the shell and run a new command to resume capture;
earlier output is gone. The isolated suite is
`scripts/.local/share/dotfiles/tests/test-cout-rex.py`.

## Lessons learned

Read before editing.

- **Reload with `zshreload`, never `source ~/.zshrc`.** Re-sourcing only
  _adds_ state; it cannot drop deleted aliases, functions, or exports.
  `zshreload` is `exec zsh -l` behind a cwd check, because a zsh started in a
  deleted directory freezes the pane at the first keystroke
  (`cwd-guard.zsh`'s header has the mechanism and both defenses).
- **`.zshenv` must end with status 0.** A non-zero last statement silently
  breaks `source ~/.zshenv && …` chains, so whatever comes last is a plain
  command or a complete `if`, never a short-circuiting `&&`.
- **Starting a shell forks no tool for its setup.** `toolchain.zsh` sets
  Homebrew's variables (`brew shellenv` costs 15 ms), `ZSH_DISABLE_COMPFIX`
  skips oh-my-zsh's `compaudit` (10 ms), and `_init_cached` in `.zshrc`
  sources fzf's and zoxide's init from a cache that follows the binary. A new
  tool's init goes through it unless its output differs per shell, as
  oh-my-posh's does. Pinned by `tests/portability.test.zsh`.
- **nvm is lazy-loaded.** Eagerly sourcing `nvm.sh` costs ~230 ms per shell.
  `toolchain.zsh` already puts the default Node on `PATH` cheaply; an `nvm()`
  stub in `.zshrc` loads the real nvm on first call. Don't reinstate eager
  `source nvm.sh`.
- **`typeset -U path`** (in `.zshenv`) keeps `$PATH` duplicate-free no matter how
  often the config is sourced.
- **Functions, not aliases, for real command names.** Aliases resolve before
  `$PATH`, so `alias python=…` shadows virtualenvs; `python` is a
  function for this reason. Start non-trivial functions with `emulate -L zsh`
  so ambient options can't change their behavior.
- **Completions register late.** `compdef` exists only after oh-my-zsh runs
  `compinit`, so a module sourced by `.zshenv` defers registration to a
  function `.zshrc` calls afterward (`_git_zsh_register_completions`). Don't
  re-source whole files just to register completions.
- **A function in `.zshrc` replaces a module's function of the same name**,
  because `.zshrc` runs after `.zshenv` sourced the modules; a second `git()`
  there silently disables `git.zsh`'s branch guard in interactive shells.
  Extend the module's function instead; `tests/portability.test.zsh` checks
  that `git()` comes from `git.zsh`.
- **Autosuggestions bind their widgets once**, at the first prompt
  (`ZSH_AUTOSUGGEST_MANUAL_REBIND=1` in `.zshrc`, which says why it is safe).
  A widget created later gets no suggestion handling until
  `_zsh_autosuggest_bind_widgets` runs.
- **`EQUALS` expansion is off, machine-wide** (`unsetopt EQUALS` in
  `.zshenv`, whose comment has the mechanism): with it on, an agent's
  bash-flavoured `echo ====` aborts the rest of the eval'd line. A script
  that wants the default back uses `emulate zsh` or `zsh -f`. Pinned by
  `zsh/.config/zsh/tests/portability.test.zsh`.
- **Claude's tool shells take bash habits.** With `CLAUDECODE` set, `.zshenv`
  turns `NOMATCH` off, so `grep --include=*.ts` reaches grep as written instead
  of aborting the line, and `.zshenv` and `.zshrc` drop the one- and two-letter
  aliases, which break a helper function of the same name. A person's shell
  keeps both. Pinned by `zsh/.config/zsh/tests/portability.test.zsh`.
- **Claude's git discards are saved, not refused.** In those shells `git()`
  (`git.zsh`) commits the uncommitted changes to tracked files to
  `refs/wt-trash/<epoch>.<pid>/<n>-discarded` before a `reset --hard`, a forced
  checkout or a whole-tree restore, prints the `git restore --source=` that
  brings them back, and gwt expires the ref with its own.
  `block-dangerous-git.py` lets the command through only when the session
  inherited `GIT_SAVES_DISCARDS`: Claude Code snapshots functions as a session
  starts, so an older session still runs the `git()` of its start. Untracked
  files are not saved, so `git clean -f` stays refused.
- **`FORCE_HYPERLINK` is for Claude Code's own screen.** `rex.zsh` and the
  mini's host file set it where Claude Code cannot tell that the terminal takes
  OSC 8 links. Every other program that reads it writes links into pipes too,
  and Claude Code hands a tool's output to the model with the escape byte
  stripped, as `]8;;url\label` text. `.zshenv` unsets it in any shell with
  `CLAUDECODE` set, after the host file so nothing sets it again. Pinned by
  `zsh/.config/zsh/tests/portability.test.zsh`.
- **The prompt renders in a daemon.** `zen.omp.json`'s `streaming` makes each
  interactive shell keep one `oh-my-posh serve` (about 15 MB), which renders
  in memory and hands over the transient prompt ready-made. Without the key,
  Oh My Posh's init falls back to spawning its CLI on every Enter, before the
  command can start, and again for every prompt. `POSH_DISABLE_STREAMING` set
  before `.zshrc` runs turns it off for a shell. Oh My Posh's own
  `pwd: osc7` writes `file://host//path` with spaces and UTF-8 unencoded, so
  oh-my-zsh's `precmd` keeps reporting the directory.
- **`zshexit` hooks also run in a subshell that calls `exit`**, `( … exit )`
  or `$( … exit )`, not only when the shell exits. `rex.zsh`'s, `cout.zsh`'s and
  Oh My Posh's do not check for one, so such a subshell clears the running
  command's Rex badge, writes cout's end marker early and stops the prompt
  daemon, which the next prompt restarts. A new `zshexit` hook returns first
  when `(( ZSH_SUBSHELL ))`.
- **Measure, don't guess.** Profile with `zmodload zsh/zprof`; verify a perf
  change with an _interleaved_ A/B benchmark (`git stash` the change, time both
  back-to-back, repeat) on a quiet machine — not before/after numbers taken
  minutes apart or under a running suite. Time a hook in a loop after one
  warm-up call, which pays its setup; time what a person feels on a pty, from
  Enter to zle's bracketed-paste-on (`\e[?2004h`).
