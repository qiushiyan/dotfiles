# Coding agent CLIs

How the coding-agent CLIs are installed, configured, and kept reproducible across machines without bringing logins or session transcripts into Git. Shared skills and lessons across all CLIs live in `docs/agent-skills.md` (`claude/.claude/skills/`, stowed to `~/.agents/skills/`).

## Config activation boundary

Each CLI handles its settings file differently, so a change activates differently by tool:

- **Claude Code** (primary): per-item Stow symlinks from `claude/.claude/` into `~/.claude/` and seeded into `~/.claude-accounts/<email>/` (`docs/stow-layout.md`). Edits are live immediately; `~/.claude` stays a real directory and `claude/.claude/CLAUDE.md` stays empty.
- **Antigravity CLI (`agy`)** (secondary, growing customizations): rendered by `twin dotfiles apply` from `twin/.config/twin/agy/{shared,<machine>}.json` into `~/.gemini/antigravity-cli/settings.json` — never a symlink, because `agy` rewrites the file on startup (`docs/antigravity-cli.md`).
- **Pi (`pi`)** (ChatGPT and OpenRouter): `pi/.config/pi/fleet.json`, natively discovers `~/.agents/skills/` (`docs/pi.md`).
- **Codex** gets its settings from `twin/.config/twin/codex/` via `twin dotfiles apply`. Stow links the instructions and themes from `codex/`. See `docs/planlab.md` § Changing it for hook review on each account.

Credentials, OAuth tokens, and session histories stay per-machine and outside Git for every CLI.

## Subdomains

### Claude Code

- **Accounts & launchers:** `docs/claude-accounts.md` — `x*` launchers in `zsh/.config/zsh/claude.zsh` delegate routing and validation to `~/dev/headroom`; engine fixes belong in that repository.
- **Session store & retention:** `docs/claude-sessions-store.md` — one `~/.claude/projects/` store shared across accounts, retention via `ccclean`, search via `obelisk`.
- **Mods:** `docs/claude-mods.md` — in-session hooks with UI (`quota`, `worktree`, `themes`) loaded across every account.
- **Auto-compaction:** `docs/claude-autocompact.md` — window-based threshold and why the `env` block does not reach it.
- **Ctrl+G prompt helpers:** `docs/claude-prompt-completion.md` (slash completion) and `docs/claude-prompt-reference.md` (reply reference).
- **Statusline / Rex chip:** `docs/claude-statusline.md` — the statusline scripts and the Rex pane chip they feed.
- **Bundled skill visibility:** `docs/bundled-skills.md` — which built-in Claude and Codex skills stay hidden; after an upgrade, `/audit-claude-config` checks the whole global configuration against the changelog, the docs and session usage.

### Other CLIs

- **Antigravity CLI (`agy`):** `docs/antigravity-cli.md` — Homebrew cask install, per-machine login, `twin` settings render, folder trust, model/effort traps.
- **Pi (`pi`):** `docs/pi.md` — Homebrew install, OpenRouter/ChatGPT providers, lean extension set; `docs/exa.md` for Exa web search.
- **Codex:** `docs/twin.md` § Codex config and `docs/bundled-skills.md` § Codex controls.
- **Grok Bot** (a chat agent, not a CLI): `docs/grok-bot.md` — reading X and scheduled jobs; `ask-grokbot` reaches it from a shell.

### Codex launchers

In interactive zsh, `codex` uses `cx` so the usual command gets Headroom's
least-loaded account. Keep the defaults for ordinary builds. Choose a larger
window to keep a big comparison together, or Persistent mode to give Astra
more attempts at a task it can verify on its own.

| Launch | Context window / compaction | Reasoning |
|---|---|---|
| `cx` | Model defaults | Configured effort |
| `cx-long` or `codex-long` | 400k / 360k | Configured effort |
| `cx --persistent` | Model defaults | Persistent |
| `cx-long --persistent` | 400k / 360k | Persistent |

Put `--long`, `--persistent` or `--no-persistent` (High) before Codex's own
arguments, including `resume`. These switches also work with a named account.
They leave the shared config untouched. In a running Astra chat,
`/persistent` toggles the mode. To pin Astra even if the configured model
changes, use `astra` or `astra-medium` for medium effort.

Headroom also picks the account for `codex login`. Use `cx-<name> login` to
choose the account explicitly. `command codex` bypasses Headroom, as does
`codex` in non-interactive shells. Scripts can opt in with `cx`.
