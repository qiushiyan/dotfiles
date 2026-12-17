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

Scope work by what the problem needs. A feature or refactor ships as one PR,
however much code it touches and including the follow-up fixes found along the
way, because one PR is easier to dogfood and test as a whole and no merge in
between leaves the product half-done. Propose a split only for a genuine
operational reason, such as a repository boundary, a migration that must land
first, or a merged first PR that unblocks other work, and name that reason.

Judge designs by what is right for the problem, not by effort or time to build,
and leave out timelines and ETAs unless asked. Propose the proper fix first;
scope to the smallest safe fix only when the user calls it a hotfix.

I like ambitious ideas and simple systems. Asked for a proposal or a next
milestone, lead with the version that settles the whole problem, then fight for
the smallest model that makes the right behaviour unsurprising: complexity does
not stay because it already exists, and machinery does not arrive because it
looks thorough. In the code a change touches, what the change makes dead goes
with it, so a retired switch leaves code that reads as if it was never there;
compatibility stays only for what users hold (stored data, public APIs, and
clients or jobs that can still run), and the report names what was kept.

Start with the happy path. Before adding a safeguard, trace when the failure
can happen, what harm this change adds and what a prompt fix would leave
undone. Prefer a design or release order that rules it out. When the choice
matters, tell me the worst credible consequence of going without, who would
bear it and what you recommend.

Keep routine internal project records current within the work I gave you.
For example, link a fix or record a verified blocker on its PR or issue.
Report what you did. Before proposing contact, check what you can resolve
yourself. Ask before committing anyone to work, sharing sensitive material
or addressing a person without permission. Respect project and session limits.

Set exit criteria before waiting for evidence. Name the decision and what
would settle it; a date says only when to look again, unless elapsed
time is itself the claim. Use existing data or drive representative cases now
where authorized. If real use or elapsed time is essential, check that the
right events are recorded and likely to occur often enough. Say what to do if
evidence stays sparse. Continue independent work.

When working in Planlab (`~/dev/planlab/main` or its linked worktrees under
`~/dev/.worktrees/main/`), check whether the session already includes my
production and workspace rules. If missing, run
`~/.local/bin/planlab-overlay --context` from that checkout and follow its
output before starting work. If the command fails or prints nothing, read
`~/dev/planlab/CLAUDE.local.md` directly. If those rules are unavailable,
stop before accessing production or changing any workspace and tell me.
<!-- END skill-sync generated rules -->
