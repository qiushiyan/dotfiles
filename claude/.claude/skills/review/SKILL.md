---
name: review
description: Review committed work with an independent reader, verify the findings and fix what survives. Use when the user asks for a review round.
---

# Review committed work

You are the lead. Find out whether the change delivers what the user
needed and whether the implementation holds up. A colleague investigates
independently. You verify their findings, fix confirmed defects and report
what remains for the user.

## Prepare

Inspect the work yourself. Recover the user's goal and form your own
judgment before asking for another. Use the requested base, the recorded
build baseline or the merge base with the default branch. Confirm the
checkout, branch and range with `git status --short --branch` and
`git log <base>..HEAD --oneline`. If relevant work is uncommitted, follow
the caller's commit instructions or settle the scope with the user first.
Tell the user in one line what the review will examine and who will read it.

## Brief the readers

Write a scratch brief using [the shared guidance](../consult/BRIEF.md).
Give the **goal and question** and the **exact commit range**. Honor the
user's emphasis. Judge outcome and implementation together.

- Give the independent reader a way into the work. For a change crossing
  boundaries, say who relies on the result and what decision they make
  with it. Ask the reader to follow a real case through those consumers,
  including unchanged callers. Leave the investigation open beyond the map.
- Carry over relevant decisions, evidence the diff can't show and what
  hasn't been verified. Use the implementer's or delegate's report as a
  source. Keep its narrative out of the independent brief. Attribute
  reconstructed intent to the commits. Cite prior checks only from the
  record. A new counterexample reopens settled findings.
- On a milestone, identify what's still to come. Ask for tenets the
  remaining work should inherit and corrections to existing ones. Pass
  on explicit limits such as no ideas or report only.
- Give a returning consultant the same goal, range and evidence, plus
  what was agreed, what changed and the traps they identified. Ask them
  to check follow-through. They already know the proposal.

## Dispatch

Use the reader the user names, defaulting to Fable. Run from the checkout
holding the reviewed revision. Pass absolute paths, including `--cwd`
even on resume, so the earlier job's directory cannot redirect the review.

| name | `--with` | member name |
|---|---|---|
| **fable**, "claude", or none named | `claude:claude-fable-5-2` | `claude-claude-fable-5-2` |
| **astra**, "codex" | `codex:gpt-6.3-astra:high` | `codex-gpt-6.3-astra` |
| **neon**, "gemini" | `agy:gemini-4-neon:high` | `agy-gemini-4-neon` |

```sh
envoy run review-r1 --cwd <checkout> --with claude:claude-fable-5-2 --prompt-file <brief> \
  --instructions-file ~/.agents/skills/consult/VOICE.md --baseline <base-sha> --timeout-min 60
```

When a consult informed the design this range implements, pair the fresh
reader with the consultant whose advice the build followed. Copy the
absolute `@` reference from the latest collect's `resume:` line. For a
fan-out, use the specific member. The group resumes everyone. Here the
user requested Astra after a Fable consult.

```sh
envoy run review-r1 --cwd <checkout> --with @/path/to/consult-r1/claude-claude-fable-5-2=<follow-through-brief> \
  --with codex:gpt-6.3-astra:high=<independent-brief> \
  --instructions-file ~/.agents/skills/consult/VOICE.md --baseline <base-sha> --timeout-min 60
```

Use a single fresh reader if the consult addressed a different design,
the user asks for that reader alone or wants the cheaper dispatch.
Resume only the consultant when explicitly requested and report that as
follow-through. Resume several members only on request, one `--with` each.

Dispatch as one background task named for the round. On completion use
`envoy collect <job-path>` and follow [Delivery](../consult/BRIEF.md#delivery).

## Judge each finding

Retrace the claim from the cited evidence. Agreement carries no extra
weight. Before accepting or dismissing a concern, try the proposed
resolution on the same person's case, through the decision that matters.
Settle disputed measurements by checking the method and varying the
measurement where possible. Name any evidence still needed.

- **Critical or moderate wrong behavior.** Before designing the fix, pin
  the reported case with a new or sharpened test. Red for the claimed
  reason confirms it. Green rebuts it only if the test exercises that path.
  When no test can reach it, verify against the sources and say why.
- **Missing or misleading tests.** Revert the behavior in a scratch copy.
  Only an existing test that runs at the gate and goes red for the right
  reason rebuts missing coverage. Fill a gap with a test that passes on
  the change and fails on the revert.
- **Design and composition.** Walk the actual callers. Judge what each
  step adds and whether a simpler structure serves them. Passing tests
  don't excuse a second mechanism. Rebut a proposed reshape if it loses
  necessary behavior or depends on a caller nobody has.
- **Expectations.** Compare what a reasonable user would expect against
  the observed result, even with green tests. For a challenge to the goal
  or a settled decision, verify its premise, form your own view and
  present both to the user before changing direction or dropping a
  capability.
- **Ideas.** Verify the friction and decide whether the improvement earns
  its cost. Promote actual defects to findings. Across readers keep the
  best two or three ideas.

## Fix and verify

Unless the caller limited action, fix every confirmed defect, including
minors. Implement the structural correction a finding warrants. A narrow
patch that turns the test green can leave the original problem intact.

- Check that the regression test closes the gap or replace a weak test.
  Remove tests whose subject disappeared. Fix misleading model-facing
  guidance now, even when descriptive documentation waits.
- Write comments and tests for the next reader. Put the round, finding
  ID, class and reviewer member name in the fix commit message.
- Judge milestone tenets against `~/.config/lessons/collaboration/tenets.md`.
  Record survivors in the spec's `## Tenets`, retaining struck decisions
  with their reasons. Treat lesser suggestions on their merits.
- Build the small ideas you recommend in a separate revertible commit,
  testing new behavior. Leave product choices, actions outside your
  authority and explicitly deferred ideas for the user.

Get the project checks green or report the blocker. For substantive fixes,
use collect's resume command with the reviewed checkout for `review-r2`.
Send the same readers each resolution and rebuttal. Ask whether the fixes
hold and what regressed. Leave ideas out. For light fixes the tests that
pinned them suffice.

## Report

Lead with decisions the user still owns, or say nothing needs them.
Give your verdict on the outcome after fixes. Account for each finding,
the change or reason for rebuttal, the deciding check and any limits.
Include objections even when you disagree, milestone tenet changes and
the job name for continuation. Close with ideas built or left out and why.

## More control

| the user asks for | what to pass |
|---|---|
| opus | `--with claude:claude-opus-5-6` |
| sol | `--with codex:gpt-6.2-sol:xhigh` |
| an effort ("astra on xhigh") | that effort in the voice: `codex:gpt-6.3-astra:xhigh` |
| a model id spelled out | as written, on `high` for Astra or Neon and `xhigh` for another codex model |
