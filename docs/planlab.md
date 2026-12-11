# Planlab: my setup around the team's repository

Planlab's monorepo (`~/dev/planlab/main`, worktrees under
`~/dev/.worktrees/main/<branch>`) ships configuration that every engineer's
agents load: a root `AGENTS.md`, about 90 skills, and hooks. This repository
adds a layer that changes what my own sessions get and leaves my colleagues'
untouched. Three rules shape it:

- **Cut the team's text, never rewrite it.** The team edits `AGENTS.md` every
  few days, and a rewritten copy would quietly fall behind. My layer removes
  named parts and adds a note, so every other edit still arrives; a cut that
  stops matching leaves its text in and says so at launch.
- **A team hook goes quiet through the team's own code.** Nothing outside a
  hook can silence it short of disabling every hook, so the team's reminder
  hooks read an opt-out variable (planlab-ai/main#10902 and #10982), and I set
  it.
- **Rules about production and workspaces stay out of the repository,** in
  untracked files that twin carries to every machine.

## What is customised, and where

| What | What it does | Where it lives |
|---|---|---|
| Instructions and skills (Claude) | A launch through `x` or `x-<name>` gives the session and its subagents the team's `AGENTS.md` with my cuts and my notes, hides every repository skill outside a keep list, and links in my own Planlab skills, which no teammate's session sees | `scripts/.local/bin/claude-planlab-overlay`; my choices, each with its reason, in `scripts/.local/share/dotfiles/planlab-overlay.toml`; run from `_claude_overlay` in `zsh/.config/zsh/claude.zsh` |
| Planlab rules (`agy`) | A launch through `agy` or `neon` inside a Planlab checkout stages my Planlab-only `AGENTS.md` plus `~/dev/planlab/CLAUDE.local.md` into `~/.cache/agy-planlab` and attaches it via `--add-dir` without putting Planlab rules in global `~/.gemini/` | `scripts/.local/share/dotfiles/planlab-rules/` projected to `scripts/.local/share/dotfiles/planlab-agy/AGENTS.md` by `skill-sync`; combined with `~/dev/planlab/CLAUDE.local.md` and attached by `agy()` in `zsh/.config/zsh/agy.zsh` |
| Team reminders | The Bench tracking and transcript reminders, and the schedule-sample reminder, stay silent | `PLANLAB_BENCH_REMINDERS=off` and `PLANLAB_CORPUS_REMINDERS=off`: the `env` of `claude/.claude/settings.json` for Claude, `zsh/.config/zsh/codex.zsh` for Codex |
| My rules | Read production AWS without asking, never change it unasked; write as `qiushi@planlab.ai` on `planlab-dev-*` and `qiushi-lab*`; distinguish chat permission from Backstage's live-browser gate | Claude: `~/dev/planlab/CLAUDE.local.md` and `~/dev/.worktrees/main/CLAUDE.local.md`, identical, carried by twin. `agy`/`neon`: staged from `~/dev/planlab/CLAUDE.local.md` by `agy.zsh`. Codex: `codex/.codex/AGENTS.md` |
| Stage snippets | The TabType prompts my sessions are driven with, by key, which `drive` sends too | `.tabtype.toml`, committed in the repository: every planlab key lives there, personal or not, and a change ships by PR (`docs/session-pipeline.md` § Project snippets) |
| Verifying a branch | A session proves a branch where it runs, on the rig each claim needs: the lane, a browser, a container, the rig AWS account's kits, production reads or my sandbox workspace. It routes past the team's QA skills, which need an open PR, post to it, or run on production | the team skill `pl-verify` (`.agents/skills/pl-verify/` in the repository), kept visible by the overlay and reached through the `review-verify` and `verify` keys or on its own; my sandbox and its write rule stay in `CLAUDE.local.md` |
| Closing out a merge | The session that merges a PR closes it out without being asked: ships each surface, takes its owed reads, records and announces user-facing changes, settles its briefs and cleans up, holding only replies to people, `@channel` or uncertain posts, and a migration over customer data. A hook reminds a session that merged without starting it, once per PR; the `closeout` key covers a PR merged elsewhere | my skill `pl-closeout` (`scripts/.local/share/dotfiles/planlab-skills/pl-closeout/`, linked in by the overlay; its check script holds the domain map); Loopy's production half stays the team skill `pl-loopy-handoff-distill`, which Steward also runs; `claude/.claude/hooks/closeout-owed.py`; the `merge-when-ready` and `closeout` keys |
| A colleague's PR | A colleague who cannot merge, mostly on the delivery team, asks me on Slack to review and merge a PR. One sentence or link has a session review it for correctness and design, push what it needs to their branch, approve it as me, merge, release and reply in their thread. It stops only on a question about customers the colleague may not have meant, worded so I can forward it | my skill `pl-colleague-pr` (`scripts/.local/share/dotfiles/planlab-skills/pl-colleague-pr/`, linked in by the overlay; why it is shaped so in its `DESIGN.md`). The team's own route for the hand-off, `pl-pr-handoff` and `pl-pr-pickup`, has a pickup list that does not name me, which is why colleagues DM me |
| Review and prompt check before a PR | A session's first `gh pr create` is refused once when `git diff` and `claude-steps` pair a missing `review` with ≥ 200 added non-test lines (with `pl-verify` beside it if also missing) or a missing `prompts` step with changed model-facing files; `docs:` titles, small/doc/test/deletion diffs, and standalone `verify` pass silently, and retrying passes immediately | `claude/.claude/hooks/pr-stage-check.py`; guards stages 5–6 of `docs/session-pipeline.md` (docs stay on `agents/.agents/rules/docs.md`) |
| Worktrees | gwt puts each branch at `~/dev/.worktrees/main/<branch>`; the main checkout refuses to create a branch; a session that creates a worktree moves into it | `docs/worktrees.md` maps it; the guard reaches planlab through `.githooks/reference-transaction`, a wrapper twin carries |
| Git | Pushes skip the LFS-only pre-push hook; settings and a warm cache keep status fast in many worktrees | `git/.config/git/planlab.gitconfig`; `docs/git-performance.md` |
| Temp leftovers | Test, eval, and agent runs leave scratch directories in `$TMPDIR` and `/private/tmp` (`claude-*`, inactive `planlab-lane-*-dev`), multi-GiB `.next*` caches in idle worktrees, and standalone git fixtures in `~/dev/skill-evals/local-fixtures`; a daily sweep on every machine removes untouched, unopened entries (2 days for scratch, 3 days for `.next*`), delegates fixture pruning to `skill-eval fixture prune --days 3`, and thins Time Machine local snapshots below 150 GiB on machines with a backup destination (mini2) | `scripts/.local/bin/tmp-sweep`; `com.qiushi.tmp-sweep` in each `launchd-<machine>/` |
| Ignored local files | The app's and the stress tests' env files, `.tabtype.local.toml`, `~/.config/planlab/dev.json`, `~/.bench/.env` | Carried by twin: `twin/.config/twin/twin.toml`, `[repos.planlab]` and `[home]` |
| Credentials | AWS SSO sign-in, with `planlab-personal-deploy` (DeploymentCreator) beside `planlab-personal` for rigs that create IAM roles; each machine's Backstage login, renewed together; a reminder before a token expires | `aws-login` (`~/dev/aws-login`); `planlab-login-all` logs in on every machine at once (a login's token works only on the machine that asked for it, so `~/.planlab/.env` stays on each); `planlab-tokens`, run by a LaunchAgent on the mini |

