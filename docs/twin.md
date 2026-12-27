# Working across the machines (`twin`)

Three machines are worked on: the laptop (`mac`), the office mini (`mini`,
headless compute) and the office workstation (`mini2`). None is a copy of
another. Every repository, this one included, is an ordinary clone on each.
`twin` (`~/dev/twin`, on PATH on each) covers what git does not: it says what
is unsent on every machine, moves the gitignored files a manifest lists, and
has each machine build and activate for itself.

`docs/qiushi-mini.md` and `docs/qiushi-mini-2.md` are the minis as machines:
reaching them, their toolchains, the jobs they host.

## What moves, and how

```text
tracked content            git: commit, push, pull on each other machine
carried paths              twin: gitignored files the manifest lists, reconciled through the mini
CLIs, apps, stow links,    never move: each machine builds from its own clone
  Codex and agy settings,
  agents
uncommitted work,          nothing: commit and push, or it stays where it is
  branches with no upstream
OAuth logins, ~/.secrets,  nothing: per machine by design
  ~/.planlab/.env,
  node_modules, build output
session transcripts,       nothing: per machine; the obelisk skill asks each
  their mirror,              (docs/claude-sessions-store.md)
  obelisk's index
```

`twin` never commits, pushes or merges. It changes tracked files only when a
person runs `twin sync`, `twin repos pull` or `twin repos clone`; the hourly
tick never does.

The manifest is `twin/.config/twin/twin.toml`, stowed to
`~/.config/twin/twin.toml`: the machines and which one reconciles, the
repositories every machine holds, each one's carried paths, the tools each
machine builds, the packages a machine stows. `~/.config/machine` (`mac`,
`mini` or `mini2`) tells `twin` where it is; without it `twin` refuses to run.

The manifest registers a repository that two machines or more work on. One
worked on a single machine, iTELL's on the laptop (`docs/repos.md`), is an
ordinary clone there, which `twin repos status` lists as unregistered; with
one machine there is nothing to carry or pull between. A dormant project
keeps one copy on mini2, the machine Time Machine backs up
(`docs/recovery.md`), when it holds files its remote lacks, and none when
it holds none.

## Status

```bash
twin status                 # every machine; run before leaving a desk and on sitting down
twin status dotfiles        # one target, every item listed; only it is inspected
twin status --recorded      # ask no other machine; show their last recorded state
twin status --json          # the same items, for a program
twin repos status           # only repositories; also lists unregistered checkouts under ~/dev
twin files status           # only carry sets
twin tools status           # only tools
```

```text
attention: 3
  mac dotfiles: unpublished — main is 2 ahead of origin/main. Clear: git push
  mini planlab: behind — develop is 10 behind origin/develop as of the fetch at 2026-10-05 14:02. Clear: twin repos pull planlab
  mini (recorded 2026-10-05 09:12) wiki: uncommitted — 3 paths in ~/wiki. Clear: commit or discard
```

The attention block is the last thing every command prints. Each line is
machine, target, condition, and the command that clears it; run that command
on the machine the line names.

```text
exit 0   nothing needs attention on any machine
exit 1   something does
exit 2   the command itself failed
```

- **uncommitted, unpublished, local-only in use, behind:** work in a main
  checkout, or on a branch another machine has checked out too. A main
  checkout is what every machine pulls, so work left there is work the
  others lack;
  `local-only, in use` is a branch with no upstream checked out there.
  `behind` is as of that machine's last fetch: status never fetches; the
  hourly tick does.
- **own work** (informational): the same conditions in a linked worktree,
  or on a branch ahead of its upstream that no other machine has checked
  out. It becomes attention once another machine checks out the same branch.
- **counted earlier** (informational): how many linked worktrees show the
  uncommitted paths their machine last counted, and from when. Only a status
  over every target has them, and only where no other machine has the branch
  checked out; one of them that shows nothing had nothing uncommitted then.
  `twin status <target>` counts that target's now.
- **uncommitted unknown:** another machine has the branch checked out, and
  the worktree's machine could not count it again.
