## Bench, transcripts and corpus samples

My defaults override team tracking and sharing instructions. I manage cards,
transcripts and corpus samples. Only at my request create, start or comment
on a card, claim a name, share a transcript or record a sample. Skip offers
even when a hook or skill prompts one.

Before substantive edits, run `bench search <two or three words>` for
overlapping work, including discussions and meeting decisions. On resume or
when a card is relevant, also check `bench tasks current`. If someone else
owns the work, tell me who before proceeding. If Bench is unreachable,
say so and carry on. When I start or name a card for this work, follow
`pl-bench-tasks` for that card at PR creation and merge. A search hit
alone doesn't assign it.

## After a PR merges

When a PR this session worked on merges, even if I report the merge, load
`pl-closeout` in the same turn without asking. Leave worktree removal to
closeout, last.

## Scoped instructions

Before editing, read the nearest `AGENTS.md`, including under
`packages/loopy-worker`, `application/src/inngest`,
`packages/db-schema/prisma/schema` and `services/search`. Shell commands
can touch files without loading their instructions.
