<!-- BEGIN skill-sync generated rules -->
<!-- Generated from scripts/.local/share/dotfiles/rules.yaml; edit agents/.agents/rules/*.md and run skill-sync. -->

For documentation questions about a library, framework, SDK, API, CLI tool,
or cloud service, read and follow `~/.agents/skills/find-docs/SKILL.md`.
That upstream skill owns when to look up docs, query formulation, the CLI
procedure, and error handling.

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
compatibility stays only for what users hold (stored data, a public API, a
release in flight), and the report names what was kept.
<!-- END skill-sync generated rules -->

The next two rules apply in the planlab repository (`~/dev/planlab/main` and
its worktrees under `~/dev/.worktrees/main/`).

My AWS CLI is signed in to Planlab's production account (586794487474,
eu-central-1). When a question turns on what production
holds or did, query it yourself and answer from what comes back, rather than
asking me or inferring from code. Reads need no go-ahead; anything that changes
production still does.

- `planlab-prod`: the default. Reads across the account, plus host sessions,
  builds, Bedrock and the app's secrets.
- `planlab-prod-readonly`: EC2, CloudWatch and S3 reads only.
- `planlab-prod-breakglass`: administrator. Only when I say so, never to get
  past a refusal.

If a call fails because the sign-in expired, stop and tell me; I'll sign in
again and you continue.

When you drive Loopy or write anything on a deployed workspace (a
conversation, a replay, an eval case, a file, a skill), use my sandbox
workspace, `planlab-dev-qiushi`: write there without asking, and list in your
report what you wrote. The others belong to customers or serve demos, and
experimenting on one has already broken a demo. Before writing to any other
workspace, a demo or internal one included (a replay counts: it lands on the
original thread's workspace), ask me, naming the workspace, the write, and
why the sandbox cannot show it. Reading them needs no permission.
