# Recovery — what protects each kind of state

This repository's files are the live configuration, and the machine holds more
than the repository shows: uncommitted edits, gitignored files, state outside
`~/dotfiles`. Each kind of state has its own protection, and some kinds have
only one. Read this before a destructive change to know what a mistake would
cost, and after a loss to know where each piece comes back from.

## What protects what

- **Committed files:** git and the GitHub remote; a lost checkout is a
  re-clone. An unpushed commit exists only on the machine that made it;
  `twin status` lists those on both machines.
- **Uncommitted edits and gitignored files:** on mini2, the workstation,
  Time Machine: hourly to an encrypted Samsung T7 plugged into it, with Time
  Machine's own local snapshots in between (§ Time Machine on mini2). On the
  laptop and the mini, which have no backup destination, only the daily
  local snapshot, so neither should hold work that exists nowhere else. GitHub
  never sees them. The gitignored files `twin` carries also exist on the
  other machines (§ A carried copy is not a backup).
- **Credentials:** the password manager, never this tree (§ Credentials in
  1Password). `vpn-private/` stays in `.gitignore` and out of `PACKAGES` so
  that a copy restored into the checkout can be neither committed to this
  public repo nor stowed.
- **Rebuildable state:** the tool that writes it — `skill-sync` for synced
  skills, `theme-set` for Ghostty's generated theme, `pnpm install` for
  `node_modules`.
- **Claude session transcripts:** ccclean's mirror on each machine,
  `~/.ccclean/mirror/projects`, copied hourly and never pruned; a transcript
  the store lost is copied back from there (`docs/claude-sessions-store.md`
  § Retention belongs to ccclean). On mini2, Time Machine backs up the mirror
  too.
- **Files an agent session wrote or edited:** as a last resort, agent session
  history. The tool calls carry the written content, which the mirror keeps
  byte-exact and obelisk's index keeps searchable; the obelisk skill queries
  it.

## Credentials in 1Password

The home-VPN handoff is one Document item, `vpn-private`, in the Private vault
of the Planlab 1Password account. `README.md` is the item's document;
`SECRETS.md` and the Clash configs `nexitally-full.yaml` and
`nexitally-whitelist.yaml` are files in its `add more` section.

Agents reach it through the desktop app's CLI integration: the first `op` call
in a session raises a Touch ID prompt on the user's screen, and the
authorization lasts until 10 idle minutes or 12 hours pass. A service account
would skip the prompt, but it cannot reach a Private vault. `OP_ACCOUNT`, set
in `~/.secrets`, picks the account, because the CLI lists it twice and refuses
to guess.

```bash
d=$(mktemp -d); chmod 700 "$d"
op read "op://Private/vpn-private/SECRETS.md" --out-file "$d/SECRETS.md"            # any of the files
op document edit vpn-private "$d/README.md" --vault Private                           # replace README.md
op item edit vpn-private --vault Private "add more.SECRETS\\.md[file]=$d/SECRETS.md"   # replace a section file
rm -rf "$d"
```

The files are credentials: print nothing from them, and remove the directory
once the upload is done. The escaped dot matters — unescaped, `op` splits the
name into a section and a field, and the upload lands as a stray file named
`md` beside the original.

## A carried copy is not a backup

`twin` reconciles the gitignored files its manifest lists across the
machines through the mini, its hub (`docs/twin.md` § Carried files), so each
exists on every machine. That covers losing a machine. It does not cover a bad
change: an edit, a truncation included, reaches the others at the mini's next
hourly run. Only a deletion stays put; the others keep their copies and the path
waits for a resolution, which is where a deleted carried file comes back from
(`twin files resolve <target> <path> --keep <the machine that has it>`).

After damage to a carried file, stop the reconciler on the mini before
restoring, so the damaged copy is not carried over the good one, and resume
it once one machine holds the file whole:

```bash
launchctl bootout gui/$(id -u)/com.qiushi.twin-tick                                        # stop
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.qiushi.twin-tick.plist         # resume
```

A copy that `twin files resolve` replaced or removed is kept under
`~/.local/state/twin/replaced/` on the machine that held it. A bad change
older than that comes back from mini2's Time Machine history, for a file mini2
held.

## Time Machine on mini2

mini2 backs up to a Samsung T7 2 TB on one of its own USB-C ports: an
encrypted APFS volume named `T7 Backup`, the whole drive given to Time
Machine, password in 1Password. `~/Library/Caches` and `~/.cache` are
excluded. Time Machine thins on its own (hourly for a day, daily for a
month, weekly until the drive fills, then the oldest weekly goes), so the
drive never needs pruning. Nothing can be removed from a backup already
taken: each is a read-only APFS snapshot, deletable only whole, so an
exclusion applies from the next backup and the old copies leave as thinning
ages their backups out.

