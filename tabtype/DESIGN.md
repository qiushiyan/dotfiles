# Prompt design patterns

Satellite of `tabtype/CLAUDE.md`. `docs/session-pipeline.md` owns which
snippet starts which stage; this page owns why they are shaped as they are.

## What a snippet carries

Where a skill owns the procedure, the snippet is the sentence that starts it,
and it carries what is costly to say exactly each time:

```text
the entry   → the slash command, the voice or the mode
the pointer → the path of the skill or rulebook to read
the stop    → where the turn ends and whose decision comes next
```

A snippet that restates a skill's discipline is a second home that drifts, so
it names the skill's own term and leaves the rest there: `spike-check` and
`review-verify` name the spike skill's design and verification moments. Where
a snippet departs from the skill it says so in words, as `spike-check` does
when it asks for every assumption the approach fails without, against the
skill's default of the costliest one.

Planlab's `review-verify` and `verify` are the exception that keeps text: the
target-and-risk paragraph won its replays as request text, so it stays in
the message and `pl-verify` holds the rigs. `review-verify` is
numbered steps with no leading slash command, so the review and the
verification read as two steps of one request rather than one skill's
arguments.

`go-cli-maintain` is a pointer and a stop alone: `go-cli/MAINTAIN.md` owns
the pass, so the method changes there without touching the key.

`be-ambitious` and `next-milestone` have no skill behind
them, so each carries its whole method. So does `strategic-review-brief`,
whose reader is the build session rather than a skill. It asks for the builder's doubts and forbids its reassurances:
the review judges the work on its own, and a brief that says what is done
grades it.

`consult-docs` gives the consultant a future reader's situation. Could a
session picking up the work weeks later still judge the design after the
code and data moved? The consult skill owns the brief and reader selection.

`peer-consult` and `peer-review` are thin route pointers to
`~/.agents/skills/consult/PEER.md` (one home for the Rex discovery, file-handoff
and wait mechanics, zero always-loaded skill overhead): each names its route
(`discuss` or `review`) and stop condition, assuming the user already opened
the neighbouring pane in the same Rex tab.

`closeout` orders the work across several owners. It delegates the
docs pass to `update-docs`, a conflict to `resolving-merge-conflicts`, the
install to `twin sync`, the removal to `gwt remove`. The user sets the following defaults.

- **What the docs pass would stop to ask is approved ahead**, where the
  project's doc bindings allow it, so the pass does not stop a chain nobody
  is watching.
- **The checks run before the push**, because the push is what enrolled machines
  build from.
- **The removal is last and runs from the main checkout.** `gwt remove`
  refuses the worktree it is run from, and the session's own directory goes
  with the branch.

After review, resolve `closeout` in the project. This lets TabType own
its release while sharing the review stop. Keep `push-and-twin` separate
for work already on main. The user can ask for that finish without also
requesting a new review, merge or release.

The user controls scope and permission separately. `finish-batch` stops
new work from starting and has what the batch finds saved for later. It
names the next milestone because "leave new work in handoffs" alone lost it. `go-to-bed` grants the overnight steps it names. Either order works.

`tabtype/EVIDENCE.md` holds the usage counts a removal or an addition is
argued from: which snippets sessions expand, which phrases are typed by hand
instead, and what the next pass compares.

## Analysis and questions

After onboarding, `consult-design` ends in a decision brief. A reader
returning cold can see what each option changes for the person affected
and which one the round recommends. The Planlab overlay asks for the
scenario and what can proceed while a decision waits.

For a repeating shape (`~/.config/lessons/codebase-design/steering.md`),
both design consults ask the agent to walk the next change. What catches
a missed edit? At build time the revert test identifies what test would
fail if the implementation were undone. Review flags unpinned behaviour.

The design pickup gate (`handoff/pickup/design.md` §7) routes questions
by ownership.

```text
product/direction fork                 → ask the user, with recommendation
implementation choice                  → decide and record
technical unknown that preserves shape → park for consultation, with working answer
```

`consult-then-build` takes the remaining technical questions into the round
with proposed defaults.

`be-ambitious` opens a brainstorm before a direction is settled. Its
questions are prose, followed where they open something up, because a list
of them is answered one for one. It asks for proof measured end to end on
real use and accepts "already deep enough", because an ambitious ask with
only a local measure is met by small wins presented as one. It beat its
sources' numbered rewrite-my-task form (Felix Rieseberg's prompt, pstack's
`/sharpen`); sessions answering every question in order would reopen that.

## Stop conditions

Entries that chain are told apart by where the turn ends:

```text
go-cli-maintain      → at its report: each finding fixed and verified, or put to the user
consult-design       → at the synthesis; the user decides what follows
consult-then-build   → at the finished build, unless the round leaves what a default cannot settle
consult-docs         → at its report after folding confirmed findings locally (no push, PR or brief sync)
peer-consult         → at one converged hybrid proposal and genuine unresolved forks, repo unchanged
peer-review          → at its report after verifying and folding confirmed fixes locally (no push, PR or sync)
implement-spec       → at the finished build
be-ambitious         → at its directions and its questions, the repository unchanged
next-milestone       → at its recommendation; the sequence and the brief change on the user's pick
closeout             → once the branch is removed, or at a failing check with the merge unpushed
review-then-closeout → at the review's report when it holds anything for the user; else as closeout
```

`consult-then-build` stops for an unresolved disagreement with the voice, a
problem the voice replaced or found unsupported, or a new fork that is
expensive to undo. A question the user left unanswered takes the agent's
default: stopping on those is the failure the snippet exists to prevent.

`next-milestone` holds its last step for the user's pick, where another
design question is built on its recommendation: a brief rewritten on a
recommendation is what the next milestone's session starts from. In a batch
under `finish-batch` the driver has it saved instead, marked as not picked yet.

`review-then-closeout` continues only when the review skill's report would
open on nothing needing the user. A finding judged foundational stops it, and
so does a design objection the session rebutted: the skill counts a rebuttal
as settled, and a merge is the wrong place to settle one unheard. Planlab's
version verifies beside the review, and a red it could not fix stops it too.

## The session board reads the opening

`claude-steps` recognises a pasted snippet by the opening of its text, its
first 80 characters, in the files its `snippets` key names: the global
config and each project snippets file listed there. It groups keys
under the labels in `claude-steps/.config/claude-steps/config.toml`, where
both are set.

- **A reworded opening** drops the match for sessions that pasted the earlier
  text; an edit past the opening drops none.
- **A removed or renamed key** leaves its old name in a label, where it
  matches nothing.
- **A project's file** is read only once it is named there, and a paste is a
  step only under a label that lists its key: add a project's file and its
  keys together.
- **A key in more than one file** is one key to the board, recognised by
  either file's opening and listed under its label once.
- **A slash-led snippet** arrives one of two ways, and the snippet does not
  choose which. As its command, it is seen as the skill's run as well as the
  paste. Wrapped by Claude Code as pasted text, the command does not run and
  the model calls the skill itself. The board shows the paste either way.
- **Each machine's board** reads that machine's copy of a project's file.
