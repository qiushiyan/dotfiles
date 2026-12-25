# Repositories — what each one is and what here depends on it

Before a session here changes another repository, or sends a change to
one, this doc says which repository owns the change and what here depends
on it. It covers the repositories `twin` keeps on every machine, then
iTELL's, which live on the laptop only. Each lives at `~/dev/<name>` unless
its entry gives another path. Paths and remotes are in
`twin/.config/twin/twin.toml`, and `twin repos clone <name>` brings in a
missing one.

## Changing another repository from here

A change that crosses repositories is done when both halves are committed.
When a tool changes, the skill or doc here that describes it changes too,
and each half is committed in its own repository under that repository's
rules.

## Session tooling

The Go CLIs and skills that agent sessions run on. Most are linked or
installed into this repository's packages, so a change to one often brings
along a skill or doc here.

- **brief:** carries work between sessions; it indexes the briefs under
  `~/dev/.handoffs/<project>/`. The handoff, consult and review skills
  here call it, and `zsh/` completes its arguments.
- **drive:** the commands a driving Claude Code session uses to run Claude
  Code, Codex and Antigravity CLI (Neon) sessions in Rex. The `drive-session` skill here relies on drive's messages
  (`CLAUDE.md` § Domains), and `claude/.claude/hooks/driver-compacted.py` on its
  lookup, so a machine gets the new drive before the hook.
- **envoy:** runs headless `claude` and `codex` turns as named jobs. The
  consult, review and improve-tool skills here dispatch through it.
- **headroom:** picks the account with quota left and launches the vendor
  on it. The `x*` launchers in `zsh/.config/zsh/claude.zsh` and the quota
  mod depend on it (`docs/claude-accounts.md`).
- **claude-steps:** shows what ran in each Claude Code session. The Rex
  steps sidecar and its label config are here
  (`claude-steps/.config/claude-steps/config.toml`; `docs/rex.md`).
- **ccclean:** keeps the Claude session store's retention and its mirror
  (`docs/claude-sessions-store.md`). `twin tools install ccclean` builds it
  on each machine, and the `com.qiushi.ccclean-mirror` agents run it.
- **gwt:** places worktrees and decides when one may be removed. The zsh
  `gwt` function, the worktree mod and the clean-worktrees skill call it
  (`docs/worktrees.md`).
- **twin:** keeps the machines in step. Its manifest and runbook are here
  (`docs/twin.md`).
- **cout:** records the commands run in panes and copies one together with
  its output. The zsh hooks are here, and the Brewfile's tmux, which its
  copy renders records in.
- **gopen:** opens the current checkout on GitHub. Rex (`prefix g`), zsh
  and git bindings here call it.
- **clikit:** the invocation and help contract every Go CLI under `~/dev`
  builds on, so a change to it reaches each CLI that upgrades. The `go-cli`
  skill here owns how those CLIs are maintained.
- **mailkit:** lets agents read mail and send it only after the person has
  seen it. The `read-email` skill is linked from it.
- **slackkit:** the Slack engine and the apps built on it. The `slack` skill
  is linked from it.
- **agent-experiments:** tests changes to code, tools and workflows by replaying
  tasks with agents (`docs/agent-skills.md` § Agent experiments).
- **tabtype:** the macOS app behind `;;` snippet completion. The snippet text
  is in this repository's `tabtype/` package and the app is in that repo. A
  release reaches every user of the app (`docs/session-pipeline.md`).

## Work

- **planlab** (`~/dev/planlab/main`): the team's repository, worked on in
  worktrees. This repository's layer over it is `docs/planlab.md`.
- **aws-login:** signs the AWS CLI in to planlab's Identity Center
  session; the laptop's Codex automation that keeps planlab-prod signed
  in runs it.
- **planlab-handoffs** (`~/dev/.handoffs/planlab-main`): the team's handoff
  briefs, which `brief` indexes.

## Personal

- **wiki** (`~/wiki`): the personal wiki behind the `wiki` skill.

## Dormant

Nobody uses these, and it does not matter if they break or fall behind. Leave
them out of upgrades, sweeps, compatibility checks, plans and reports, and
let no change wait for them. The user reopens one by asking for it.

- **greenflag** (`~/dev/greenflag`): retired.  
- **ccclean** (~/dev/ccclean/): retired
- **Planlab's steward** (`services/steward` in planlab, with its skills and
  its host): frozen. It follows this repository's `main` by itself, and what
  that does to it needs no attention. Envoy and headroom keep the contracts
  it once used only while they cost nothing.

## On the laptop only (qiushi-mac)

iTELL work belongs to the laptop, so `twin` registers neither of its
repositories: `itell`, learlab's iTELL platform, where sessions start in
`apps/platform` and work goes through branches and PRs, and `itell-cms`, its
content management system. The `drive-session` skill's `ITELL.md` drives
sessions there. The laptop has no backup (`docs/recovery.md`), so mini2
keeps a copy of their gitignored env files in `~/archive/itell-carried`.