- **absent:** registered in the manifest, no clone on that machine.
- **not registered:** another machine's manifest does not list the
  repository; pull and apply dotfiles there.
- **tool behind, activation behind, codex config behind, agy settings
  behind:** the checkout moved
  and what is installed or stowed did not.
- **tool differs:** each machine built the tool from a different commit,
  usually because their checkouts are on different branches. Each is current
  against its own checkout, so nothing else would say it.
- **needs resolving, blocked, not enrolled:** a carry set (§ Carried files).
- **stale:** a pair's last reconciliation is over 26 hours old though the
  hub answers: its hourly tick is not running. `twin files sync <target>`
  runs it now; `launchctl print` on the mini says why the tick stopped
  (§ The hourly tick).
- **unused state:** this machine holds `unison/`, `files/` or `receipts/`
  from a build before pairs; nothing reads them, and they can be deleted.
- **not reachable:** a machine did not answer, and its lines come from the
  record of it, each carrying when its target was seen. An
  unreachable machine is never shown clean.

With no target, a repository's many items under one condition fold into one
counting line, and informational lines of one condition fold into one line
naming the repositories; name the target to see each. A Claude Code session
started in this repository gets `twin status dotfiles --recorded` at session
start (`.claude/hooks/machine-context.sh`).

## Common cases

### After a push: one command

```bash
twin sync                  # in a repository's checkout or worktree: that repository; anywhere else:
                           # everything. On every machine: pull what is behind, install what moved,
                           # apply dotfiles if it moved, sync carried files; ends with the status of all
twin sync --all            # everything, from anywhere
tall                       # = twin sync --all (zsh/.config/zsh/aliases.zsh)
twin sync headroom gwt     # only these targets
twin sync tools            # only the tools that belong to no repository (the pnpm pins)
twin sync --here           # only this machine
```

```text
✔ mac   headroom  installed
✔ mini  headroom  pulled     3 commits, +42 -7
✔ mini  headroom  installed
· current on mac and mini: gwt
· current on mac: headroom
attention: none
```

`✔` is what the run changed; `✘` is what it would have done and did not,
with the reason (a pull refused, a tool not built); a dim `·` line names
what it checked and found current. A pull counts the commits that arrived,
the number `twin status` gave as `behind`, and the lines they add and
remove. Colour appears on a terminal only, and so do the steps drawn while
the run goes: each one under way on any machine, with how long it has run,
erased before the report prints. Every machine does its part at the same
time, then the carried files are reconciled.

It does the same on whichever machine it is run from, and only what is
behind: a repository that is current is not pulled, and a tool whose checkout
did not move is not rebuilt. It never forces and never switches a branch. A
main checkout that is behind and has uncommitted work, or has diverged, is
left alone and listed as `pull refused`, and a tool is not built from a
checkout holding uncommitted changes. Dotfiles is applied when its checkout
moved; a Codex source edit that was never committed waits for
`twin dotfiles apply`. It pulls main checkouts, not linked
worktrees, and it cannot move what was never pushed: that shows in the final
block as `unpublished`. The run ends with the status of what it covered, so
an empty attention block is the whole answer; `twin status <target>` lists
each item the closing block folds.

```text
exit 2, "mini2: not reachable … mini2 was not brought up to date"
        -> the machines that answered are done; run it again when mini2 is awake
both tool differs — gwt: mac built 8b7d0e4 (main), mini built 3f2a1c9 (release)
        -> the checkouts are on different branches; put them on the same one, then sync
⠼ mini  sync  4m02s, and never a step of the mini's own beneath it
        -> the mini's twin is an older build, which does not report its steps; twin tools install twin there
✔ mini  headroom  pulled  3f2a1c9 → 8b7d0e4
        -> revisions where a count belongs: the mini's twin is an older build; twin tools install twin there
```

The sections below are the same steps one at a time.

### A commit made here is needed there

```bash
git push                              # here
twin repos pull <target>              # there: fetch, then fast-forward only
twin repos pull                       # there, inside a linked worktree: pulls that worktree
twin repos pull planlab --both        # from any machine: pull on every machine, each reports for itself
pp                                    # = twin repos pull planlab planlab-handoffs --both
```

