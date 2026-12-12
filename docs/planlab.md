# Planlab: my setup around the team's repository

Planlab's monorepo (`~/dev/planlab/main`, worktrees under
`~/dev/.worktrees/main/<branch>`) ships configuration that every engineer's
agents load: a root `AGENTS.md`, shared skills, and hooks. This repository
adds a layer that changes what my own sessions get and leaves my colleagues'
untouched. Three rules shape it:

- **Keep the team's instructions current.** Claude cuts named passages at
  launch and reports any that stopped matching. Codex reads the team's files
  directly. Both take my note and personal skills from the same overlay.
- **Silence reminders through the team's switches.** Other work in the
  same hooks must keep running.
- **Rules about production and workspaces stay out of the repository,** in
  untracked files that twin carries to every machine.

## What is customised, and where

| What | What it does | Where it lives |
|---|---|---|
| Claude Code | `x` and `x-<name>` give the session and its subagents the filtered guide and my note, limit automatic skill discovery to the keep list and link my personal skills | `_claude_overlay` in `zsh/.config/zsh/claude.zsh` runs `claude-planlab-overlay`, a link to `scripts/.local/bin/planlab-overlay` |
| Codex | A startup hook supplies my note, private rules and the descriptions and paths of my personal skills. Team skills keep their own invocation policies | `twin/.config/twin/codex/shared.toml` runs `planlab-overlay --codex`. Both clients read `scripts/.local/share/dotfiles/planlab-overlay.toml` |
| Planlab rules (`agy`) | A launch through `agy` or `neon` inside a Planlab checkout stages my Planlab-only `AGENTS.md` plus `~/dev/planlab/CLAUDE.local.md` into `~/.cache/agy-planlab` and attaches it via `--add-dir` without putting Planlab rules in global `~/.gemini/` | `scripts/.local/share/dotfiles/planlab-rules/` projected to `scripts/.local/share/dotfiles/planlab-agy/AGENTS.md` by `skill-sync`; combined with `~/dev/planlab/CLAUDE.local.md` and attached by `agy()` in `zsh/.config/zsh/agy.zsh` |
| Team reminders | The Bench, transcript and schedule-sample reminders stay silent in Claude and in Codex launches that inherit the shell switches | `PLANLAB_BENCH_REMINDERS=off` and `PLANLAB_CORPUS_REMINDERS=off`: the `env` of `claude/.claude/settings.json` for Claude, `zsh/.config/zsh/codex.zsh` for Codex |
| Private rules | Production reads, workspace identity, writes and Backstage approvals | Twin carries identical `CLAUDE.local.md` files under `~/dev/planlab/` and `~/dev/.worktrees/main/` for Claude. Codex and `agy` read the first |
| Stage snippets | The TabType prompts my sessions are driven with, by key, which `drive` sends too | `.tabtype.toml`, committed in the repository: every planlab key lives there, personal or not, and a change ships by PR (`docs/session-pipeline.md` § Project snippets) |
| Verifying a branch | A session proves a branch where it runs, on the rig each claim needs: the lane, a browser, a container, the rig AWS account's kits, production reads or my sandbox workspace. It routes past the team's QA skills, which need an open PR, post to it, or run on production | the team skill `pl-verify` (`.agents/skills/pl-verify/` in the repository), kept visible by the overlay and reached through the `review-verify` and `verify` keys or on its own; my sandbox and its write rule stay in `CLAUDE.local.md` |
| Closing out a merge | The session that merges a PR closes it out without being asked: ships each surface, takes its owed reads, records and announces user-facing changes, settles its briefs and cleans up, holding only replies to people, `@channel` or uncertain posts, and a migration over customer data. A hook reminds a session that merged without starting it, once per PR; the `closeout` key covers a PR merged elsewhere | my skill `pl-closeout` (`scripts/.local/share/dotfiles/planlab-skills/pl-closeout/`, whose check script holds the domain map); Loopy's production half stays the team skill `pl-loopy-handoff-distill`, which Steward also runs; `claude/.claude/hooks/closeout-owed.py`; the `merge-when-ready` and `closeout` keys |
| A colleague's PR | A colleague who cannot merge, mostly on the delivery team, asks me on Slack to review and merge a PR. One sentence or link has a session review it for correctness and design, push what it needs to their branch, approve it as me, merge, release and reply in their thread. It stops only on a question about customers the colleague may not have meant, worded so I can forward it | my skill `pl-colleague-pr` (`scripts/.local/share/dotfiles/planlab-skills/pl-colleague-pr/`, with the reasoning in its `DESIGN.md`). The team's own route for the hand-off, `pl-pr-handoff` and `pl-pr-pickup`, has a pickup list that does not name me, which is why colleagues DM me |
| Review and prompt check before a PR | A session's first `gh pr create` is refused once when `git diff` and `claude-steps` pair a missing `review` with ≥ 200 added non-test lines (with `pl-verify` beside it if also missing) or a missing `prompts` step with changed model-facing files; `docs:` titles, small/doc/test/deletion diffs, and standalone `verify` pass silently, and retrying passes immediately | `claude/.claude/hooks/pr-stage-check.py`; guards stages 5–6 of `docs/session-pipeline.md` (docs stay on `agents/.agents/rules/docs.md`) |
| Worktrees | gwt puts each branch at `~/dev/.worktrees/main/<branch>`; the main checkout refuses to create a branch; a session that creates a worktree moves into it | `docs/worktrees.md` maps it; the guard reaches planlab through `.githooks/reference-transaction`, a wrapper twin carries |
| Git | Pushes skip the LFS-only pre-push hook; settings and a warm cache keep status fast in many worktrees | `git/.config/git/planlab.gitconfig`; `docs/git-performance.md` |
| Temp leftovers | Test, eval, and agent runs leave scratch directories in `$TMPDIR` and `/private/tmp` (`claude-*`, inactive `planlab-lane-*-dev`), multi-GiB `.next*` caches in idle worktrees, and standalone git fixtures in `~/dev/skill-evals/local-fixtures`; a daily sweep on every machine removes untouched, unopened entries (2 days for scratch, 3 days for `.next*`), delegates fixture pruning to `skill-eval fixture prune --days 3`, and thins Time Machine local snapshots below 150 GiB on machines with a backup destination (mini2) | `scripts/.local/bin/tmp-sweep`; `com.qiushi.tmp-sweep` in each `launchd-<machine>/` |
| Ignored local files | The app's and the stress tests' env files, `.tabtype.local.toml`, `~/.config/planlab/dev.json`, `~/.bench/.env` | Carried by twin: `twin/.config/twin/twin.toml`, `[repos.planlab]` and `[home]` |
| Credentials | AWS SSO sign-in, with `planlab-personal-deploy` (DeploymentCreator) beside `planlab-personal` for rigs that create IAM roles; each machine's Backstage login, renewed together; a reminder before a token expires | `aws-login` (`~/dev/aws-login`); `planlab-login-all` logs in on every machine at once (a login's token works only on the machine that asked for it, so `~/.planlab/.env` stays on each); `planlab-tokens`, run by a LaunchAgent on the mini |

