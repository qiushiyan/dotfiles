# Claude statusline and the Rex chip

Read this when changing the Claude statusline, its quota cache, the account
label, or the chip a Rex pane wears in its header.

## Flow

```text
Claude statusline payload ─┬→ context, model, effort, 5-hour, 7-day, cache expiry
headroom quota cache ──────┘→ model-scoped weekly
            ↓
statusline-command.sh: one process per render, sourcing
  statusline-chip.sh     account lane, its label, model weekly, refresher trigger
  statusline-rex.sh      in a Rex pane: the block's chip state, then rex-chip sync
  statusline-path.sh     the compact workspace path (agy-statusline reads it too)
  statusline-palette.sh  the line's colours (docs/theming.md)
            ↓
rex-chip → the pane header's label, and the floating chip (prefix i)

SessionEnd (rex-agent) / a prompt returning (rex.zsh) → rex-chip clear
```

The scripts live in `claude/.claude/commands/`; `rex-chip` is
`rex/.local/bin/rex-chip`.

## Boundaries

The statusline decides values; `rex-chip` owns everything drawn from them in
a Rex pane: the state file's format (its header), the header label, the
floating chip, which fields a narrow pane sheds, and the colour marks. The
statusline writes the block's state only when a value changed and starts
`rex-chip` detached, so the steady state of a render is one builtin read and
a string compare.

The render path has a budget, because it runs about three times a second per
pane while a session streams: builtins only, beyond one `jq` read of
`~/.claude.json`, and it never waits for headroom. Each helper is sourced, not
run.

Outside Rex the line itself carries the account and the prompt cache's
countdown, since nothing else on screen says which account the session burns.
In a Rex pane the header carries both, and the line is the session's work
alone.

Every value that leaves the payload is scrubbed to an inert charset first: it
stays one whitespace-free token for the `read` that splits the payload, and
keeps control bytes out of the chip state line and the header label.

## Quota sources

```text
5-hour, 7-day → Claude statusline payload
model weekly  → headroom limits → ~/.cache/claude-ctx/<lane>.quota
render path   → shell-builtin cache read; never waits for headroom
```

Claude's payload carries the account-wide windows and omits one once it resets,
so those figures need no freshness rule here. It has no model-scoped limit; a
detached refresher (`claude-quota-refresh.sh`) updates that cache once its last
attempt is five minutes old. It stamps the attempt before fetching, so sibling
panes stop re-spawning it at once and an interrupted run only ages out;
headroom's own claim serializes the fetch.

An aged cache value is safe while its usage window is live because usage only
rises. After the window rolls over, stale low usage would promise headroom that
may not exist, so the number disappears. An untrusted zero is never drawn.

## Identity and order

The account is the quota lane, not the process owner. Extra accounts come from
the `CLAUDE_CONFIG_DIR` chosen by headroom; the primary comes from
`~/.claude.json`. Every lane is labeled, the primary included. The line's label
is the email's local part unless two lanes share it, then the full email; a
config directory outside `~/.claude-accounts/` uses its basename. The Rex header
shows the lane's full email, since it has the room and an alias has to be
learned.

Fields are ordered by priority, and context always stays:

```text
account  model:effort  5h 7d  model-weekly  context
highest ←────────────────────→ lowest       always
```

Effort qualifies the model and is drawn as its suffix, so the pair sheds as one
field. The 5-hour and 7-day figures are one group. The model-scoped weekly
ranks last because the scoped model is rarely the one in use: it yields first
whatever its value, and colour is the only alarm it gets. A quota warns from 50%
and alarms from 90%; a quota at its alarm stays however narrow the pane.

## Lifecycle

Cleanup has two owners because exits are incomplete signals:

- Claude's `SessionEnd` runs `rex-agent`, which clears the chip: the header
  gets the block's own label back and the floating chip ends.
- A prompt returning in a pane that still wears a chip (`rex.zsh`) catches a
  session that was killed or suspended. A suspended session that comes back
  publishes again at its next render.

## Verification

`scripts/.local/share/dotfiles/tests/test-rex-chip.sh` drives the working
tree's statusline and `rex-chip` against a stub `rex`, including the compact
path of a linked worktree.