A pull refuses a dirty or diverged worktree and says why; nothing is changed.

### The pulled repository is dotfiles

```bash
twin repos pull dotfiles
twin dotfiles apply                   # restow (includes Pi setup, docs/pi.md), render Codex and agy settings
twin dotfiles apply --load-agents     # also load this machine's launchd agents not yet loaded
```

A pull alone restows nothing. Apply is per machine and never runs for
another.

### The pulled repository is a tool

```bash
twin repos pull headroom
twin tools install headroom           # make install, from this machine's clone
twin tools install --all              # every tool in the manifest
twin repos pull twin && twin tools install twin   # twin itself: on every machine, or twin sync twin
```

Each machine calls the others' `twin` over ssh, so a `twin` change is
installed on every machine. A pair whose other side runs a build from
before pairs is blocked: `the twin on mini2 predates more than two machines;
twin tools install twin there`. Such a build cannot read a manifest of more
than two machines at all, so there it is
`git -C ~/dev/twin pull && make -C ~/dev/twin install`.

### A branch continues on another machine

```bash
git push -u origin my-branch          # here, before leaving: a branch with no upstream does not travel
git fetch && git switch my-branch     # there
```

### A secret or env file changed

```bash
twin files sync planlab               # from any machine; the mini does the reconciling
twin files sync --all
# or wait: the mini's hourly tick syncs every enrolled target
```

```bash
# ~/.secrets.shared   keys every machine uses; carried
# ~/.secrets          this machine's own; never carried
echo 'export NEW_API_KEY=…' >> ~/.secrets.shared     # then: twin files sync home
```

### A new repository on every machine

```toml
# twin/.config/twin/twin.toml
[repos.newproj]
path  = "~/dev/newproj"                           # must start with ~/
url   = "https://github.com/qiushiyan/newproj.git"
carry = [".env", "notes.local"]                   # gitignored paths, literal, files or directories
# branch = "main"                                 # optional: pull refuses any other branch
```

```bash
git add docs/repos.md                                   # with its entry written
git commit -am "twin: register newproj" && git push    # in ~/dotfiles, on the machine that has it
twin repos pull dotfiles && twin dotfiles apply         # on each other machine
twin repos clone newproj                                # on each other machine
twin files enroll newproj                               # on any: lists equal / differs / one-sided
twin files enroll newproj --copy-missing                # then send the files the new clone lacks
```

### A repository gains a carried path

```toml
[repos.planlab]
carry = ["application/.env.development.local", "application/.env.new"]   # added
```

```bash
# commit, push, pull and apply dotfiles on every machine first, then:
twin files enroll planlab --copy-missing    # a path the enrollment does not cover blocks the target
```

### A new tool, or a new version of one

```toml
[tools.mytool]                 # built on each machine by `make install` in its clone
method = "make-install"
repo = "mytool"

[tools.obelisk]                # a pnpm global at one version on every machine
method = "pnpm-global"
package = "@obelisk-apps/cli"
version = "<exact version>"    # use the release verified by the Obelisk skill
```

```bash
twin tools install mytool      # on each machine
twin tools install tabtype     # on another machine, after a TabType release: the newest any machine runs
```

### A package or a launchd agent on one machine

```toml
[machines.mini]
packages = ["claude", "zsh", "newpkg"]    # the mini stows this list; the laptop and mini2 the Makefile's default set
```

```bash
# a plist goes in the package of the machine that runs it; it carries that machine's home path
launchd-mac/Library/LaunchAgents/com.qiushi.thing.plist
launchd-mini/Library/LaunchAgents/com.qiushi.thing.plist
twin dotfiles apply --load-agents         # on that machine
```

### A Codex setting

```bash
$EDITOR twin/.config/twin/codex/shared.toml    # every machine
$EDITOR twin/.config/twin/codex/mini.toml      # one machine (mac.toml for the laptop)
twin dotfiles apply                            # on each: renders ~/.codex/config.toml
twin dotfiles apply --replace-codex-config     # discard a local edit that blocks the render
```

