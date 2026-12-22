---
name: consult
description: Second opinions from fresh model sessions on the problem and the approach. Use when the user asks for a consult or a consult round.
---

# Consult

You are the lead. Get a second opinion that can change the decision.
You own the recommendation and the evidence for it.

## Voices

The user names the voices after the word: "consult with opus and astra",
"one round with fable". With none named, run opus and astra.

| name | `--with` | member name |
|---|---|---|
| **opus**, "claude" | `claude:claude-opus-5-6` | `claude-claude-opus-5-6` |
| **astra**, "codex" | `codex:gpt-6.3-astra:high` | `codex-gpt-6.3-astra` |
| **fable** | `claude:claude-fable-5-2` | `claude-claude-fable-5-2` |
| **neon**, "gemini" | `agy:gemini-4-neon:high` | `agy-gemini-4-neon` |

```sh
envoy run consult-r1 --cwd <checkout> --with claude:claude-opus-5-6 \
  --with codex:gpt-6.3-astra:high --prompt-file <brief> \
  --instructions-file ~/.agents/skills/consult/VOICE.md --timeout-min 45
```

Two names are one job with two `--with`. See More control for other models,
efforts and separate briefs.

## Before asking

Work through the user's latest request yourself. Inspect the code or
artifact and form a position you could defend if nobody replied. What
problem do you see, what would you do, and why over the next best
alternative? Distinguish observed links from inferences and identify
what could overturn them. A reported symptom alone doesn't establish
its cause. Keep this position for comparison.

## Ask

Write a scratch brief using [BRIEF.md](BRIEF.md). Decide what you want
the reader to discover before deciding what to disclose.

- To check the problem or find an approach, send the goal, open question
  and relevant evidence. Keep your position back until the reader answers.
- To test a particular proposal, include it and ask where it breaks. If
  you need both judgments from one reader and a wrong direction would
  cost a build, get the independent answer first and resume for critique.
- With several readers, give each the evidence needed for their question.
  For independent alternatives send the same problem. For complementary
  work you can ask one to investigate and another to critique. Honor the
  requested number of rounds and readers. A focused diagnosis or survey
  needs only its own question, sources and deliverable.

Carry forward the user's requested checks and open choices. If they ask
to put their preferences to the round, give them to a critic as preferences.
For a milestone ask for acceptance criteria and the few tenets the rest
of the build should hold to.

Launch in the checkout containing the system under discussion. Use absolute
paths for the checkout and scratch files. Run the command above as one
background task named for the round. On completion, `envoy collect <job-path>`
returns the answers and resume references.

## Decide

Judge each contribution on its evidence. Agreement between voices sharing
a brief doesn't settle anything. Resolve disputes about method first, then
the problem, then the approach. Run a disputed measurement's variant when
available. Before adopting a cause, run the observation that could disprove
it. An unsupported diagnosis calls for the next observation.

Before accepting or dismissing a concern, try your final recommendation on
the affected person's case. Check whether the evidence measures the
consequence they experience. Run the deciding check where possible. If it
remains open, name what's missing and what result would change the decision.

If another round is allowed, use the `resume:` command from collect for
`consult-r2` when revealing the withheld proposal, returning new evidence
or testing a consequential disagreement. For a split, give each the
competing position to challenge.

Turn reachable traps into verification obligations. Record what falls
outside the work and why. Judge tenets against
`~/.config/lessons/collaboration/tenets.md`. Update the spec's verification
and tenets in place, or carry them into the synthesis for `/write-spec`.

Lead with any decision for the user, including a replaced or unsupported
goal or a consequential fork you couldn't resolve. Give the alternatives,
consequences and your recommendation. Account for what you adopted,
rebutted or left open and why, including changes to checks and tenets.
Name the latest job and each member of a fan-out. Keep the exact absolute
`@` reference from collect for the reader whose advice the build follows.
Pass it to review, including across a handoff.

## More control

| the user asks for | what to pass |
|---|---|
| sol | `--with codex:gpt-6.2-sol:xhigh` |
| an effort ("astra on xhigh") | that effort in the voice: `codex:gpt-6.3-astra:xhigh` |
| a model id spelled out | as written, on `high` for Astra or Neon and `xhigh` for another codex model |
| one member of a fan-out | `--with @/path/to/consult-r1/<member name>` |

Use `<voice>=<brief>` for separate briefs. A voice without one takes
`--prompt-file`. Keep one job and one collect.

```sh
envoy run consult-r1 --cwd <checkout> --with claude:claude-opus-5-6=<critique-brief> --with codex:gpt-6.3-astra:high=<survey-brief> \
  --instructions-file ~/.agents/skills/consult/VOICE.md --timeout-min 45
```
