# Design notes: strategic review

`SKILL.md` and `BAR.md` say what a review does. This file says what the
skill is for and why it is shaped as it is, for the session that changes
it. No reviewer needs it, so nothing a review loads points here. It holds
the current state only: the receipts are in `EVIDENCE.md`, whose opening
lists the decisions that stand and the comparisons still open.

## What it is for

- **The session where a change is made fit to live with.** It is refactored,
  its design reflected on, and its code made robust and easy for a later
  agent to change, before it reaches production, by a fresh eye outside the
  build's framing. The user ranks it above the build session.
- **How it is used:** it finds problems, asks "do you want this?", the user
  says yes, and what it recommended gets built. The answer to a report is
  "fold all in"; no finding was rejected in 37 sampled reviews. So the
  report's precision is the reviewer's job, and every ask costs the user
  attention.

## Which model runs it

Prefer a model of the other family from the one that built the change:
Astra for an Opus build, Opus for an Astra build. Whoever opens the review
chooses, by `~/dotfiles/docs/model-selection.md`: the user, a driver or a
desk session. `SKILL.md` and `BAR.md` say nothing of it, since the model
reading them is already chosen; keep it out of them. What counts most is
that the reviewer did not build the change. That document also says when
both models review one PR; neither is told of the other.

## Planlab handoff

A strategic reviewer can read as soon as the PR is filed. The first
automated round can land during that read. Reconcile it before reporting
and before editing so a valid finding gets into the same fold. A required
gate asking for a label records work still owed. The session that has
the final diff is responsible for testing it, even if nothing changed.
Keep the report a decision point and merge a separate authorization.

## What it is not for

- **The codebase's standing debt.** Code that needs several places changed
  for one decision is Planlab's changeability track. A review fixes what
  the change reaches, the rest of a defect's kind included.
- **Design objections by count.** A foundational objection is expected in
  perhaps one review in five or ten and is no measure of a review. What is
  wanted is a practical insight, or none.
- **A final shape,** or everything in one read: one read finds about half of
  what is there, and a second round is the user's choice.

## Principles

- **Build the right thing with clean code.** A minor finding is built, in
  any round, when it fits the architecture, is easy, rounds the code out
  and has real value. It is left when its fix makes the code harder to read
  or adds a step a later session will miss. Severity and round number are
  not the test.
- **Handling is earned by what reaches it,** in what a review asks for and
  in what the PR already holds.
- **A failure state made impossible beats a guard.** A defect is fixed
  where its state is produced, and a kind at its owner, not site by site. A
  fold builds the sites a finding names: a kind given as a count, or as one
  site with no search behind it, comes back in the next round.
- **The fold is a build.** About half of a reviewed PR's commits come after
  the review starts, and faults in the fold's own code are the largest
  source of a later round's findings. So it is read before it ships.
- **A review stops at its report.** The fold and the merge are steps of
  their own.
- **The user is asked only what is theirs**
  (`~/dotfiles/docs/session-pipeline.md` § Who decides); a choice between
  ways of building a fix is a default taken.

## Where a change belongs

| Layer | Holds |
|---|---|
| the `strategic-review-brief` snippet (`~/dotfiles/tabtype/.config/tabtype/config.toml`) | the builder's doubts, as leads; it never narrows a lens |
| `scripts/pr-context.sh` | facts a review would otherwise fetch by hand |
| `SKILL.md` | the procedure, the report's shape, the fold |
| `BAR.md` | what the lead and every area reviewer judge by |
| lessons and standards | the depth behind a lens |
| `finding-classes.md` | tags for counting what reviews keep catching |
| the pipeline doc, `drive-session` | when a review runs, who decides, who sends the fold |
| `~/dotfiles/docs/model-selection.md` | which model runs a review |
| `consult-then-build` and the no-spec build message in `drive-session/SKILL.md` | what nearly every report carries, such as wiring no test pins |

A lens with a move the reviewer makes gets applied: the walk of the next
change shows in most reports since it shipped. A standard that is only
listed gets read and not applied: the design standards were read in nearly
every review, and their terms (deep and shallow modules, the deletion test,
illegal states) appear in no report.

## Tensions that stay

- **Earned handling against the whole kind.** A limit filed as unreached is
  the bar working, and one bit within hours of a merge (#12532).
- **Thoroughness against the fold's size.** Every finding built makes the
  fold larger, and the fold is where new faults come from.
- **Size.** A wholesale cut regressed this skill's cases, so an addition
  raises its size record with its evidence rather than forcing a cut.

## Changing it

- **A case before an edit** (`~/dev/agent-experiments/cases/strategic-review`). A
  whole-review replay runs on the user's subscriptions: on Opus about 22
  minutes and $35 at API prices, on Fable 35 to 40 minutes and $40 to $115,
  enough that thirteen of them left four accounts near a weekly limit. Run
  on Opus unless the question is Fable's, and name the account
  (`--account`), since the placer refuses an Opus run on a Fable limit.
- **One area reviewer is the cheap screen:** one subagent, one area, the
  bar. It can show a change does nothing. It cannot prove a lens whose
  effect shows only in whole reviews: handed one instance and one area, a
  reviewer found and fixed the kind under the old bar too, where a seeded
  whole review did not.
- **Seed the instance** when the question is what a reviewer does with a
  finding. Whether a run finds it at all is chance at any count worth
  paying for.
- **The class tags are countable** (`(critical|moderate|minor) · <class>`),
  with two gaps: one-line minors carry no tag (614 tagged where readers
  counted 1,007), and a review whose command never dispatched is missed by
  a query on the command (`EVIDENCE.md`, 2026-12-02, corpus and predicates).