`~/.codex/config.toml` is a rendered file, never a link (§ Codex config).

### A machine is asleep or down

```bash
twin status                    # works; its lines are its last recorded ones
twin repos pull planlab --both # the machines that answer pull; it is listed not reachable
twin files sync home           # the mini reconciles with each machine that answers; exit 2 names the one that did not
twin files sync home           # with the mini itself down: exit 2, the hub did not answer; nothing moves until it is back
```

A machine that comes back is brought up to date by the next run, the hourly
tick included.

### A new machine joins

Every machine runs the current `twin` (`twin sync twin`) before the manifest
names the newcomer. Enrolling keeps each pair already enrolled, so a
deletion or a conflict waiting there still waits, and starts only the
newcomer's pair; it ends with every machine holding what that pair copied.

```bash
# twin.toml: [machines.<name>] with its ssh alias, and packages unless it takes the default set;
# hosts/<name>.zsh and launchd-<name>/; every machine reaches it by that alias
BOOTSTRAP_MACHINE=<name> ./scripts/bootstrap.sh          # there: marker, stow, Brewfile, toolchain, twin
twin repos clone <repo>                                  # there, for each repository in the manifest
twin tools install --all                                 # there
twin files enroll <target> --copy-missing                # on any machine, for each carrying target
twin dotfiles apply --load-agents                        # there
```

Then write the file that keeps Claude Code from deleting transcripts, which needs
the password (`docs/claude-sessions-store.md` § Retention is set machine-wide).

macOS loads nothing from a `~/Library/Fonts` created after the login, and
restarting `fontd` does not change that: restart the machine once the Brewfile's
fonts are in, then check with `ghostty +list-fonts --family="JetBrainsMono Nerd Font"`.

The clones arrive with no setup of their own. A work checkout's machine-level setup, its repo-local
commit identity included (nothing carries it), is in `docs/qiushi-mini.md`
§ Toolchain and § planlab checkout.

A repository whose carried path is ignored only by each clone's
`.git/info/exclude` (planlab's `/.githooks/reference-transaction`, tabtype's
`HANDOFF.md`) needs that line in the new clone too, or enrollment stops at
`blocked — … is not gitignored in the checkout`.

### A run was slow, or failed partway

```bash
pp --trace                     # any twin command with --trace: recorded on every machine it reaches
twin trace                     # the newest run recorded from this machine
twin trace <run>               # one by name, from any machine (ls ~/.local/state/twin/trace)
twin trace --json              # every event, for a program
```

```text
run 20261008T104131-mini-22540
mini  twin repos pull planlab --both --trace  started 11:41:31.730, 1.402s, exit 0
  +0.001s     0.876s  git fetch --quiet  [~/dev/planlab/main]
  +0.001s     0.877s  · mini planlab fetch
  +0.001s     1.120s  ssh mac twin repos pull planlab --json
  +0.880s     0.453s  git status --porcelain  [~/dev/.worktrees/main/fix/steward-account-login]
    mac  twin repos pull planlab --json  started 11:41:31.790, called by mini-22540, 1.034s, exit 0
      +0.002s     0.702s  git fetch --quiet  [~/dev/planlab/main]
```

Each line is a process the run started, or a step it marked (`·`): when it
began, as an offset from the start of that machine's twin, and how long it
ran. Another machine's twin sits under the call that started it, on its
own clock, so its offsets never compare with the caller's; the call's line
is where it falls in the run. A traced run does and prints exactly what it
would have untraced, and each machine keeps its newest 30 runs. A launchd
agent records each of its runs with `TWIN_TRACE=1` in its environment.

```text
note: mac's twin predates tracing; its half of the run is not shown
        -> twin tools install twin there
git status --porcelain taking ~1s in a planlab worktree
        -> its untracked cache is stale, or the vnode cache is too small: docs/git-performance.md
```

## Carried files