## Where it does not reach

- **Claude outside the `x` launchers** gets the team's setup whole. This
  includes Rex, the dev pool, `claude -p` helpers and `brief start --open`.
  The closeout hook and the `closeout` key give those sessions the skill's
  path. Resuming through `x -c` or `x --resume <id>` from a checkout keeps
  the overlay.
- **Codex** adds context only in the main Planlab checkout and its linked
  worktrees under `~/dev/.worktrees/main/`. An `AGENTS.override.md` with the
  personal note would exceed the team's 32 KiB budget on deep paths and
  truncate scoped instructions. Disabling skills would also remove manual
  invocation. Personal skills are readable by path, outside the picker.
- **Older checkouts** may lack a reminder switch. The Claude preview
  names any hook that ignores it.

## Changing it

- **Activate Codex** with `twin dotfiles apply` on each machine. In Codex
  open [`/hooks`](https://learn.chatgpt.com/docs/hooks#review-and-trust-hooks),
  review the `planlab-overlay --codex` startup command and trust it. Start a
  fresh session. If the hook is skipped, `codex/.codex/AGENTS.md` directs
  the session to load the same context before working in Planlab.
- **Preview in a checkout.** `planlab-overlay --codex` prints the additions,
  including private rules. `claude-planlab-overlay --show` prints the cuts
  as a diff, the note, hook switches and visible skills.
- **Change the shared note or personal skills** in `planlab-overlay.toml`.
  For the generated part edit `scripts/.local/share/dotfiles/planlab-rules/`
  and run `skill-sync`. Cuts and keep globs apply only to Claude. A launch
  warning of `no match, left in` means a cut needs updating.
- **Change production or workspace rules** in both `CLAUDE.local.md` copies,
  then run `twin files sync`.
- **Quiet a new reminder** by adding an opt-out to the team hook and
  setting its variable in the Claude and Codex locations above.