**Whatever a command can rebuild stays off the drive; whatever it cannot is
backed up, gitignored or not.** Dependencies, build output, tool caches and
toolchains carry Time Machine's sticky exclusion, which travels with the
folder. Agent worktrees rebuild all of these all day, and copying them keeps
`backupd` busy through most of each hour, load a Mac shows as heat. Three
places own the list:

- **asimov** (the Brewfile's mini2 section) knows the common dependency
  folders and finds projects through Spotlight.
- **`~/.config/asimov/config`** (`scripts/.config/asimov/config`) names fixed
  folders, such as toolchains and the agent-experiments fixtures and runs.
- **`~/.local/share/dotfiles/asimov/run`** wraps asimov and then scans the
  worktrees, planlab's main checkout and each repo's `.claude/worktrees`
  itself, because Spotlight skips hidden folders. It also holds the build
  output asimov does not know. A new kind of build output goes here.

Build output is matched by name only beside a `package.json`, because planlab
tracks source under `src/generated` and `public/generated`; the suite guards
that. The ccclean mirror and obelisk's index stay backed up: neither can be
rebuilt whole.

**`~/dev/agent-experiments/runs` is the exception:** it cannot be rebuilt, and
it is left out anyway (the User's choice, 2026-12-22). Old results are almost
never read again: 8 of 734 reads by a session came more than a week after the
run was first used. A lost disk loses them; the cases and recipes are in git,
and a finding worth keeping belongs in an `EVIDENCE.md`.

The `com.qiushi.asimov` agent in `launchd-mini2/` runs the wrapper every 30
minutes. The interval trades the run's cost against the chance that the
hourly backup reaches a new worktree's dependencies first; a folder it
reaches first is copied once and skipped from the next backup on. brew's own
`asimov` service runs daily, too slow for worktrees, and stays off.

**Exclusions do nothing for the internal disk.** A local snapshot holds the
whole volume, excluded folders too, so scratch that is written and deleted
within a day keeps its space for up to 24 hours: a day of builds and
experiments can fill the disk while `du` finds nothing. The
`com.qiushi.snapshot-thin` agent answers that every hour through `tmp-sweep`,
which owns the free-space floor and also runs the check in its daily sweep.
It frees only what deleted files hold, never a disk full of live ones.

It deletes only the local snapshots a finished backup supersedes, and keeps the
newer ones, which may be the only copy of a recently deleted file. A stalled
backup therefore does not stop it: in the 18 hours without one on 2026-12-22,
an earlier rule that wanted a recent backup kept everything while free space
fell to 99 GiB. What goes with those snapshots is a file that came and went
between two backups, or in a folder kept off the drive. With the drive
unplugged it keeps them all and logs why; a low disk then needs a person. It
reads the drive's snapshot list because `tmutil latestbackup` needs Full Disk
Access, which a terminal has and a launchd job does not: try any change to it
under launchd. On mac and mini, which have no destination, it does nothing.

The agent puts `~/.local/share/dotfiles/asimov` first on PATH, where a
`tmutil` shim answers asimov's `addexclusion` by writing the exclusion
attribute directly. Through Time Machine's daemon the same call costs about
11 seconds a folder, so a first pass over thousands of worktree folders
would take most of a day; the shim does it in minutes, and `tmutil
isexcluded` reads the result back as `[Excluded]`. asimov run by hand
outside the agent uses the real `tmutil`: correct, only slow.

`tmutil isexcluded` answers for the path it is given, not for what is inside
it. OrbStack marks its disk images (`data/data.img.raw` and `swap.img` in
its group container) excluded, and their folder still reports `[Included]`;
ask about the file before concluding a large file is backed up.

The hourly backups run while the screen is locked, which on mini2 is every
night. A locked run copies everything except the handful of files macOS keeps
unreadable until someone unlocks it; the first unlocked run copies those
first. So the screen lock stays on: what it delays is those files alone.

The drive sits in the office beside mini2: it answers a bad change or a
dead mini2, not a loss of the office. Work there survives that only once it
is pushed.

The laptop and the mini are not backed up to it. Network Time Machine from
home over the tailnet would be slow to seed and fragile, so the laptop stays
free of unique work; the mini's own state is its jobs' records and the
steward host's, kept by their projects (`docs/qiushi-mini.md`).

Attaching it happens at mini2's screen, since the volume's password is asked
there: unlock the volume in Finder, pick it under System Settings → General →
Time Machine → Add Backup Disk, then exclude the caches. The first backup may
wait for the hourly run, and a restart ends one in progress until the next.

```bash
sudo tmutil addexclusion -p ~/Library/Caches ~/.cache
tmutil startbackup --auto                    # back up now rather than on the hour
```

```bash
tmutil destinationinfo                       # the destination, on mini2
tmutil status                                # a backup in progress
tmutil listbackups                           # backups on the drive (needs Full Disk Access)
tmutil isexcluded <path>                     # whether a path is backed up
asimov --dry-run                             # dependency folders asimov would exclude now
tail ~/Library/Logs/asimov.log               # what the scheduled runs excluded
tail ~/Library/Logs/snapshot-thin.log        # free space each hour, and what was deleted or kept
/usr/bin/log show --last 1d --info --predicate 'subsystem == "com.apple.TimeMachine" AND (eventMessage CONTAINS "Successfully completed" OR eventMessage CONTAINS "Backup failed")'   # each run's outcome
```

zsh has a `log` builtin, so the outcome query needs `/usr/bin/log`; a bare
`log show` fails with "too many arguments".

## Local snapshots

`snapshot` takes an APFS snapshot of the whole Data volume — every file on the
machine, not only this repository — in seconds and without sudo; its header
has usage and the restore commands. A snapshot shares the disk it protects, so
it answers a delete, never a lost or dead Mac. Snapshots are taken:

- **Before a destructive operation**, by hand (`snapshot`). A plain run
  replaces the previous plain run's snapshot, so exactly one stands.
- **Daily**, on each machine, from the LaunchAgent `com.qiushi.snapshot` at
  13:00, keeping 7 days, unless Time Machine's destination is attached:
  then Time Machine snapshots hourly itself and the run does nothing. A
  destination whose disk is gone keeps no snapshots on a desktop Mac, so the
  run takes its own. The window matters
  more than the frequency: the files only a snapshot protects change rarely,
  and their loss is noticed late, so a week of dailies beats a day of hourlies.

The daily job is paused by disabling it, because launchd loads every plist in
`~/Library/LaunchAgents` again at login and an unload alone lasts until then:

```bash
launchctl bootout gui/$(id -u)/com.qiushi.snapshot; launchctl disable gui/$(id -u)/com.qiushi.snapshot   # pause
launchctl enable gui/$(id -u)/com.qiushi.snapshot; launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.qiushi.snapshot.plist   # resume
launchctl print-disabled gui/$(id -u) | grep snapshot                                                  # which it is
for d in $(snapshot --list); do tmutil deletelocalsnapshots "$d"; done                                 # delete them all
```

## After a loss

1. Stop the writers: pause the reconciler when a carried file is involved
   (§ A carried copy is not a backup), and run nothing that writes into the
   damaged tree.
2. Committed files: `git restore` in place if `.git` survived, otherwise
   re-clone.
3. Uncommitted and ignored files: on mini2, open Time Machine from the
   menu bar (or Finder in the affected folder) and restore from the newest
   backup before the loss; a dead mini2 is rebuilt from the T7 with Migration
   Assistant. On the laptop and the mini, pick the newest snapshot taken
   before the loss (`snapshot --list`), mount it read-only and copy out.
4. What no snapshot holds: rebuild with the tools above, pull credentials from
   the password manager, and search agent history for files a session wrote.
5. Resume the reconciler once the carried files are whole on one machine.

## Finding when and why

What killed a process, such as a Rex pane's program or a server:

- **launchd's log names who sent a signal** to anything it started (apps,
  launch agents, brew services):

  ```bash
  /usr/bin/log show --style compact --start '<time>' --end '<time>' \
    --predicate 'process == "launchd" AND eventMessage CONTAINS "sent by"'
  ```

  A burst of `exited due to SIGKILL | sent by pkill[<pid>]` across unrelated
  apps in one second is a broad kill; the tool calls in agent transcripts
  at that second name the command. BSD `pkill` takes options only before
  its first pattern, so in `pkill -9 -f <pattern> -P 1` the `-P` and `1` are
  more patterns, and `1` matches nearly every process
  (`claude/.claude/hooks/block-dangerous-git.py` refuses that order in a
  Claude session). Check a kill's arguments with `pgrep -lf` first.
- **When, from everything else:** every transcript that was live at the time
  stops at the same second (file modification time); an `envoy` job's
  `meta.json` records its `terminationRequestedAt` to the millisecond. zsh
  writes a history entry when a command starts, so `~/.zsh_history` shows
  what was typed in that second.
- **A crash or a memory kill** usually leaves a report: a `<process>-*.ips`
  in `~/Library/Logs/DiagnosticReports`, or a `JetsamEvent-*.ips` in
  `/Library/Logs/DiagnosticReports` whose killed process carries a `reason`.
  No report narrows the cause without excluding a crash.
