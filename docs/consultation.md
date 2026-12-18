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
when the lead may also implement it. The lead chooses evidence and
judges the answers. A consultant who knows why you chose a queue can
test whether a retry limit breaks the intended guarantee. If their
first hypothesis matters, withhold your proposed cause until they answer.
An autonomous driver can use the [consult skill](../claude/.claude/skills/consult/SKILL.md)
for this without launching an attended pair.

## Verification

A returning consultant remembers the guarantee. A fresh reader can
spot the assumption both designers shared. Give the latter the diff
and ask them to reproduce the delay on a retry. A clean answer needs
evidence that the new code ran. A plausible explanation alone leaves the
claim open.

`;;peer-review` uses a neighbour who may already know the design.
For an independent check follow the [review stages](session-pipeline.md#the-stages).
A second read by the same consultant checks follow-through and carries
the same prior context.