## Where it does not reach

- **A launch not through the `x` launchers** gets the team's setup whole:
  Rex, the dev pool, `claude -p` helpers, and `brief start --open`, which
  starts headroom itself. `x -c` and `x --resume <id>` from a checkout keep
  it. Such a session has no `pl-closeout`; the closeout hook and the
  `closeout` key name the skill's file, so it can still read it.
- **Codex** gets the reminder switches and its own copy of my rules, not the
  cuts or the hidden skills.
- **A checkout behind the two team PRs** still speaks those reminders; `--show`
  names which hook.

## Changing it

- **See what a session reads:** `claude-planlab-overlay --show` in a checkout
  prints the cuts as a diff of the team's file, my note, each hook's switch,
  and the visible skills. Every launch also prints one line,
  `planlab overlay: …`, or why the overlay did not apply.
- **Cut more or less, or keep a skill visible:** edit the TOML, then run
  `--show`. A launch line saying `no match, left in` means the team renamed
  what a cut names; update the cut. The overlay's tests are listed in
  `docs/testing.md`.
- **Change a rule about production or workspaces:** edit both
  `CLAUDE.local.md` copies and `codex/.codex/AGENTS.md`, then
  `twin files sync`.
- **Quiet a new team reminder:** its hook needs an opt-out first, in a team PR
  like #10982; then set the variable in both places above.
- **Why each piece is built as it is:** the overlay script's header, and the
  worktree map.
