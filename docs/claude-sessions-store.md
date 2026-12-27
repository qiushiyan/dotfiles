# The shared session store

Where Claude Code transcripts live, which directory a session resumes in, why
every account shares one copy, who is allowed to delete them, and what keeps
them when the store loses them. Satellite of `docs/claude-accounts.md` — read that
first for the account model this rests on.

## One store, many accounts

Transcripts are keyed by project cwd and carry no credentials, so they belong to
the **machine**, not the account:

```
~/.claude/projects/                    the canonical store — a real directory
~/.claude-accounts/<email>/projects → ~/.claude/projects
```

Every account's `projects` is a symlink to the primary's, so the resume picker
in any account lists every session and resuming appends to the one canonical
file. Accounts stay auth/quota lanes; they are never history silos.

`headroom launch` re-verifies the link **by inode** on every launch and refuses
to start over a broken topology — a real directory there would fork history
silently, and silently is the whole problem. `headroom check` reports the same
verification per account as its `topology[...]` lines.

**What stays account-local:** per-session extras (`file-history/`, todos,
`session-env/`). Resuming under a different account keeps the conversation but
not its `/rewind` checkpoints.

## Which directory a session resumes in

A transcript lives under one directory's project folder: where the session
started, or where `/cd` last moved it, e.g.
`~/.claude/projects/-Users-qiushi-dotfiles/<id>.jsonl`. The folder decides
which lists show the session; the directory a resume starts from decides where
it goes on working. Claude Code resumes `--resume <id>` from any directory,
for a session whose own directory is gone too: it runs where it was launched
and appends to the file where it lies (verified on 2.1.332).

- **`x --resume` and `/resume`** list the folder of the directory they start
  in, with those of its repository's worktrees that still exist, so a session
  filed under a worktree drops out of both once the worktree is removed.
  Ctrl+A in `/resume` lists every folder, but picking a session from another
  directory only copies a `cd … && claude --resume <id>` command.
- **`x-sessions`** (or `x-resume`) lists every folder and resumes the pick
  from the checkout it last ran in, or from the main checkout of a removed
  gwt worktree; `scripts/.local/bin/claude-sessions`' header owns that rule.
  The list lives here rather than in headroom because `headroom launch --
  --resume <id>` already places a named session on its owner, so the list
  needs nothing of headroom's, and headroom's retired picker refused a
  session whose directory was gone, the case this list is for. A row that
  needs headroom's knowledge, or a Claude Code that stops resuming an id from
  any directory, reopens that.

Which folder holds a session changes only when the transcript moves:

- **`/cd <dir>`** moves the file into `<dir>`'s project folder and records
  the move, so `x --resume` from `<dir>` lists it. Claude Code refuses it
  under `claude -p`, and the model cannot type it.
- **A shell `cd`** moves Bash and relative paths for the live session only.
  The transcript stays under the folder it was launched from, on the main
  checkout while its conversation says it is in a worktree.

The worktree mod runs `/cd` for this reason, when the turn that made the
worktree ends (`docs/claude-mods.md` § worktree). Worktrees of a trusted repo
move without a trust prompt; any other directory asks the user first.

## Retention is set machine-wide

Claude Code deletes transcripts older than `cleanupPeriodDays`, 30 days unless
a setting says otherwise, in a sweep soon after a session starts. Two files
set it to 36500, which never fires:

- **`/Library/Application Support/ClaudeCode/managed-settings.json`**, on each
  machine, is the one that protects the history. Claude Code applies a managed
  value even when the settings files below it cannot be read.
- **The shared `settings.json`** agrees with it, and is not enough alone.
  Every account reaches it through a symlink, and a session that finds the
  link broken for a moment drops the user settings for the rest of its life
  and sweeps the shared store at 30 days (Claude Code issue 116529, open;
  reproduced on 2.1.358, where the managed file stops it). The laptop lost 961
  sessions to a 30-day sweep with the setting at 365.

