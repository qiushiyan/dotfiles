# Multiple Claude Code accounts

How several Claude subscriptions live on one laptop with simultaneous logins —
switching by launcher instead of `/login` juggling — and where each piece
lives.

## TL;DR

```text
x                 → launch on the least-loaded account
x-<name>          → one launch on a named account
x-accounts / x-acc → the compact board: every account's quota; records nothing
x --resume <id>   → continue a session on the account that last drove it
x-sessions        → every session on this machine, newest first; Enter resumes it (x-resume)
x-check           → verify routing after a Claude Code update
headroom login    → renew the logins that end within a week, one click each
```

Every launcher delegates routing and validation to `headroom launch`; wrappers
never set `CLAUDE_CONFIG_DIR` themselves. Accounts are auth/quota lanes.
Sessions are machine-global and remain visible from every lane.

Account lifecycle commands and failure recovery live under **Use patterns**.

## The engine: headroom

**`~/dev/headroom`**, a Go CLI installed to `~/.local/bin/headroom` by its
`make install`, owns the account board, launch routing, session ownership and
`headroom check`; the `x*` launchers in `zsh/.config/zsh/claude.zsh` are thin
wrappers, and that file's header says why nothing that can misroute lives in
them. A misbehaving wrapper is almost always an engine fix: its mental model,
vendor contracts and verification live in `~/dev/headroom/DESIGN.md`.

## Model — the filesystem is the registry

There is no account list anywhere. The dirs are the registry:

```
~/.claude                     primary account (Claude Code's default dir)
  projects/                   the canonical session store — all accounts share it
~/.claude-accounts/
  <email>/                    one dir per extra subscription
    settings.json, skills, …    symlinks → claude/.claude   (config: shared)
    projects                    symlink → ~/.claude/projects (sessions: shared)
    .claude.json, history, …    real files                  (login: per-account)
  state.json                  headroom's own file: request ledger, fetched
                              usage answers, explicit session re-homes
  .order                      board display order (optional, one email
                              per line; unlisted accounts follow A–Z)
```

Everything derives from that tree:

- **Isolation.** Claude Code honors `CLAUDE_CONFIG_DIR`, and — the load-bearing
  fact — keys its macOS Keychain credentials *per config dir*, so every dir is
  an independent login and `/login` in one session can never clobber another.
  The service-name derivation: `~/dev/headroom/DESIGN.md` § The system
  observed: the filesystem is the registry.
- **Sharing.** Account dirs are seeded with symlinks into the repo's
  `claude/.claude`, so all accounts run identical settings/skills/hooks and a
  config edit lands everywhere. Mods ride the same link: the shared
  `settings.json` names their folders (`docs/claude-mods.md`). Only login state (`.claude.json`, the Keychain
  item) and prompt history are per-account.
- **Sessions** belong to the machine, not the account:
  `docs/claude-sessions-store.md` § One store, many accounts.
- **Launchers** are generated from the dirs at shell init: `x-<email>` always,
  and a short `x-<local-part>` only when it is unambiguous. Since
  `~/.claude` is logged in to a different account on each machine, the
  machine's host file names the primary by its login's email
  (`_claude_primary`), and it answers to the local part too unless an extra
  holds it; Codex's primary is `CODEX_PRIMARY_NAME` in `codex.zsh`. The naming rules are `claude.zsh`'s header; headroom
  revalidates every name, so a stale or ambiguous one fails by name instead
  of routing anywhere.

## Use patterns

- **Daily** use `x`. For Fable use `x-fable`. The managed Claude launchers
  read `--model fable` from [`models.toml`](model-selection.md), so a desk
  launch, a Drive launch and an account switch run the same release.
- **Effort per workspace**: list the dir in `CLAUDE_X_EFFORT` in `claude.zsh`;
  a launch inside it adds `--effort <level>` for that session only, over
  `settings.json`'s default. `x-medium` (`x --effort medium`) runs one session
  at medium effort anywhere, listed dirs included. Precedence is in the comment
  above the table.
- **Fast mode for one session**: `x --fast` (any launcher that starts a
  session) runs that session in fast mode, billed to
  usage credits, and saves nothing. Every session starts with fast mode off
  because the shared `settings.json` sets `fastModePerSessionOptIn`; without
  it, `/fast` saves `fastMode` into that tracked file, which turns fast mode
  on for every later session on every account and leaves a diff in this
  repo. With it, a mid-session `/fast` stays in its session. How the flag
  reaches Claude Code, and why it refuses beside `--settings`: the comment
  above `_claude_launch_args` in `claude.zsh`.
- **Personal Planlab instructions** reach Claude through the `x` launchers.
  For launch coverage and Codex hook review, see `docs/planlab.md`.
