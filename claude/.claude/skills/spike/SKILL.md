---
name: spike
description: Settle a question with throwaway code.
disable-model-invocation: true
---

# Spike: settle a question by running it

A spike is throwaway code whose output answers a question that reading cannot. You are done when each question has an answer the user can check from the output you quote, and nothing the spike made is left in the way.

Match the spike to the question. One command can be the whole of it.

## What it is for

- **Exploration:** nobody has the answer yet, such as where the time goes, what a tool really does, or which of two ideas holds up. Start with the run that would teach you most, and let what it shows pick the next one. Stop when another run would not change what you recommend.
- **Design:** a plan leans on a belief, and the spike is allowed to kill the plan. Test the assumptions the plan fails without, costliest first.
- **Verification:** the claim is that a change does what it is for. A change's claims are its own description of itself, and its defects sit where those claims meet the rest of the product. Work two fronts and report them apart, so a gap in one cannot hide behind a pass in the other:
  - **Target:** the scenarios the change exists for, driven end to end through the entry point a user or caller uses, with the changed behaviors meeting the way they meet in use: a restart in the middle of a write, the page that renders the new field.
  - **Risk:** where the change is fragile or would do the most damage if wrong: paths it shares with other features, inputs a claim covers beyond the one that shows it working, the next consumer of what it produces.

A belief or a claim gets written down first, so that it could turn out false, with the output that would call it true or false. If reading the code settles it, read. If nothing you can run settles it, say so and stop.

## What it may touch

Read real data wherever you already have access. Get a go-ahead before a spike writes to, loads or spends on anything shared: production, a database or service other people use, a paid API beyond a few calls. Until then, run it on a copy.

Put the code where the project keeps throwaway work, or in the session scratchpad. A stray file still trips the next typecheck or lint.

## Keep the thing under test real

The code under test stays real: the actual module, library version and running app, reached the way the project already reaches it (its test runner, an entry script, its dev stack). A spike that reimplements what it tests proves only the reimplementation. When the claim is about specific data, that data stays real too: the production row, the customer's file, the verbatim prompt. Everything else shrinks. Name each fake and ask whether it could change the answer; one that could is where the defect will hide, so make it real.

A claim about timing or concurrency gets repeated runs. Say how many, and treat a single green as unsettled.

When a change alters existing behavior, run the same command on a baseline, a worktree at the commit before it. A fix must be red there and green here; anything else that differs is a finding. A capability the baseline lacks proves nothing by failing there, so run the existing flows on both instead, which should agree.

## Report

Lead with the answer and what it changes, then the output that decides it. Say what happened before what it means: the surprise is often worth more than the answer. Name what you did not run and what would settle it.

A belief or a claim gets VERIFIED or NOT VERIFIED, covering only what the run drove. On NOT VERIFIED, take the plan back to the user, plainly. Record verdicts where the plan lives, if it has a file.

Then delete the spike and what it created: worktrees, processes, containers, large outputs. A verification claim worth guarding becomes a real test, with the spike as its draft.