A carry set is reconciled, not copied in a direction: a file changed on one
machine reaches every other, whichever it was. What cannot be decided stops
and waits. The mini, the manifest's `reconciles`, runs Unison with each
other machine in turn, and a change a later pair brings is carried back
through the earlier pairs in the same run; each pair is enrolled and
reported on its own (`mini and mini2 planlab: …`).

```bash
twin files enroll <target>                    # first reconciliation: list, then reconcile
twin files enroll <target> --copy-missing     # also copy paths that exist on one machine only
twin files sync <target>                      # every later run
```

```text
· mini and mac planlab: equal on both: application/.env.development.local
· mini and mac planlab: differs: .tabtype.local.toml                                -> needs resolving
· mini and mini2 planlab: on mini only, held: application/tests/e2e/loopy-stress/.env.smoke.local
                                                                     -> held until resolved or --copy-missing
· mini and mac planlab: same content, modes differ: … (mini 644, mac 600)  -> chmod one to match, then sync
```

### Changed on two machines, or deleted on one

Nothing is overwritten. The path is listed in every run until resolved:

```bash
twin files resolve home .secrets.shared --keep mac   # the laptop's copy wins, on every machine
twin files resolve home .secrets.shared --delete     # remove every copy
ls ~/.local/state/twin/replaced/                     # what a resolution replaced or removed, on the machine that held it
```

`--keep` naming the machine where the file is gone is refused: use `--delete`,
or `--keep` the machine that still has it to bring it back.

### Blocked

```text
blocked — the enrollment is incomplete: a receipt or a reconciler record is missing   -> twin files enroll <target>
blocked — the manifest lists X, which the enrollment does not cover                   -> twin files enroll <target>
blocked — the two machines declare planlab differently: dotfiles is at a1b2c3d on mac
          and 9f8e7d6 on mini; mini is behind                                          -> pull and apply dotfiles there
blocked — on mini, notes: holds a file git neither tracks nor ignores, notes/x.md     -> ignore or commit it
blocked — on mini2, HANDOFF.md: is not gitignored in the checkout                     -> the clone's .git/info/exclude line
blocked — the twin on mini2 predates more than two machines                           -> twin tools install twin there
blocked — the pair's enrollment by mini at … was replaced on mac by mac's at …        -> twin files enroll <target>
```

The last one follows a hub that moved and came back: a pair's record from
before the move describes files that may have changed under the other hub,
so it is enrolled again rather than run.

### What may be carried

```toml
# each line is its own example
carry = [".env"]               # ok: a literal path that git ignores
carry = ["sources"]            # ok: a directory; files git tracks inside it stay git's
carry = ["*.env"]              # refused: no wildcard
carry = ["README.md"]          # refused: a tracked file
carry = ["node_modules"]       # refused: build output, at any depth
[home]
carry = [".config/slack"]      # ok: paths under $HOME, outside any repository
carry = [".ssh/config"]        # refused: ~/.ssh, ~/.gnupg, ~/.secrets, gh's config, ~/.claude, ~/.codex
carry = [".config"]            # refused: it holds gh's config; so is a path reaching one through a link
carry = ["dev"]                # refused: it holds registered repositories
```

- **What moves is what the manifests of a pair declare now.** A path
  dropped from the manifest stays on disk on every machine, and no run moves
  it again, a resolution included.
- **A pull is refused when the incoming commits add a file where a carried
  one sits.** Git treats an ignored file as expendable and would replace it.
  Move the carried file aside or drop it from the manifest, then pull.
- **A carried copy is a replica, not a backup.** An edit, a truncation
  included, reaches every other machine; only a deletion does not.
  `docs/recovery.md` owns backups.
- **Neither mini is a trust boundary**
  (`docs/qiushi-mini.md` § Reaching the laptop): whatever is carried is
  readable by every agent session on each.
- Finder's `.DS_Store` is never carried.

## The hourly tick

```bash
launchctl print gui/$(id -u)/com.qiushi.twin-tick | grep -E 'state|runs|last exit'
tail -20 ~/Library/Logs/twin-tick.log        # ends with this machine's attention block
launchctl kickstart gui/$(id -u)/com.qiushi.twin-tick    # run it now
```

