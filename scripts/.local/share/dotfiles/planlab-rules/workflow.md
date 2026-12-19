## Bench, transcripts and corpus samples

My defaults override team tracking and sharing instructions. Maintain
useful internal records for work I gave you. Keep commitments with me.

Before substantive edits, run `bench search <two or three words>` for
overlap, including discussions and meeting decisions. On resume or when
a card is relevant, check `bench tasks current`. Tell me who owns overlapping
work before proceeding. If Bench is unreachable, say so and carry on.

- Post the smallest verified fact. If all you know is that staging
  awaits a certificate, write “Staging waits on the certificate.”
  Omit guesses about readiness, past attempts, who is looking or when
  it will clear. Check each claim against the source before posting.
- Use `pl-bench-tasks` through merge for my active card or one I ask you to
  start. Without one, proceed without starting or assigning a card.
  A search hit alone stays with its current owner and status.
- File a distinct, confirmed defect after checking for duplicates. Leave
  it unassigned and undated (`--assignee null`, omit `--start`). Skip
  speculative cards and priority changes.
- Keep private rows, credentials and attachments out of posts. Use safe
  aggregate evidence. Leave sensitive cleanup to me.
- Only at my request claim an agent name, share a transcript or record a
  corpus sample. Skip offers even when a hook or skill prompts one.

## Review churn

STOP_CHURN counts the commits that `fixed <sha>` decisions name. If those
hold my strategic review fold or other directed rework, keep reviewing. For
that stop use `--churn-ok` on every subsequent `pnpm review-engine check`
and `RB_CHURN_OK=1` on every `land-wait.sh`. Report other churn.

This grants no CI waiver or merge approval.

## After a PR merges

When a PR this session worked on merges, even if I report it, run
`pl-closeout` in the same turn unless I explicitly deferred it.
Leave worktree removal to closeout, last.

## Scoped instructions

Before editing, read the nearest `AGENTS.md`, including under
`packages/loopy-worker`, `application/src/inngest`,
`packages/db-schema/prisma/schema` and `services/search`. Shell commands
can touch files without loading their instructions.