The managed file needs the machine's password, so `twin dotfiles apply` never
writes it and an agent hands this step to you. A new machine needs it before
its first transcripts turn 30 days old:

```bash
d="/Library/Application Support/ClaudeCode"
sudo mkdir -p "$d" && echo '{"cleanupPeriodDays": 36500}' | sudo tee "$d/managed-settings.json" && sudo chmod 644 "$d/managed-settings.json"
```

A policy pushed from an account's claude.ai admin console outranks the file
and makes Claude Code ignore it. `/status` names the source in use on its
`Setting sources` line.

`headroom check` guards the shared file: its `settings:` line fails unless
every account sharing the store, the primary included, reads one
`settings.json`, and its `retention:` line prints the period and fails when
accounts disagree or leave it unset. It does not read the managed file.

**Nothing copies the store aside.** On mini2 Time Machine backs it up; on the
laptop and the mini a transcript deleted some other way comes back only from
a daily local snapshot, kept 7 days, and after that only as obelisk's rows.

## obelisk is a search index, never an archive

obelisk (session-history search) indexes `~/.claude/projects` and therefore sees
every account's sessions.

**Index incrementally; never `obelisk --build`.** A force rebuild keeps only
sessions whose files are still on disk. The index also holds sessions that
have left the store, and for those the index row is the last record in existence. It is a lossy one: obelisk truncates
every message at 10,000 characters (`TEXT_LIMIT` in its `parsing.js`) and
keeps `toolUseResult` only for its `filePath`.

**Each machine indexes its own store, and the skill asks both.** The laptop's
index holds the laptop's sessions and the mini's holds the mini's. The obelisk
skill's `scripts/obq` runs one query on both over ssh and labels the answer
by machine; a machine it cannot reach is a warning, and the answer
covers the one that answered. Transcripts and index rows stay
where they were written. Carrying them would need a transport for what `twin` refuses to
carry (`~/.claude`, `~/.codex`), would be stale between runs, and would leave
the laptop's whole history at rest on the mini, which is not a trust boundary
(`docs/qiushi-mini.md` § Reaching the laptop). A session moved with
`claude-tomini` is in both indexes under one id, and the skill reads the two
copies as one conversation.

## Repairing the topology

Seeding creates the link (`headroom accounts add`, which `claude-account-add`
runs), and every launch re-checks it. A launcher that refuses with a topology
error, or a failing `topology[...]` line in `headroom check`, means that
account's `projects` became a real directory again or a wrong link; the error
names the end state required. The repair is manual, with no Claude session
running, and it never discards a transcript:

1. Copy every file under `<dir>/projects/` into the same relative path under
   `~/.claude/projects/` (same-named folders merge), skipping
   `sessions-index.json`, which Claude Code regenerates.
2. A path both trees hold is a collision. Byte-identical files (`cmp`) are
   one file: keep the canonical copy. Different contents are two histories
   of the same session, and neither modification time nor size shows that
   one contains the other. Stop there and reconcile them by hand before
   linking, keeping both originals until that is done.
3. Once every collision is identical, keep the original tree as a backup and
   link: `mv <dir>/projects <dir>/projects.pre-share.$(date +%Y%m%d-%H%M%S)
   && ln -s ~/.claude/projects <dir>/projects`. Delete the backup only after
   `headroom check` passes and Claude Code's resume picker shows the folded-in
   sessions.

headroom's `headroom-setup` skill and the refusal message carry the same
collision rule.

## Where it is tested

headroom owns and tests the topology, retention and launch environment
(`~/dev/headroom`, `internal/accounts` and `internal/check`).
`zsh/.config/zsh/tests/account-launchers.test.zsh` covers what `claude.zsh`'s
launchers add on top. The session list and where a pick resumes are `zsh/.config/zsh/tests/x-sessions.test.zsh` and
`scripts/.local/share/dotfiles/tests/test_claude_sessions.py`.
