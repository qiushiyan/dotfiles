# Pi coding agent (pi)

Pi (`pi-coding-agent`) is used here to experiment with models outside the
Claude, GPT/Codex, and Antigravity subscriptions — primarily newly released
models via OpenRouter (DeepSeek, Qwen, Kimi, GLM, MiniMax) — and to dogfood
Pi's minimal, extension-first harness design. Dedicated CLIs (`claude`,
`codex`, `agy`) and headless routing still own those subscription
families.

## Install and updates

`pi-coding-agent` is in `Brewfile`'s shared CLI section, so every machine gets
it. Homebrew owns its updates:

```bash
brew upgrade pi-coding-agent
```

Keep no global npm copy of `@earendil-works/pi-coding-agent` or
`@mariozechner/pi-coding-agent` under nvm; an nvm bin directory ahead on `PATH`
shadows `/opt/homebrew/bin/pi`.

## Fleet configuration

Edit `pi/.config/pi/fleet.json` in dotfiles, then commit and push. On each
other Mac run `twin repos pull dotfiles`, then `twin dotfiles apply` as a
separate command: a successful pull can exit nonzero for activation behind.
`make restow` runs `pi-setup` when Pi is installed. After a first Homebrew
install, run `pi-setup` directly, check `pi list`, then `/reload` open sessions.
The first setup needs network access for missing packages.

Git owns the listed top-level preferences, including the package list, filters,
default model, web routing and favorites. Pi writes to the same JSON files,
so setup merges those preferences instead of symlinking the files. A local
`/fav`, default change or package edit lasts only until the next apply unless
copied into `fleet.json`. Recents, changelog state and unlisted keys stay local.

The fleet enables built-in Codemode alongside direct tool calls. For a
session without it, run `pi --tools -codemode`. A plain `--tools` list
replaces the fleet selection, so wrappers that use one must include
`codemode` explicitly to keep it.

## Providers and credentials

- **OpenRouter (primary):** authenticates from `OPENROUTER_API_KEY` exported by
  untracked `~/.secrets.shared` (`pi auth check --provider openrouter`).
  Refresh available model slugs with `pi update --models`, and switch or pin
  favorites with `/pick` and `/fav` (`~/.pi/agent/model-picker-state.json`).
- **ChatGPT (`openai-codex`, fleet default):** sign in separately on each
  machine with `pi auth login openai-codex` (add `--no-browser` over SSH).
  Check `pi auth check --provider openai-codex`, then restart Pi and verify
  the active model before prompting. Without sign-in Pi can silently select
  another provider. Never copy OAuth tokens.
- **Radius (`radius.earendil.com`):** Earendil's own gateway can be added
  anytime with `pi auth login radius` if evaluated later.
- **Exa (web search/fetch):** authenticates from `EXA_API_KEY` exported by
  untracked `~/.secrets.shared`; keep the key out of
  `~/.pi/agent/web-search.json` so `twin` carries it across machines.

## Codex models in Pi: context and compaction

`openai-codex` gives Pi access to the model, not the Codex CLI session
manager. Pi uses its own model catalog and compaction settings. Neither
`~/.codex/config.toml` nor `astra --long` changes a Pi session.

