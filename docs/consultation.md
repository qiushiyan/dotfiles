# Choosing a second reader

Choose what the second reader should know before they form a view.

| Question | Starting context | What to do with disagreement |
|---|---|---|
| What would each of us notice first? | Two fresh panes get the same evidence and question | Compare the first answers, then let one lead the discussion |
| Which design survives a challenge? | A lead briefs consultants on the goal, constraints and competing choices | Ask what observation would change the choice and run that check |
| Did the change work? | A fresh reviewer gets the artifact, intended outcome and risks | Reproduce the failure or verify the claim against the source |

## Independent discovery

Use `;;blind-pair` followed by the question. The [attended launcher](start-session.md)
opens a new tab with Claude and Codex side by side. Both investigate read
only. Put a requested slash command first in the question. The launcher
translates a leading skill for Codex and keeps the read-only instruction
at the end. Using two fresh sessions keeps the launcher's history out of both
first answers. The same prompt still leaves each provider its own tools
and instructions. Give both the same clarification or remember where
their inputs diverged.

For example, ask both to explain a surprising queue delay from the same
trace. If only one notices a retry, inspect the retry's timestamps. After
both finish, use `;;peer-consult` in one pane to have it compare accounts
with its neighbour. That pane can propose a synthesis. You decide when
to build.

## After a brainstorm

Use `;;blind-pair-retro` in the pane that knows the discussion. The
conversation supplies the question. Append any steering, such as
`Use x-fable and focus on cold start.`

The key distinction is what the discussion taught you about the problem.
For example, tell the peer that new users rarely configure preferences.
Leave them free to decide whether learning habits would help. The original
pane opens one neighbour and leads two or three read-only turns in English.
It compares the answers while the peer is still unaware of your proposal.
Both panes share a checkout, so keep drafts out of the evidence you point
the peer to.

## Design consultation

Use `;;consult-design` for a design decision or `;;consult-then-build`
when the lead may also implement it. For advice alone, ask for
`/consult with opus and astra`. The lead investigates first so it can
judge the answers.

Opus and Astra are the standing pair because they miss different things.
Opus asks what the change does to people nobody mentioned. Astra audits
what the code does between steps. Name Fable when the open question is the
shape of a new system, where it proposes the simplest one. Check what it
says is missing. The comparison behind this covered five Planlab designs,
one answer each (consult's `EVIDENCE.md`, 2026-12-22).

Suppose the proposal is to stagger a nightly import. Someone uploading
a file during the import needs to find it promptly. Give both readers
that situation and the timing evidence for independent diagnoses. To
test the proposal too, give one reader the schedule and ask where it
breaks. Counting imports started per minute can't establish how long
the upload takes to become searchable.

The [shared brief guidance](../claude/.claude/skills/consult/BRIEF.md)
starts with the goal and the question. Readers work in the target
checkout, where project guidance depends on the runtime and location.
Carry over decisions made in conversation and point out rules a reader
might lack. See [Planlab overlay](planlab-overlay.md) for that boundary.

## Verification

Ask for `/review with astra` to check both the outcome and the
implementation. A fresh reviewer gets the goal, evidence and committed
range. If the build followed a consultant's advice, keep that reader's
resume reference through handoff. The [review skill](../claude/.claude/skills/review/SKILL.md)
can then ask them to check the agreement alongside the fresh review.

`;;peer-review` uses a neighbour who may already know the design.
For an independent check follow the [review stages](session-pipeline.md#the-stages).
A second read by the same consultant checks follow-through and carries
the same prior context.
