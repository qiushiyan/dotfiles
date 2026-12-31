# Dotfiles

GNU Stow dotfiles mirroring `$HOME` (`zsh/.zshrc` → `~/.zshrc`). **Edits are live immediately** — no build. `docs/` is excluded from Stow; `make list` shows packages. Secrets live in untracked `~/.secrets.shared` (carried across machines) or `~/.secrets` (this machine only), sourced by `.zshrc`.

## Red lines

1. **Keep `~/.claude`, `~/.codex`, `~/.agents`, `~/.gemini` (and `~/.gemini/config`), `~/.config/lazygit`, and `~/.config/rex` as real directories, never folded symlinks.** Link tracked files per item so runtime state stays outside this public repo. Read `docs/stow-layout.md` before changing installation or the `.gitignore` allow-lists.
2. **`claude/.claude/CLAUDE.md` stays empty** (stows to `~/.claude/CLAUDE.md`), and no `<pkg>/CLAUDE.md` may stow to `~/CLAUDE.md` unless excluded by `.stow-local-ignore` (guarded by `zsh/.config/zsh/tests/stow-reach.test.zsh`). Put Claude guidance in `docs/`.
3. **Tests must isolate live state and run from a scratch directory, never this checkout** (an empty path read from test state resolves to `.` and once emptied the repository, `.git` included). Run `make test`; read `docs/testing.md` before adding cases.

## Working here

- **Know which machine this is:** `~/.config/machine` holds `mac`, `mini` (office headless hub), or `mini2` (office desk workstation). Claude Code injects `.claude/machines/<name>.md` at session start (`.claude/hooks/machine-context.sh`); any other agent reads it first. Commits reach another machine only after push and pull.
- **Rex is the terminal and multiplexer** (`docs/rex.md`): "pane", "tab", key, or clipboard mean Rex unless Ghostty is named (legacy, changed only when named).
- **Hybrid session driving:** the User drives some sessions by hand, and a Claude Code session running `/drive-session` drives the rest (`claude/.claude/skills/drive-session/SKILL.md`, `SESSION.md`); the sessions it drives can be Claude Code, Codex or Neon. When changing snippets, skills, hooks, rules, or `docs/session-pipeline.md`, account for both paths.
- **Agent experiments.** When deciding whether a change to code structure, tools, models, instructions or handoffs helps agents do better work, use agent-experiments to inspect saved evidence or replay representative tasks. Start with `~/dev/agent-experiments/docs/experiments.md`.
- **Stow & Git:** run `make restow` after adding or removing files that need links; `dotadd <path>` brings an unmanaged file under Stow. Commit directly on `main` without asking; push after finishing a milestone.
- **Docs:** because this repo commits directly on `main` without a PR, run the `update-docs` pass (`~/.agents/skills/update-docs/SKILL.md`) before reporting a change done whenever it alters behaviour or layout `docs/` describes — do not defer docs to a later turn.
- **Other repositories:** a session here does not load another repo's instructions — read its `CLAUDE.md` (else `AGENTS.md`, else `README.md`) before the first edit there. `docs/repos.md` maps each repository and what here depends on it.
- **Shortcut / usage questions:** read the tool's config (for terminal: `docs/rex.md` § Keys and `rex keymap`) and treat the request as read-only.

## Domains

`docs/` is the index — inspect filenames before assuming something is undocumented (`docs/documentation-standards.md` is the shared standard; `docs/doc-loop.md` holds this repo's bindings). Start from these domain hubs, which route their own subdomains:

- **Coding agent CLIs:** `docs/agent-clis.md` — Claude Code (primary: `claude/.claude/`, `headroom`/`x*` accounts, session store, mods, autocompact, statusline), Antigravity CLI (`agy`), Pi (`pi`), and Codex.
- **Models:** which release a name means and which model consults, reviews or builds is `scripts/.local/share/dotfiles/models.toml`, for every project. A new model, a new default or a job that moves starts at `docs/model-selection.md`; `models check` lists everything it reaches. Everything else says the job ("run a consult"), never the model or its ID.
- **Skills, snippets & session pipeline:** `docs/agent-skills.md` (ownership, `skill-customizations.md`, `bundled-skills.md`; upgrades run through `/upgrade-skills`), `docs/session-pipeline.md` (stages, `tabtype/CLAUDE.md` snippets, `claude-steps`), `docs/desk-session.md` (planning a multi-week track's batches), and `docs/doc-loop.md` (`handoff.md`). Edit personal skills in `claude/.claude/skills/` (`~/.agents/skills` alias), repo-local skills in `.claude/skills/`, and shared global rules in `agents/.agents/rules/`; keep custom skills and forks out of `claude/.agents/.skill-lock.json`. After any skill, `lessons/.config/lessons/` file, global rule, or `skillOverrides` edit, run `skill-sync` then `skill-sync --check`, and commit generated metadata together; after editing a broadcast document in `scripts/.local/share/dotfiles/documents.yaml` (such as `docs/documentation-standards.md`), run `skill-sync --documents` to copy it into external checkouts.
- **Grok Bot:** `docs/grok-bot.md` — the User's chat agent for reading X (bookmarks to Markdown) and scheduled jobs such as commute traffic; suggest it when a task fits. It no longer drives sessions.
- **Rex:** `docs/rex.md` — spans `rex/`, `claude/`, `zsh/`, `nvim/`, `scripts/`; hooks must no-op outside Rex; upstream reference is `superlogical.com/rex/docs.md` and the server's `/llms.txt`.
- **Machines, fleet & recovery:** `docs/twin.md` — what git vs `twin` carries, tool builds, launchd agents; links `qiushi-mini.md`, `qiushi-mini-2.md`, `recovery.md`. Read before adding a repository, carried file, tool, or launchd agent, or clearing `twin status`. When the user mentions "sync across machines" or "twin" he usually means running the twin cli.
- **Autonomous session driving:** `claude/.claude/skills/drive-session/SKILL.md` and `~/dev/drive/CLAUDE.md` — spans `drive-session`, `rex-agent`, and `~/dev/drive`; skill and engine change together.
- **Planlab overlay:** `docs/planlab.md` — setup and trust. Use `docs/planlab-overlay.md` to review the prompt library, add a domain or change delivery. Silence team reminders only through their own switches.
- **Shell, themes & worktrees:** `docs/zsh.md` (startup, modules, slowness); `docs/theming.md` + `.claude/skills/add-theme/SKILL.md` (`/add-theme`); `docs/worktrees.md` (`gwt` owns placement, merged verdicts, and removal).
