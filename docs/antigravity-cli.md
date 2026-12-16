# Antigravity CLI (agy)

Google's Antigravity CLI, `agy`, is how Gemini models are reached here, on the
Google AI Ultra plan. This doc is how it is installed, how its settings stay in
the repository though `agy` rewrites them, and why every folder is trusted.

## Install and sign-in

The `antigravity-cli` cask is in the `Brewfile`'s desk section, so the laptop
and mini2 have it and the office mini does not. Homebrew owns its updates:

```bash
brew upgrade --cask antigravity-cli      # not `agy update`; the cask disables it
```

The `antigravity` cask is the desktop app, a different product; nothing here
needs it.

The sign-in is per machine: run `agy` once at that machine's screen and finish
the browser login. Credentials live in the macOS keychain, never in a carried
or tracked file, and every later run, headless `agy -p` included, reuses them.

Use only `agy` itself with that login. A proxy or third-party tool that reuses
its OAuth token is what Google suspends Antigravity accounts for. headroom
runs `agy -p /usage` for the Antigravity section of `x-acc` and never reads
the sign-in (`~/dev/headroom/DESIGN.md` § A third vendor:
Antigravity). The agent-experiments sandbox blocks the real Keychain.
The runner copies the sign-in to a separate keychain for each rollout
and agy judge call. Only `agy` reads that copy (`~/dev/agent-experiments/README.md` § The agy route).

## Settings: rendered by twin, never a link

`agy` replaces `~/.gemini/antigravity-cli/settings.json` every time it starts:
it rewrites the file in its own format, drops any key left at its default, and
a symlink there becomes a plain file. So the file is rendered by
`twin dotfiles apply` on each machine, the way the Codex config is
(`docs/twin.md` § Codex config):

```text
twin/.config/twin/agy/shared.json      every machine
twin/.config/twin/agy/<machine>.json   laid over it on that machine, key by key
~/.gemini/antigravity-cli/settings.json  twin writes the source's keys; every other key is agy's
```

The source owns only the keys it sets. Everything else stays `agy`'s and is
kept on each render: the folders trusted at a prompt, rules saved from a
permission prompt, the Google Cloud sign-in. A key the source stops setting
is removed from the file, so `agy`'s default returns. `twin`'s
`internal/dotfiles` owns the render (`renderAgy`), and its
`TestDotfilesApplyRendersAgySettings` guards these rules.

Two traps:

- **Set only values that differ from agy's defaults.** `agy` deletes a key
  left at its default, and a missing owned key reads as a local edit. For
  `statusLine`, `agy` drops `"padding": 0` and writes `"type": ""` when
  `"type"` is omitted, so the fixed point is `type`, `command`, and
  `stack_with_default`.
- **Effort is part of the model's name.** `agy` 1.5.10 rejects an `effort`
  key (`--settings: unknown setting "effort"`), so the source sets
  `"model": "Gemini 4 Neon (High)"`, the user's pick over Neon's XHigh;
  `agy models` lists the names. The command line takes model and effort
  apart (`--model gemini-4-neon --effort high`) and never reads the
  settings' effort, so a command that names the model names the effort too.

The tracked `statusLine` runs `~/.local/bin/agy-statusline` stacked beneath
`agy`'s built-in bar (`stack_with_default: true`), reusing Claude Code's theme
palette (`claude/.claude/commands/statusline-palette.sh`) and display path
helper (`claude/.claude/commands/statusline-path.sh`) for workspace path,
branch, context percentage, and git status counts.

A change made inside `agy`, `/model` or `/config` on an owned key, is drift
and stops the next apply:

```text
mac dotfiles: agy drift — ~/.gemini/antigravity-cli/settings.json was edited locally: model
```

```bash
$EDITOR twin/.config/twin/agy/shared.json && twin dotfiles apply   # keep it: move it into the source
twin dotfiles apply --replace-agy-settings                         # or discard it
```

A machine where `agy` has never run has no `~/.gemini/antigravity-cli`, and
nothing renders there until the apply after its first run.

## Full autonomy, as in Claude Code and Codex

The user chose to run `agy` with the autonomy Claude Code and Codex have here
(Codex's `danger-full-access` with `approval_policy = "never"`). Edits
are accepted, shell, web and MCP tools proceed without asking, the agent may
work outside the folder it started in, and nothing waits on a plan review.
`agy`'s own default mode, `auto`, runs commands in the macOS sandbox, and the
source leaves it. No deny rules are set, matching the other two CLIs.

## Every folder is trusted

`agy` asks "Do you trust the contents of this project?" in each folder it
starts in. On 1.5.10 the answer covers that exact folder only: a trusted parent
covers nothing below it, no pattern matches, and neither a setting nor
`--dangerously-skip-permissions` turns the question off. `workspace-trust`
cannot help either, since it records repository roots and `agy` asks again in
every subfolder.

So `agy()` in `zsh/.config/zsh/agy.zsh` passes the launch folder as trusted
through `--settings`. The launcher's working directory and the trusted path
must agree even through a symlink. Otherwise an [attended launch](start-session.md)
can record its first prompt and still wait at the trust dialog.
That flag applies to one session and `agy` never saves
it, so nothing piles up in the settings file. A headless run (`agy -p`)
never asks. Envoy inherits the provider command from the shell to attach
Planlab context to its Neon voices.

## Global rules and what stays out of the repository

Global rules reach `agy` through `~/.gemini/config/AGENTS.md`, stowed from the
`agy/` package (`agy/.gemini/config/AGENTS.md`) and generated by `skill-sync`
from `agents/.agents/rules/` and `scripts/.local/share/dotfiles/rules.yaml`
(`docs/agent-skills.md` § Shared procedures, global rules, and composed skills).
Inside Planlab checkouts the shell wrapper stages the shared context
under `~/.cache/agy-planlab/<digest>/` and attaches it via `--add-dir`
alongside any Envoy rules directory. Keeping it
outside the dotfiles checkout prevents agy from inheriting that project's
instructions. Direct binary launches and commands with their own `--settings`
rely on the pointer in the global rules (`docs/planlab.md`).

Everything else under `~/.gemini` — conversations, history, caches,
`settings.json`, `mcp_config.json`, and `config.json` — stays out of the
repository. Both `~/.gemini` and `~/.gemini/config` are in the Makefile's
`REAL_DIRS`, and `.gitignore` allow-lists only `agy/.gemini/config/AGENTS.md`,
so Stow links only that file and never folds either directory
(`docs/stow-layout.md`). `twin` never carries `~/.gemini` between machines, the
same as `~/.claude` and `~/.codex`. Each machine's obelisk index reads the
transcripts under `~/.gemini/antigravity-cli/brain/`, so the obelisk skill
searches `agy` sessions beside Claude's and Codex's.
