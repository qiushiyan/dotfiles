# The doc loop — onboarding → work → handoff

How durable knowledge crosses coding-agent sessions: **the project's docs are the
memory; each session deserializes them at start (onboarding) and serializes what
it learned at end (update-docs / handoff)**. Sessions are ephemeral; a fresh
session with a distilled artifact beats a long session with `/compact`. Between
those bookends a branch goes through the stages in `docs/session-pipeline.md`
— design, spec, build, review, landing — each started by the user's prompt.
The skills never fire themselves.

## The loop

```
/onboarding <project input>  ← project-specific context and first-turn contract
    …the stages…             ← docs/session-pipeline.md
/update-docs                 ← what the work taught that the code cannot show (may run mid-session too)
/handoff [next: …]           ← lessons + a brief in ~/dev/.handoffs, itself the next first prompt
  → brief start <slug> places the worktree and hands over the pointer
/distill-handoffs            ← after the merge: the spent brief deleted, its siblings settled
```

`/update-docs` and `/handoff` are separable on purpose: a routine change wants a
doc pass with no handoff; a mid-task stop wants a handoff with the doc pass
deferred. `/handoff` _contains_ the doc pass (it defers to the project's
update-docs skill) — never the reverse.

## The commands, by project

| Project | Onboard | Wrap up |
|---|---|---|
| duet | `/onboarding [harness \| providers \| prompts \| surface \| design]` | project `/update-docs`, global `/handoff` |
| itell (`apps/platform`) | `/onboarding <problem or issue>` → analysis / proposal | project `/update-docs`, global `/handoff` |
| planlab — Loopy | `/pl-loopy-onboarding <goal>` (a route name is a hint; an incident id goes to `/pl-loopy-debug` first) | `/pl-loopy-handoff` — sync, what remains, the next milestone; `pl-closeout` after the merge, run by the session that merged (global `/handoff` defers to `pl-loopy-handoff`, `/distill-handoffs` to `pl-closeout`) |
| anywhere else | read the docs tree by hand | global `/update-docs`, global `/handoff` |

Global skills live in `claude/.claude/skills/{update-docs,handoff}/` (this repo);
project skills in each repo's `.claude/skills/`. Both globals defer to a
project's own skill or `documentation-standards.md` when present, and read
`docs/documentation-standards.md` here otherwise.

For an onboarding migration, read the [auto-routing guide](../lessons/.config/lessons/agent-tooling/onboarding-auto-routing.md):
it covers sufficient context, the executing reader, preserved handoff contracts,
and the platform experiment's traps and verification limits.

## The handoff (`/handoff`, `~/dev/.handoffs`)

The brief **is** the next session's first prompt, not a document about the work:
it carries state, lessons and dead-ends with their _why_, and first moves, and
`brief start <slug>` places the worktree and hands the receiving session a
pointer to it.

A brief is earned by the gap it crosses. Work that continues in the session that
investigated it crosses none: `gwt` places the branch, and the session follows
it in still holding what a brief would have had to reconstruct. For significant
design docs, initiatives, or design-heavy handoffs, the `consult-docs` TabType
snippet runs an optional cold consult pass to check whether they prepare future
sessions for success without dictating.

What the pointer carries, the pickup gate, the slug rule, where briefs live and
which repo owns which half: `docs/handoff.md`.

## The doc shape that keeps onboarding cheap

`docs/documentation-standards.md` is the shared standard: what to document,
what good docs look like, and how a change edits them. It is
maintained here and copied verbatim into each project by `skill-sync`
(`docs/agent-skills.md` § Synchronizing Codex invocation), so a rule changes
here and nowhere else. This loop supplies the cadence: `/update-docs`
reconciles one change; `/distill-docs` periodically reconciles the tree.

The standard leaves each project to bind it in its documentation entry point.
For this repository the bindings are:

- **Hot path:** the root `CLAUDE.md` alone. There is no mandatory onboarding
  set, so its cost is reported apart from package-local and landing-page costs,
  under the shared first-read budget.
- **Index:** `docs/` itself. A doc's filename is its index entry, built from
  the words its subject is searched by, and the root `CLAUDE.md` tells a
  session to inspect the directory. `CLAUDE.md` routes a doc only when its
  name would not lead a session to it or when it guards a cross-package edit.
- **Small tools document themselves.** A script, config or CLI here owns how
  it works in its header, comments or `--help`; its doc owns what the user
  does with it and when, the patterns across tools, and the traps and
  decisions the code cannot reveal. Mechanism a doc is about to gain goes into
  the tool's header instead, unless the header already says it.
- **Proposals and evidence:** a shipped proposal is deleted; Git holds it. The
  tree keeps no evidence tiers and owes no production reads, so the check
  block's `<live docs>` are the git pathspecs `':(glob)docs/*.md' CLAUDE.md`.
- **Paths** are written from the repository root.
- **The protected set** — echoes a distillation keeps in meaning, not in
  narration: the red-line summaries in the root `CLAUDE.md` (details:
  `docs/stow-layout.md`, `docs/testing.md`); the dated measurements in
  `docs/ghostty-fonts.md`, the Mac mini status snapshot and workaround probes;
  and the exact commands in migration and recovery runbooks. Rot with a check
  rather than a restated rule: a suite is identified by its responsibility; a
  feature-disable gate is reflected in its workflow and design doc.

## The periodic passes — `/distill-docs` and `/distill-handoffs`

Each per-change pass has a periodic twin that clears what per-change passes
cannot see: `/update-docs` ↔ `/distill-docs` over the doc tree,
`/handoff` ↔ `/distill-handoffs` over the brief folder. The handoff twin runs
mostly as a **closeout** — from the branch that just merged, deleting the
brief that spawned it and settling only the briefs that named it — and, from
the default branch, as the whole-folder reconcile; `docs/handoff.md` places
its machinery.

A doc merges with the change that writes it, so the per-change pass states
what that change can know and cites its PR by number; what becomes true
afterwards — it serves, a production read confirmed — stays with the running
system and the PR's thread, and a closeout opens a docs PR only when a read
overturned something.

Update-docs is change-scoped; distill-docs catches tree-wide duplication, stale
proposals, and misplaced mechanism. Run it when the hot-path budget flags an
overrun and otherwise in the weekly standing slot:

```text
sweep + redundancy map → owner-confirmed surgery → verify → fix the generator
```

Both passes defer to `docs/documentation-standards.md`.

Use `/improve-tool <tool> [engine] [question]` to investigate or change
a workflow. To borrow the mindset during design or review, ask for that
in the current task. Either way, judge what the next person or agent
could do with the result. Once there is a hypothesis,
[`RECIPES.md`](../claude/.claude/skills/improve-tool/RECIPES.md) offers
ways to test it. For saved evidence or a comparison on representative tasks,
see [Agent experiments](agent-skills.md#agent-experiments).
Shared lessons belong in
`lessons/.config/lessons/agent-tooling/usage-lessons.md`.

## Principles

```text
session knowledge → docs (durable model) or handoff (next-session state)
artifact boundary → compact or hand off
a moved boundary, invariant, decision or route → update-docs
merged branch → distill-handoffs
```

Point to claims the next session can verify. Wrap up at task boundaries; when
context is already heavy, write the brief before the doc pass because only the
brief needs this session's memory.
