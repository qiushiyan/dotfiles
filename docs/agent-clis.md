# Coding agent CLIs

How the coding-agent CLIs are installed, configured, and kept reproducible across machines without bringing logins or session transcripts into Git. Shared skills and lessons across all CLIs live in `docs/agent-skills.md` (`claude/.claude/skills/`, stowed to `~/.agents/skills/`).

## Config activation boundary

Each CLI handles its settings file differently, so a change activates differently by tool:

- **Claude Code** (primary): per-item Stow symlinks from `claude/.claude/` into `~/.claude/` and seeded into `~/.claude-accounts/<email>/` (`docs/stow-layout.md`). Edits are live immediately; `~/.claude` stays a real directory and `claude/.claude/CLAUDE.md` stays empty.
- **Antigravity CLI (`agy`)** (secondary, growing customizations): rendered by `twin dotfiles apply` from `twin/.config/twin/agy/{shared,<machine>}.json` into `~/.gemini/antigravity-cli/settings.json` — never a symlink, because `agy` rewrites the file on startup (`docs/antigravity-cli.md`).
- **Pi (`pi`)** (ChatGPT and OpenRouter): `pi/.config/pi/fleet.json`, natively discovers `~/.agents/skills/` (`docs/pi.md`).
- **Codex** gets its settings from `twin/.config/twin/codex/` via `twin dotfiles apply`. Stow links the instructions and themes from `codex/`. See `docs/planlab.md` § Changing it for hook review on each account.

Credentials, OAuth tokens, and session histories stay per-machine and outside Git for every CLI.

## Wrapper help

`x`, `x-<name>`, `claude-account`, `cx`, `cx-<name>`, `astra` and `neon` print
their own help for a first `--help`: which CLI they wrap, the switches they
handle, and where to read the vendor's help for the rest. After a subcommand
(`x mcp --help`) it is the vendor's help. `agy` and interactive `codex` go by
the vendor's name, so they always print the vendor's. A new wrapper follows
the same pattern.

## Subdomains

### Claude Code

- **Accounts & launchers:** `docs/claude-accounts.md` — `x*` launchers in `zsh/.config/zsh/claude.zsh` delegate routing and validation to `~/dev/headroom`; engine fixes belong in that repository.
- **Session store & retention:** `docs/claude-sessions-store.md` — one `~/.claude/projects/` store shared across accounts, retention set by a managed file on each machine, search via `obelisk`.
- **Mods:** `docs/claude-mods.md` — in-session hooks with UI (`quota`, `worktree`, `themes`) loaded across every account.
- **Auto-compaction:** `docs/claude-autocompact.md` — window-based threshold and why the `env` block does not reach it, and the hook that has a compacted driver read its documents again.
- **Ctrl+G prompt helpers:** `docs/claude-prompt-completion.md` (slash completion) and `docs/claude-prompt-reference.md` (reply reference).
- **Statusline / Rex chip:** `docs/claude-statusline.md` — the statusline scripts and the Rex pane chip they feed.
- **Bundled skill visibility:** `docs/bundled-skills.md` — which built-in Claude and Codex skills stay hidden; after an upgrade, `/audit-claude-config` checks the whole global configuration against the changelog, the docs and session usage.

### Other CLIs

- **Antigravity CLI (`agy`):** `docs/antigravity-cli.md` — Homebrew cask install, per-machine login, `twin` settings render, folder trust, model/effort traps.
- **Pi (`pi`):** `docs/pi.md` — Homebrew install, OpenRouter/ChatGPT providers, lean extension set; `docs/exa.md` for Exa web search.
- **Codex:** `docs/twin.md` § Codex config and `docs/bundled-skills.md` § Codex controls.
- **Grok Bot** (a chat agent, not a CLI): `docs/grok-bot.md` — reading X and scheduled jobs; `ask-grokbot` reaches it from a shell.

### Codex launchers

Start with `astra`. It pins Astra and lets Headroom choose the least-loaded
account. Add `--long` for more context and choose one effort if needed.
Put the switches in either order before the prompt or Codex subcommand.
Use `astra --help` for a reminder. See [Codex compaction](codex-compaction.md)
for when to use `--long`, the Astra session study and the X survey.

```sh
astra                          # configured effort and model window
astra --long                   # 400k window, compact at 360k
astra --medium                 # Medium effort, default window
astra-medium                   # same as astra --long --medium
astra --persistent             # keep iterating with the default window
astra --long --persistent      # combine both
astra --high resume --last     # explicitly choose High
```

These choices apply to one launch and leave the shared config untouched.
In a running Astra chat, `/persistent` toggles the mode.

Use `!fast` to toggle Fast for this thread (`status`, `on`, `off` also work).
`/fast` saves the shared default. For older embedded sessions, exit and resume
the ID with the same launcher in a fresh shell. Check the tier after resuming.

Window or effort overrides on Codex 0.180.0 select an embedded server without
a control socket. Interactive Astra launches with these overrides use a private
server after Headroom picks the account. Forcing the shared daemon silently
drops the long window. Verify a real turn reports 380k usable tokens (95% of
400k) after changing this path.

Drive and `start-session` default to `astra --long` for Codex. The wrapper
owns the model and window and calls `cx` for Headroom placement. An explicit
`--model` goes directly to `cx`, with that model's own window, so the launch
has only one model setting.
Interactive `codex` also uses `cx`, including for login. Use `cx-<name> login`
to choose the account explicitly. `command codex` and non-interactive
`codex` reach the vendor binary directly.