- **Which lane is a running session on, and how much is left in it?** Its
  Rex pane header shows the lane's email, then the model and the lane's
  5-hour and 7-day usage (`yan@planlab.ai · 💠 opus-5-6[1m]:xhigh · 5h 23% ·
  7d 41% · …`); outside Rex the statusline carries the account. `x-acc` is
  the complete board. The chip's rendering and quota sources:
  `docs/claude-statusline.md`.
- **Where sessions go**: bare `x` places each session on the least-loaded
  account; `x-<name>` starts one session on that account. Nothing records a
  default: the board (`x-acc`) shows quota and the account `x` would take
  next, and no key on it changes where `x` goes.
- **Resume an old conversation**: `x-sessions` (or `x-resume`) lists every
  interactive session on this machine, newest first, and resumes the one
  picked in the checkout it last ran in, so a session whose worktree is gone
  is still found. `x --resume <id>` resumes a known id from any directory,
  `x -c` the newest session filed under this one, and `/resume` inside a
  session lists this directory's (`docs/claude-sessions-store.md` § Which
  directory a session resumes in). A session named by id goes back to the
  account that last drove it, so it keeps its account (and its `/rewind`
  checkpoints), unless that account is near a limit or gone: then headroom
  places it on the least-loaded other account and *re-homes it* there
  (recorded in headroom's `state.json`). `x-<name> --resume <id>` continues
  it on the account named, which drives it from then on. Claude Code
  2.1.339 began asking before a conversation continues on another account,
  and offers to continue in a copy, under a new id headroom does not track;
  `CLAUDE_CODE_DISABLE_ACCOUNT_DIALOG=1` in the shared settings' `env` turns
  that question off, since every account shares the session store on
  purpose. `x -c` and a bare `x --resume` name no session headroom can see,
  so they are placed like any bare launch.
- **Reorder the board**: edit `~/.claude-accounts/.order`. The primary is
  always first; a new account needs no entry (it appends alphabetically
  until promoted).
- **Prompted (no bypass) session**: `claude-account <name|email>` (alias
  `x-account`), one session on that account like `x-<name>`.
- **New subscription**: `claude-account-add <email>` ≡ `headroom accounts
  add --share-config=~/dotfiles/claude/.claude <email>` plus launcher
  regeneration; the engine seeds and verifies the dir, and `/login` on its
  first launch binds the account.
- **Retired subscription**: `claude-account-remove <email>` (alias
  `x-account-remove`) ≡ `headroom accounts remove <email>` plus dropping the
  generated launchers. The engine refuses while the account has a live (or
  unverifiable) session, asks for confirmation (`--yes` off a terminal), then
  deletes the account's Keychain item, its dir and its `.order` line
  (`~/dev/headroom/DESIGN.md` § The account lifecycle). Transcripts survive —
  they are machine-global — and a session whose owner is gone is placed like
  a new one at its next `x --resume`.
- **A `<name>.lock` "account" appears**: vendor lock debris a crashed Claude
  Code strands in the accounts root, not an account. Discovery skips it,
  `headroom check` names it, and `claude-account-remove <name>.lock` (or a
  plain `rm -rf` with no claude running) deletes it.
- **Stale token** on a rarely-used account: the board says so — run that
  account's `x-<name>` once. Claude Code alone refreshes tokens.
- **Logins ending**: a login lasts about a month from the day it was made,
  however much the account is used, and each machine holds its own login
  per account. `headroom login` renews every one that ends within a week,
  `headroom login --all` every account so they end together, and
  `headroom login <name>` one the vendor refused early (`Login expired ·
  Please run /login` while the board still showed it healthy). Each
  approval page opens in the Chrome profile named after the account's local
  part, so the click is Authorize and nothing else; a `✗ … logged in as`
  line means the wrong profile approved. For another machine, run
  `remote-logins <host>` here, on the laptop: it signs that machine's due
  accounts in (named ones, `codex:<name>`, or `--all`), each page opened in
  this laptop's matching Chrome profile, and you paste back each code. A
  machine whose logins live in its Keychain (made at its screen) gets one
  `ssh -t` command instead, which unlocks the Keychain first. The
  mechanism: `~/dev/headroom/DESIGN.md` § Renewing logins.
- **After a Claude Code update**, or when the board misbehaves:
  `x-check` (`headroom check`) — a FAIL line names which reverse-engineered
  assumption broke. It also covers the session-sharing machinery: a
  `topology[...]` line per account, and one `settings:` and one
  `retention:` line (`docs/claude-sessions-store.md` § Retention is set
  machine-wide).
- **Launcher refuses with a topology error**: that account's `projects`
  became a real directory again, or a wrong link. The error names the end
  state; the manual repair is in `docs/claude-sessions-store.md` § Repairing
  the topology.
- **An MCP server asks for its login again on each account**: Claude Code
  stores an MCP server's OAuth login in the account's Keychain item, beside
  the Claude login, so it is per-account like the login itself. A server
  every account should reach authenticates with a static key instead: the
  project's `.mcp.json` declares it with `"Authorization": "Bearer ${NAME}"`,
  and `~/.secrets` sets `NAME`, which reaches a session only in a checkout that
  the table in `zsh/.config/zsh/secrets.zsh` gives it to. When a plugin ships a server at the same
  URL, the declared one replaces it and the plugin's skills and hooks keep
  working. Two traps: a set `Authorization` header disables OAuth for that
  server, so an unset variable is a failed connection; and a `headersHelper`
  cannot read the key from the environment, because Claude Code strips
  credential-named variables from the helper's process. iTELL's PostHog
  server (`POSTHOG_MCP_API_KEY`) is the instance.
- **A folder asks to be trusted**: it is outside `~/dev`, `~/dotfiles`,
  `~/wiki`, `~/courses` and `~/Downloads`, or the session was started without a launcher in a clone newer
  than the last launch. The Claude Code and Codex shell launchers that
  route sessions through Headroom first run
  `workspace-trust`, which records those roots and the repositories it finds
  under them as trusted in each account's `.claude.json` and in Codex's
  `config.toml`, unless a clean run is remembered for the directory it is
  launched from (for a day, and until the account directories change); Claude Code keeps trust per account, so without it each
  repository asks once on each. It also trusts the Planlab overlay's cache in
  each Claude account: Claude Code asks about a folder a launch adds with
  `--add-dir` at every launch until something above it is trusted. The
  remembered run hides a change to these rules for up to a day; run
  `workspace-trust` once after pulling one. Trust given at a prompt elsewhere lasts until
  `workspace-trust --prune`, the cleanup that also drops entries for
  directories that are gone (`-n` previews it). The roots, the search depth
  and each vendor's rule are in the script's header
  (`scripts/.local/bin/workspace-trust`).
- **Logged into the wrong account in a dir**: the dashboard's red
  `(dir says …!)` warning catches it. Cleanest fix: `headroom login <name>`,
  or `/login` again in that
  dir's session with the right account.

## Invariants

- Account dirs are runtime state — never in this repo. The symlinks inside
  them point *into* the repo.
- Workspace trust belongs to `workspace-trust` and the launchers that run
  it, not to headroom, which stays read-only against the vendors' state. A
  wrapper only invokes the script — resolved from PATH at each launch, as
  headroom is — and launches whatever it returns.
- If the Claude overlay fails, the launcher passes the original arguments
  to headroom and the session gets the full team guide.
- Clone or unpack unfamiliar code outside the trust roots, which since
  2026-12-26 include `~/Downloads`; `/tmp` still asks. Claude can run a project's
  hooks on first launch and the `x*` launchers bypass permissions. Codex
  reviews hook definitions separately from workspace trust.
- The primary stays in `~/.claude`. Relocating it would orphan its history
  and its default-named Keychain item for no benefit.
- `~/.claude/projects` is a real directory — never itself a link — and every
  account dir's `projects` is a symlink to it. Everything that rests on that
  (retention, obelisk's index, the repair runbook, where it is tested):
  `docs/claude-sessions-store.md`.
- Launch routing belongs to headroom, verification included: wrappers
  delegate to `headroom launch`, which validates the account and the
  shared-sessions topology itself — wrappers never set
  `CLAUDE_CONFIG_DIR`, never launch bare `claude`, and never parse
  anything headroom prints. When headroom is missing or
  refuses, they stop loudly rather than falling back; the unmanaged escape
  hatch is `env -u CLAUDE_CONFIG_DIR claude` (or the variable set by hand).
- `CLAUDE_ACCOUNTS_ROOT` matches headroom's default accounts root, and
  `claude.zsh` pins headroom's primary name to `CLAUDE_PRIMARY_NAME` through
  `HEADROOM_PRIMARY_NAME`, so both sides answer to the one name the host file
  gives, even while the primary is logged out. headroom's records name an
  account by its dir, the primary as `.primary`, never by its name, so
  renaming the primary is the host-file edit alone. The other `HEADROOM_*`
  overrides re-point headroom only (its test harnesses; on the mini, the
  steward reaching this home's headless tokens through `HEADROOM_HOME`);
  under one, wrapper degradations are loud or absent, never a silent
  misroute, because headroom revalidates every name a wrapper passes.
- Bypass-everything, if ever wanted, belongs in `settings.json`
  (`"permissions": { "defaultMode": "bypassPermissions" }`), not in wrappers
  around `claude`. Hooks and `permissions.deny` rules still apply in bypass
  mode.
