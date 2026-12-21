# Choosing the model for each session

Propose a builder for each task and say why. The user approves builders
with the plan. The driver chooses reviewers and can reconsider at PR filing.

## Launch defaults

| Shell equivalent | Role | Default |
|---|---|---|
| `x` | Opus 5.6 builder or reviewer | Inherit the user's configured effort |
| [`astra --long`](agent-clis.md#codex-launchers) | Astra 6.3 builder or reviewer in Codex | Use the longer context window for both builds and reviews |
| [`x-fable`](claude-accounts.md#use-patterns) | Fable 5.2 builder or reviewer | Use only with the user's approval |
| `x --effort medium` | Opus driver | Use medium effort even when onboarding comes first |

The desk opens tabs with [`start-session`](../claude/.claude/skills/start-session/SKILL.md).
The driver opens workers with [`drive open`](../claude/.claude/skills/drive-session/SKILL.md).
Both default to Opus. Choose `--cli codex` for Astra or `--model fable`
for Fable. The desk uses `start-session --driver` for the driver itself.
Leave effort to the launcher unless the user requests an override.

## What each is good at

These are tendencies from a few mixed batches, on Opus 5.5, and one small
study of 5.6. Let the work in front of you break a tie.

**Opus 5.6**

- Product decisions that have to fit together across several parts of the
  product, and work that needs answers from the user along the way.
- A change that must stay contained, above all where customers rely on what
  is there. It builds what was asked and reports the related bug it left.
- UI and UX improvements and refactors, which is the user's standing choice.
- Reviewing what a change does once it ships: the rollout and rollback
  plan, the screens, text the product's own model reads, and whether the
  evidence supports the claim.
- Worth a second look: it tests what it added and seldom what must keep
  happening around it, so tell the builder what that is. Opus 5.5 also
  tested settled states more than the steps between them, and called work
  ready beyond what it had verified.

**Astra 6.3**

- Work where an experiment, a reproduction or a measurable target settles
  the design, large builds included: performance, reliability, a hotfix.
- Fixing the cause behind a problem. It also changes related behavior
  nobody asked about, and says so, so tell the builder when the scope is
  fixed.
- Reviewing what happens between steps: mid-deploy, rollback, a retry, a
  race, and who may see or own each row. Its first verdict comes back fast.
- Worth a second look: each part can be right while its effect on the whole
  release is missed.

**Fable 5.2** is for open-ended design or architecture that neither suits.
When asking for approval, say what it would add.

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
- **Both models review** a PR that changes who may see or do something, what
  a person consents to, or stored customer data, since either one alone can
  miss the blocker. Open two strategic reviews on the same head, relay the
  builder's corrections to both and tell neither about the other. The other
  model's session takes the PR over as usual, and a fresh session on the
  builder's model ends at its report. Once both have reported, send the fold
  to the session that took over, with whatever the other found that it
  missed or rated lower, to verify before building.
- **Trial:** until `~/dev/agent-experiments/runs/opus56-models-1221/live.md`
  on mini2 lists three PRs, do the same for every planlab PR Opus 5.6
  builds, whatever it changes. It tests whether Astra finds more in that
  code than a fresh Opus does. After both report, add a line with the PR,
  the head and both session ids. Whoever adds the third says in the report
  that this bullet can go.

One clause per session in the plan carries it:

```text
- **2 · sync-cutover** (heavy): Astra builds (settled by measurement), Opus reviews. …
- **4 · share-dialog** (light): Opus builds (UI), Astra reviews. …
- **5 · guest-links** (heavy): Astra builds (cause), Opus and a fresh Astra review (who may see a file). …
```

## Room

Headroom places each session on the least-loaded account. Before
you post the plan, check that it would not drain one model:

```sh
headroom models     # in the target repository
```

The percentages are the share of a limit already used. `ready` means the
next launch has room, not the whole batch, so count what the plan adds,
second reviews included. On `low`, lean to the other model for new
sessions; on `blocked`, use the other model. `unknown` means stale or
unreadable figures, not a refusal. If room rules out a builder the user approved, ask
whether to switch or wait, and carry on with the rest.

Astra is the scarcer of the two, since Codex has fewer accounts (`room=`
shows the counts). As a rough guide, an Astra build takes 5 to 10 points of
one account's week (one day-long build took about 20) and a review 2 to 6.
When Astra is running short, keep it for the reviews that matter most.
