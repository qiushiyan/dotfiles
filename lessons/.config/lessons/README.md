# Lessons

Adapted, owned reference docs that prompt snippets read at design and review time. **These are not Claude Code skills** — they're forked from [mattpocock/skills](https://github.com/mattpocock/skills), consolidated, headless-tuned (no HTML/interactive scaffolding), and tailored to this workflow. The reading lists below and `~/dev/greenflag` point here.

## Consumption contract

When a snippet hands you these during technical design:

- They are **the bar for a good plan, not optional background.** Read the load-bearing ones; skim the rest as a lens.
- **Adapt, don't recite.** Evaluate each point against the codebase and constraints; discard what doesn't fit.
- If a referenced path is **missing, ask** — don't guess.

## Who hands these over

Nothing loads a lesson unasked; each reader's list has one home.

| Reader | Its reading list |
|--------|------------------|
| A consult or review voice | `~/.agents/skills/consult/VOICE.md` |
| A spec's author | `~/.agents/skills/write-spec/SPEC-BAR.md` |
| A strategic review | `~/.agents/skills/strategic-review/BAR.md` |
| A design or build session | the snippet naming the lesson |

## The lessons

| # | Lesson | Role at design time | Read when |
|---|--------|---------------------|-----------|
| 1 | [`codebase-design/steering.md`](codebase-design/steering.md) | What a change leaves for the next cold session: visible obligations, earned steering, mechanism ladder | **required first** (companions in [`codebase-design/README.md`](codebase-design/README.md) only when matching) |
| 2 | [`testing/tdd-loop.md`](testing/tdd-loop.md) | Slicing + red-green-refactor — how the plan is structured | planning tests |
| 3 | [`testing/mocking-and-fixtures.md`](testing/mocking-and-fixtures.md) | The bridge: how the modules you shaped get tested | planning tests |
| 4 | [`testing/test-quality.md`](testing/test-quality.md) | The bar the planned tests must clear — and the shapes to reject | writing or reviewing tests |
| 5 | [`testing/vitest.md`](testing/vitest.md) | Vitest API/CLI specifics | **TS-Vitest projects only** |

Each doc carries a skimmable **"## The bar"** section (imperatives), then expands into depth (the planning read).

## Topics

- [`codebase-design/`](codebase-design/README.md) — steering the next change, module design vocabulary, and structural patterns.
- [`testing/`](testing/README.md) — test discipline, mocking strategy, Vitest reference.
- [`collaboration/`](collaboration/README.md) — cross-agent working discipline: the review-lens stance for judging another engineer's change.
- [`agent-tooling/`](agent-tooling/README.md) — what usage history taught about tools whose user is an agent: patterns by example, the answer in the engine, cold-reader verification.
