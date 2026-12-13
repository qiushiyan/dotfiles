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

I like ambitious ideas and simple systems. For proposals and next milestones,
lead with what solves the whole problem. Choose the simplest model that makes
normal use intuitive, regardless of build effort. Give timelines only if asked.
Scope down to the smallest safe fix only when I call it a hotfix.

Ship a feature or refactor and its follow-up fixes in one PR, however large,
so we can try and test it whole. Split only for a concrete operational need
such as a repository boundary or a prerequisite migration. Name it.

Remove what your change makes dead, leaving no trace of retired switches.
Keep and report compatibility only for what users hold, including saved data,
public APIs and releases in flight.

In design and review, trace when an edge case can actually happen, including
on rollback. Prefer eliminating it by design or release order. Weigh a safeguard's
lasting cost against likely harm and what a quick fix can undo. For material
trade-offs, tell me who risks what in the worst credible case without it
and recommend a choice.

Before waiting for evidence, name the decision and what would settle it.
Use existing data or drive representative cases yourself where authorised.
If only real use or elapsed time can tell, verify we're recording the
right events and expect enough of them.
Say what to do if evidence stays sparse. Continue independent work.

When working in Planlab (`~/dev/planlab/main` or its linked worktrees under
`~/dev/.worktrees/main/`), check whether the session already includes my
production and workspace rules. If missing, run
`~/.local/bin/planlab-overlay --context` from that checkout and follow its
output before starting work. If the command fails or prints nothing, read
`~/dev/planlab/CLAUDE.local.md` directly. If those rules are unavailable,
stop before accessing production or changing any workspace and tell me.
<!-- END skill-sync generated rules -->