For GPT-6.3 Astra, Pi 1.10.0 and Codex CLI 0.179.0 both listed 272,000
context tokens. [Codex](https://github.com/openai/codex/blob/rust-v0.179.0/codex-rs/protocol/src/openai_models.rs#L618-L628)
set the automatic threshold at 90% (244,800). Pi triggered above 255,616
(window minus 16,384 reserved). Recheck the active provider/model and the
installed Pi compaction guide before tuning: matching windows don't
imply matching thresholds or summaries.

Keep Pi's defaults unless Pi sessions show a problem. The 32-session Astra
review (mini2, `~/Downloads/codex-session-analysis-2026-12-20.md`) found
no clear case for a larger everyday window **in Codex CLI**. Its timing
and continuity findings don't measure Pi. Rereading the settled spec after
compaction helped preserve decisions; keep that practice in either harness.

If a Pi session drops a constraint, compare the original instruction,
Pi's saved summary and the first actions after compaction. If recent
instructions were summarized away, investigate `compaction.keepRecentTokens`
(Pi targets 20,000 verbatim tokens) before enlarging the window. Keeping
more recent text won't rescue an older decision missing from the summary.
If frequency is the problem, measure intervals between compactions instead;
the token reserve controls when they start, not what survives.

## Skills and extensions

Pi natively discovers `~/.agents/skills/`, which `claude/` stows. Do not create
duplicate symlinks under `~/.pi/agent/skills/`. Pi does not discover
`~/.agents/rules/`. `pi-setup` links `~/.pi/agent/AGENTS.md` to the generated
interactive rules and stops rather than replacing local instructions. Edit
rules at their source and run `skill-sync` (`docs/agent-skills.md`).

The setup stays intentionally small so Pi's lean core loop remains visible:

- `git:github.com/johnlindquist/pi-emphasis` — terminal reply emphasis pills
  and headings.
- `npm:pi-compact-activity` — folds consecutive tool calls and thinking into
  clickable summaries. `Ctrl+O` toggles tool detail; check the summary for
  failures hidden in the fold. `zsh/.zshenv` sets the live window and keeps
  user prompts intact. Start Pi from a fresh shell after changing those
  defaults; `/reload` cannot refresh the parent environment. The package
  patches Pi's transcript internals, so check folding and expansion after
  upgrading Pi before changing the pin.
- `npm:pi-vim-editor` — prompts start in Insert. Press `Esc` for Normal,
  `dd` to delete a line, `v` or `V` to select characters or lines, and `i`
  to resume typing. Yanks copy to the system clipboard; deletes leave it
  alone. To interrupt a running agent from Insert, press `Esc` twice
  (dismiss autocomplete first if open).
- `npm:pi-model-pick` — `/pick` and `/fav` favorites/recents picker over
  OpenRouter's catalog.
- `npm:pi-credits` — live provider credit/rate-limit status bar (kept
  standalone rather than switching to its bundled successor `pi-spark`, which
  overhauls the full TUI). The retired standalone version is pinned because
  `credits.patch` adapts its credential lookup and labels the actual usage
  windows, including weekly-only plans. Run `pi-setup` after reinstalling it.
- `npm:pi-checkpoints` — Git-backed file rewind synced with `/tree` and `/fork`
  for A/B testing models on identical working-tree state (chosen over
  `pi-rewind`, which targets pre-1.0 `@mariozechner/pi-coding-agent`).
- `npm:mitsupi` (filtered) — only `extensions/btw.ts` (`/btw`) and
  `extensions/review.ts` (`/review`). Its `skills/native-web-search` stays
  excluded: `search.mjs` targets pre-1.0 `@mariozechner/pi-ai` and supports
  only `openai-codex` and `anthropic`.
- `npm:pi-web-access` — Exa-backed web search and content extraction (chosen
  over `pi-exa-search-api` for its broader fetch, GitHub-cloning, and PDF
  toolkit). Its `auto` mode routes `openai-codex` sessions to Codex search and
  omits Exa from content fetching, so `~/.pi/agent/web-search.json` pins Exa
  as the search provider and opts Exa into remote fetch routing ahead of HTTP.

**Package-filter trap:** to narrow a bundle in `settings.json`, list plain
relative paths under `"extensions"` and set `"skills": []`, `"prompts": []`,
`"themes": []`. Prefixing entries with `+` appends to the package manifest
instead of restricting it, loading the rest of the bundle's extensions.

## Terminal theme

Pi follows `~/.config/terminal-theme` through `scripts/.local/bin/pi-theme`
(`docs/theming.md` § Pi): `theme-set` regenerates
`~/.pi/agent/themes/terminal.json` from the active Ghostty palette and keeps
`settings.json` on `"theme": "terminal"`, which Pi hot-reloads live.

## What stays out of the repository

Stow targets `~/.config/pi`, never `~/.pi`. The rendered files, OAuth,
sessions, caches, installed packages and generated theme stay under `~/.pi`
on each machine, outside both Git and `twin` file sync.
