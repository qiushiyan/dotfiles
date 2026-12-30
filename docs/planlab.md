# Planlab: my setup around the team's repository

Planlab's monorepo (`~/dev/planlab/main`, worktrees under
`~/dev/.worktrees/main/<branch>`) ships configuration that every engineer's
agents load: a root `AGENTS.md`, shared skills, and hooks. This repository
adds a layer that changes what my own sessions get and leaves my colleagues'
untouched. [Review the prompt library](planlab-overlay.md#run-the-next-review)
when the team changes its toolkit, a skill stops loading or the owner takes
on a domain. [The design](planlab-overlay.md) explains what to preserve
across providers and when to revisit the architecture. Three rules shape it:

- **Keep the team's instructions current.** Claude cuts named passages at
  launch and reports any that stopped matching. Codex reads the team's files
  directly, as does `agy`. The same Markdown rules and personal skills reach all three.
- **Silence reminders through the team's switches.** Other work in the
  same hooks must keep running.
- **Rules about production and workspaces stay out of the repository,** in
  one untracked file that twin carries to every machine.

## What is customised, and where

| What | What it does | Where it lives |
|---|---|---|
| Claude Code | `x`, `x-<name>` and Envoy give the session and its subagents the filtered guide and my note, limit skill descriptions and preserve named dependencies and link my personal skills | `_claude_overlay` in `zsh/.config/zsh/claude.zsh` runs `claude-planlab-overlay`, a link to `scripts/.local/bin/planlab-overlay` |
| Codex and `agy` | `planlab-overlay --context` supplies my note, private rules and personal skill descriptions and paths. Team skills keep their own invocation policies | Codex runs a startup hook in `twin/.config/twin/codex/shared.toml`. The `agy` and `neon` launchers in `zsh/.config/zsh/agy.zsh` attach the same text via `--add-dir` |
| Team reminders | The Bench, transcript and schedule-sample reminders stay silent in Claude and in Codex launches that inherit the shell switches. In Claude an off switch also ends the per-call hook before it starts Python; the task watcher has no switch, since it keeps a named session reachable | `PLANLAB_BENCH_REMINDERS=off` and `PLANLAB_CORPUS_REMINDERS=off`: the `env` of `claude/.claude/settings.json` for Claude, `zsh/.config/zsh/codex.zsh` for Codex |
| Private rules | Production reads, break-glass, workspace identity, writes and Backstage approvals, including autonomous drives | `~/dev/planlab/CLAUDE.local.md` owns these for every client. Claude loads a checkout's parent, so `~/dev/.worktrees/main/CLAUDE.local.md` links to that file |
| Stage snippets | The TabType prompts my sessions are driven with, by key, which `drive` sends too | `.tabtype.toml`, committed in the repository: every planlab key lives there, personal or not, and a change ships by PR (`docs/session-pipeline.md` § Project snippets) |
| Verifying a branch | A session proves a branch where it runs, on the rig each claim needs: the lane, a browser, a container, the rig AWS account's kits, production reads or my sandbox workspace. It routes past the team's QA skills, which need an open PR, post to it, or run on production | the team skill `pl-verify` (`.agents/skills/pl-verify/` in the repository), kept visible by the overlay and reached through the `review-verify` and `verify` keys or on its own; my sandbox and its write rule stay in `CLAUDE.local.md` |
| Closing out a merge | The session that merges a PR closes it out without being asked: ships each surface, takes its owed reads, records and announces user-facing changes, settles its briefs and cleans up, holding only replies to people, `@channel` or uncertain posts, and a migration over customer data. A hook reminds a session that merged without starting it, once per PR; the `closeout` key covers a PR merged elsewhere | my skill `pl-closeout` (`scripts/.local/share/dotfiles/planlab-skills/pl-closeout/`, whose check script holds the domain map); Loopy's production half stays the team skill `pl-loopy-handoff-distill`, when present in the checkout; `claude/.claude/hooks/closeout-owed.py`; the `merge-when-ready` and `closeout` keys |
| A colleague's PR | A colleague who cannot merge, mostly on the delivery team, asks me on Slack to review and merge a PR. One sentence or link has a session review it for correctness and design, push what it needs to their branch, approve it as me, merge, release and reply in their thread. It stops only on a question about customers the colleague may not have meant, worded so I can forward it | my skill `pl-colleague-pr` (`scripts/.local/share/dotfiles/planlab-skills/pl-colleague-pr/`, with the reasoning in its `DESIGN.md`). The team's own route for the hand-off, `pl-pr-handoff` and `pl-pr-pickup`, has a pickup list that does not name me, which is why colleagues DM me |
| Review and prompt check before a PR | A session's first `gh pr create` is refused once when `git diff` and `claude-steps` pair a missing `review` with ≥ 200 added non-test lines (with `pl-verify` beside it if also missing) or a missing `prompts` step with changed model-facing files; `docs:` titles, small/doc/test/deletion diffs, and standalone `verify` pass silently, and retrying passes immediately | `claude/.claude/hooks/pr-stage-check.py`; guards stages 5–6 of `docs/session-pipeline.md` (docs stay on `agents/.agents/rules/docs.md`) |
| Worktrees | gwt puts each branch at `~/dev/.worktrees/main/<branch>`; the main checkout refuses to create a branch; a session that creates a worktree moves into it | `docs/worktrees.md` maps it; the guard reaches planlab through `.githooks/reference-transaction`, a wrapper twin carries |
| Git | Pushes skip the LFS-only pre-push hook; a merge that changes dependencies installs them, since `hosts/mini2.zsh` turns pnpm's own check off; settings and a warm cache keep status fast in many worktrees | `git/.config/git/planlab.gitconfig`, `install-after-merge` beside it; `docs/git-performance.md` |
| Temp leftovers | Test, eval, and agent runs leave scratch directories in `$TMPDIR` and `/private/tmp` (`claude-*`, inactive `planlab-lane-*-dev`), multi-GiB `.next*` caches in idle worktrees, and standalone git fixtures in `~/dev/agent-experiments/local-fixtures`; a daily sweep on every machine removes untouched, unopened entries (2 days for scratch, 3 days for `.next*`), and delegates fixture pruning to `agent-experiments fixture prune --days 3`. On mini2, local snapshots keep deleted scratch on disk for up to a day: `docs/recovery.md` § Time Machine on mini2 | `scripts/.local/bin/tmp-sweep`; `com.qiushi.tmp-sweep` in each `launchd-<machine>/` |
| Ignored local files | The app's and the stress tests' env files, `.tabtype.local.toml`, `~/.config/planlab/dev.json`, `~/.bench/.env` | Carried by twin: `twin/.config/twin/twin.toml`, `[repos.planlab]` and `[home]` |
| Saved tokens stay out of transcripts | A Claude command or Read that would print `~/.planlab/.env`, `~/.secrets*` or `~/.bench/.env` is refused, and the refusal lists the saved names, hosts, workspaces and expiry, which is what the agent was looking for. Using a token passes: the CLI, sourcing, `--env-file`, a captured `$(grep …)`. Not covered: Codex and `agy`, a script that prints the file itself, `lane run -- env`, and a secret fetched from AWS | `claude/.claude/hooks/token_files.py`, called by `block-dangerous-git.py` so an ordinary command starts no extra process; a `Read` hook with an `if` pattern in `claude/.claude/settings.json`; `planlab-tokens list` |
| Credentials | AWS SSO sign-in, with `planlab-personal-deploy` (DeploymentCreator) beside `planlab-personal` for rigs that create IAM roles; each machine's Backstage login, renewed together; manual expiry checks and production secret rotation | `aws-login` (`~/dev/aws-login`): `--status` says whether the sign-in works, `--accounts` what it reaches. A Claude command that reads `~/.aws/sso/cache` or passes `--access-token` gets a note that `expiresAt` is the hourly token, not the sign-in's end (`claude/.claude/hooks/aws-token-cache-note.py`); `planlab-login-all` logs in on every machine at once (a login's token works only on the machine that asked for it, so `~/.planlab/.env` stays on each); `planlab-tokens` |

## Where it does not reach

- **Claude outside the managed launchers** gets the team's setup whole.
  This includes direct `claude -p` helpers and `brief start --open`.
  The closeout hook and the `closeout` key give those sessions the skill's
  path. Resuming through `x -c` or `x --resume <id>` from a checkout keeps
  the overlay.
- **Codex and agy** get personal context only in the main Planlab checkout
  and its linked worktrees under `~/dev/.worktrees/main/`, and in the empty
  directory `gwt remove` leaves for a session still running in one. If the startup
  hook is skipped or a launch bypasses the agy wrapper, both rely on the
  agent following the fallback instruction in
  `agents/.agents/rules/planlab-context.md`.
- **Codex** keeps native discovery. The personal skills are readable by
  path, outside the picker. See [the client differences](planlab-overlay.md#what-can-differ-across-clients).
- **Older checkouts** may lack a reminder switch. The Claude preview
  names any hook that ignores it.

## Changing it

- **Activate launchers** in a new interactive zsh. Drive uses the same
  launchers. Check `command -v planlab-overlay headroom` first. With both
  installed Envoy inherits `ENVOY_CLAUDE_CMD="planlab-overlay --envoy-claude"`
  and `ENVOY_AGY_CMD="planlab-overlay --envoy-agy"`. Restart long-running
  callers or pass those values in their environment. Without them Envoy
  skips Claude filtering and agy's private directory. The wrapper checks
  the child's working directory, including a checkout selected by `--cwd`.
  Keep Envoy's standing file for the role alone.
- **Activate Codex** with `twin dotfiles apply` on each machine. Launch
  `cx-<name>` for each account, including the primary. Bare `cx` can pick a
  different account each time. In [`/hooks`](https://learn.chatgpt.com/docs/hooks#review-and-trust-hooks)
  open **SessionStart → Checking for Planlab instructions**, review the
  `planlab-overlay --context` command, then trust that entry. Check for
  **Trusted** on its detail screen.
  Start a fresh session. Codex keys hook trust by the account's config path
  even when the file is shared. Review again if the hook definition changes.
- **Preview in a checkout.** `planlab-overlay --context` prints the additions,
  including private rules. `planlab-overlay --show` prints the cuts
  as a diff, the note, hook switches, visibility groups and references to
  hidden skills. Check guide and personal references first. The team list
  groups callers by target and includes incidental mentions. A file route
  in the same document or a skill that hides itself suppresses that hint.
  For `no match, left in`, compare that branch's guide with main before
  editing a filter. Older branches sometimes lack the passage altogether.
- **Edit the rules** in `scripts/.local/share/dotfiles/planlab-rules/`.
  The next launch reads them directly. In the adjacent `planlab-overlay.toml`,
  `agents.rules` lists them in order and `skills.personal` lists personal
  skill directories. Cuts and visibility groups apply only to Claude.
- **Change production or workspace rules** in `~/dev/planlab/CLAUDE.local.md`
  and run `twin files sync home`. Check the worktree link after a restore
  (below).
- **Quiet a new reminder** by adding an opt-out to the team hook and
  setting its variable in the Claude and Codex locations above.

## Restoring the worktree rules link

Twin can report matching contents even when a restore leaves a separate
file. Claude sessions in worktrees would then miss edits to the private
rules. Check on each restored machine.

```sh
link=~/dev/.worktrees/main/CLAUDE.local.md
test -L "$link" && test "$link" -ef ~/dev/planlab/CLAUDE.local.md && echo linked
```

If the check fails, compare any existing copy with the source, reconcile
differences and move the copy aside. With the link path free, run
`ln -s ../../planlab/CLAUDE.local.md "$link"`. Repeat the check for `linked`
on each machine before running `twin files sync home`.