```text
the mini        files sync --all first, as the hub
every machine   repos fetch --all, record its observation, exchange it with every machine that answers
```

The tick counts every worktree's uncommitted paths, which a status over every
target then shows for the worktrees only that machine works in.

It never pulls, installs or applies, so it changes no tracked file and
nothing a running session has open.

## Codex config

```text
twin/.config/twin/codex/shared.toml     every machine
twin/.config/twin/codex/<machine>.toml  merged over it on that machine
~/.codex/config.toml                    kept from the local file: the keys in codex_runtime_tables
                                        (trust decisions, the desktop app's plugins and MCP servers)
```

Codex, its desktop app and `workspace-trust` write to the local config, so
it cannot be a link into this repository. A render preserves both project
trust (`docs/claude-accounts.md` § Use patterns) and each account's hook
decisions (`docs/planlab.md` § Changing it). Editing a setting outside the
runtime keys, including the `/model` default, creates drift.

```text
mac dotfiles: codex drift — ~/.codex/config.toml was edited locally: model
```

```bash
$EDITOR twin/.config/twin/codex/shared.toml && twin dotfiles apply   # keep it: move it into the source
twin dotfiles apply --replace-codex-config                           # or discard it
```

`skill-sync` writes its generated block into the shared source, so its
changes reach Codex at the next apply.

A new model can need a newer `codex` than a machine has, and the old client's
error blames the account ("not supported when using Codex with a ChatGPT
account"), as Astra 6.3 did one patch release before the client that runs it.
Before naming a new model in [`models.toml`](model-selection.md), run one
`codex exec -m <model>` turn on each machine.

The Antigravity CLI's settings are rendered the same way from
`twin/.config/twin/agy/`, except that the source owns only the keys it sets
(`docs/antigravity-cli.md` § Settings: rendered by twin, never a link).

## Why it is shaped this way

- **No machine is authoritative, for any kind of state.** A mirror from
  the laptop loses whatever is edited on the mini, without notice, at the
  next sync; every transport here is git or a reconciler, and neither takes
  a direction.
- **Carried paths are an allowlist.** "Everything git ignores, minus
  artifacts" copies `node_modules` the first time an exclusion is forgotten.
- **A conflict or a deletion stops and reports.** A destroyed secret costs
  more than a manual step.
- **Unknown is not clean.** A sleeping machine, a failed fetch and a missing
  record are each reported as what they are.
- **The timer integrates nothing.** Pulling on a schedule would rewrite code
  under a running session; pushing on one would publish unreviewed work.
- **Uncommitted work and unpushed branches do not travel.** Carrying them
  needs a second transport beside git, for work that is either a forgotten
  push or throwaway. Status is the reminder where the work is shared: a main
  checkout, or a branch more than one machine has checked out.
- **A linked worktree belongs to its machine.** Machines never work in the
  same worktree, so a worktree's uncommitted or unpushed work is that
  machine's business; reporting it as attention buries what is shared under
  what is expected.
- **A run costs what it names.** A named status or sync inspects only those
  targets, on every machine at once, so the after-push command and the
  session-start status stay quick for one project. The record each machine
  keeps of the others stays whole, each target stamped with when it was seen.
- **A status over everything counts now only what machines share.** git reads
  every file of a worktree to count its uncommitted paths, and most worktrees
  are one machine's own work, which is information. Those show the last count
  with its time. Whatever can be attention is counted now, and nothing is
  taken as unchanged because a file watcher said so: `fseventsd` stalls and
  misses writes here (`docs/git-performance.md` § Why fsmonitor stays off).
- **One machine reconciles, and it never sleeps.** One machine holds each
  target's lock and each pair's record, so a carry set is never reconciled
  by concurrent runs. It is the mini because the laptop sleeps: with the
  laptop as the hub, the two minis exchanged nothing while it was closed.

`twin`'s own rules and tests are in `~/dev/twin` (`CLAUDE.md`,
`internal/files/files.go`'s header). Its state is `~/.local/state/twin` on
each machine, each pair's records under `peers/<partner>/` there.
