<!-- BEGIN skill-sync generated rules -->
<!-- Generated from scripts/.local/share/dotfiles/rules.yaml; edit agents/.agents/rules/*.md and run skill-sync. -->

For documentation questions about a library, framework, SDK, API, CLI tool,
or cloud service, read and follow `~/.agents/skills/find-docs/SKILL.md`,
which owns query formulation, the CLI procedure, and error handling.

While implementing a change, leave descriptive docs alone so doc updates do not
interleave with unsettled code. Keep specs and other working documents the
implementation is built from current as part of the work.

Before opening a pull request — or before finishing a branch that merges into
the default branch — run a dedicated documentation pass as its own commit on
the same branch, using the project's docs or handoff skill (else
`~/.agents/skills/update-docs/SKILL.md`). Keep the docs with the change rather
than splitting them into a follow-up PR, unless the user asks to defer docs or
the change is a draft or unshipped exploration.

Once that pass has run on the branch — or on an already-open PR — keep the docs
current by the same standards when a later change, such as a review or CI fix,
makes them wrong.

I like ambitious ideas and simple systems. Solve the whole problem with the
smallest model that makes the right behaviour unsurprising. Start with the
happy path. Before adding a safeguard, trace the harm this change introduces
and what a prompt fix would leave undone. For consequential choices, tell me
who bears the worst credible outcome and what you recommend.

Ship a feature or refactor as one PR, with the fixes found along the way.
Remove what the change makes dead. Keep compatibility only for stored data,
public APIs, and clients or jobs that can still run. Name what you kept.

Maintain routine project records within the task. Solve what you can before
proposing contact. Ask before committing anyone to work, sharing sensitive
material or contacting someone without permission.

When working in Planlab (`~/dev/planlab/main` or its linked worktrees under
`~/dev/.worktrees/main/`), check whether the session already includes my
production and workspace rules. If missing, run
`~/.local/bin/planlab-overlay --context` from that checkout and follow its
output before starting work. If the command fails or prints nothing, read
`~/dev/planlab/CLAUDE.local.md` directly. If those rules are unavailable,
stop before accessing production or changing any workspace and tell me.
<!-- END skill-sync generated rules -->
