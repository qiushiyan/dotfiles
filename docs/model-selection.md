# Choosing the model for each session

When you plan a batch, say which model builds each piece of work: Opus 5.5
(Claude Code, `x`) or Astra 6.3 (Codex, `--cli codex` in `drive` and
`start-session`, both using [`astra --long`](agent-clis.md#codex-launchers)).
The user approves the builders with the plan. When you
drive one, you also choose which model reviews each build, and may change
your mind once you have seen it.

This is a feel for the two models from a couple of mixed batches. It is not
science and it may change. Use it for a sensible first guess, let the task
in front of you outrank it, and don't agonise over a close call.

## What each is good at

**Opus 5.5**

- Product decisions that have to fit together across several parts of the
  product, and work that needs answers from the user along the way.
- UI and UX improvements and refactors, which is the user's standing choice.
- Reviewing what a change does once it ships: the rollout and rollback
  plan, the screens, text the product's own model reads, and whether the
  evidence supports the claim.
- Worth a second look: it can call work ready beyond what it verified, and
  it tests settled states more than the steps between them.

**Astra 6.3**

- Work where an experiment, a reproduction or a measurable target settles
  the design, large builds included: performance, reliability, a hotfix.
- Reviewing what happens between steps: mid-deploy, rollback, a retry, a
  race, and who may see or own each row. Its first verdict comes back fast.
- Worth a second look: each part can be right while its effect on the whole
  release is missed.

**Fable 5.2** is for open-ended design or architecture that neither suits.
It builds or reviews only on the user's yes: ask, and say what it would add.

Two things hold for both. A reviewer that did not build the change matters
more than which model it is. And their severity labels differ, so judge a
finding by what it showed and who it reaches, not by its label.

## The default

- **Builders:** start near an even split and move away from it when the
  work, the user's preferences or room call for it. A session you adopt
  keeps the model it runs on.
- **Reviewer:** plan the other model from the builder. When the PR is
  filed, look again at what was actually built; you may switch between
  Opus and Astra without asking, and say why in the report.

One clause per session in the plan carries it:

```text
- **2 · sync-cutover** (heavy): Astra builds (settled by measurement), Opus reviews. …
- **4 · share-dialog** (light): Opus builds (UI), Astra reviews. …
```

## Room

`x` and `cx` already put each session on the least-loaded account. Before
you post the plan, check that it would not drain one model:

```sh
headroom models     # in the target repository
```

`ready` means the next launch has room, not the whole batch, so count what
the plan adds. On `low`, lean to the other model for new sessions; on
`blocked`, use the other model. `unknown` means stale or unreadable
figures, not a refusal. If room rules out a builder the user approved, ask
whether to switch or wait, and carry on with the rest.

Astra is the scarcer of the two, since Codex has fewer accounts (`room=`
shows the counts). As a rough guide, an Astra build takes 5 to 10 points of
one account's week (one day-long build took about 20) and a review 2 to 6.
When Astra is running short, keep it for the reviews that matter most.
