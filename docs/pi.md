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

## Providers and credentials

- **OpenRouter (primary):** authenticates from `OPENROUTER_API_KEY` exported by
  untracked `~/.secrets.shared` (`pi auth check --provider openrouter`).
  Refresh available model slugs with `pi update --models`, and switch or pin
  favorites with `/pick` and `/fav` (`~/.pi/agent/model-picker-state.json`).
- **ChatGPT (`openai-codex`):** signed in via OAuth in `~/.pi/agent/auth.json`
  (`pi auth login openai-codex`), kept available alongside OpenRouter so Pi can
  run without spending API credits.
- **Radius (`radius.earendil.com`):** Earendil's own gateway can be added
  anytime with `pi auth login radius` if evaluated later.
- **Exa (web search/fetch):** authenticates from `EXA_API_KEY` exported by
  untracked `~/.secrets.shared`; keep the key out of
  `~/.pi/agent/web-search.json` so `twin` carries it across machines.

## Skills and extensions

Pi natively discovers `~/.agents/skills/`, which `claude/` stows. Do not create
duplicate symlinks under `~/.pi/agent/skills/`.

Packages are managed in `~/.pi/agent/settings.json` (`pi list` prints the
configured set; `pi config` toggles resources). The setup stays intentionally
small so Pi's lean core loop remains visible:

- `git:github.com/johnlindquist/pi-emphasis` — terminal reply emphasis pills
  and headings.
- `npm:pi-model-pick` — `/pick` and `/fav` favorites/recents picker over
  OpenRouter's catalog.
- `npm:pi-credits` — live provider credit/rate-limit status bar (kept
  standalone rather than switching to its bundled successor `pi-spark`, which
  overhauls the full TUI).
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

`~/.pi` holds live credentials (`auth.json`), `settings.json`,
`web-search.json`, sessions, caches, installed packages, and the generated
`themes/terminal.json`. Nothing is stowed
into it, which is why it is not in the Makefile's `REAL_DIRS`, and `twin` does
not carry it between machines — the same boundary as `~/.gemini`'s runtime state
(`docs/antigravity-cli.md` § Global rules and what stays out of the repository). Any future
package that links a file under `~/.pi/agent/` must add `~/.pi` and
`~/.pi/agent` to `REAL_DIRS` first (`docs/stow-layout.md`).
