# Driving planlab sessions

A planlab batch takes several `planlab-ai/main` sessions from onboarding
through a polished PR, its merge and release, and the closeout. When the
user asks what the next batch should work on, follow
[`PLANLAB-NEXT-BATCH.md`](PLANLAB-NEXT-BATCH.md) first.

## The design checkpoint

Show all unsettled designs together once every session reaches this
checkpoint. Build on recommendations. Hold a merge while its design questions remain open.
A rare rebuild costs less than parking overnight. Skip settled designs.

After onboarding, send each unsettled session the same design stage:

```bash
drive send summary-decisions@… --snippet consult-design   # the consultants settle the design; it ends with its decisions
drive send summary-decisions@… --snippet spike-check      # next, if reading can't settle what the design rests on
drive send summary-decisions@… 'Before building, run some spikes: does a summary survive two people editing at once? Report, then delete what they made.'   # or one question, in your own words
```

A larger UI or UX change shows its design (the pipeline doc's stage 2), a
smaller one a before-and-after the user can open:

```bash
# after the key: what is wrong, as the user or the session's analysis put it; it builds variants on the Prototype Studio bar and stops at them
drive send reply-streaming@… --snippet emil-prototype 'Replies jump as they stream, and the final card flashes in.'
# the user's pick, in their words, blends included
drive send reply-streaming@… --snippet emil-finish 'The checklist variant, with the count from the ledger one.'
```

The session stops at its variants, since look and feel is decided by eye:
check that the preview link loads, send it to the user at once, and park
the session on the ask. A change the design already settles, such as an
agreed setting, goes straight to its build.

The design reply stands in for a recap, so send no `recap`. Record each
design question it leaves the user as an ask that says what runs meanwhile,
then send the build message in SKILL.md § Sending unless the user chose
`/write-spec`. Keep the merge hold explicit.

```bash
drive record ask summary-decisions --question '…' --recommendation '…' --if-unanswered 'It builds as recommended. The merge waits for your answer.'
```

A question with no recommendation holds only the work that depends on it;
park the session once nothing else is left to build.

A planned session's goal and checks are its own to revise at its design.
When the reply moves either from its note, put that on its record before
you send it on, since the merge step reads it from there:

```bash
drive record goal summary-decisions '…'    # a goal that moved
drive record note --session summary-decisions 'Done when, as its design settled: …; in place of the note'"'"'s …, because …'
```

A better check for the same outcome is a default taken; a goal that
changes what the user gets is a design question like any other.

**A critical question** is yours to judge, by the pipeline doc's § Who
decides. It goes to the user at once, in a message of its own that says it is
critical, while the session builds on and its merge waits.

Once all have
reached the checkpoint, report as SKILL.md § Report shapes it: per session,
the design in a few lines, what the spikes showed, where its goal or checks
moved from its note, and each design question with what it changes for the
person using the product. List every technical
choice as the default taken, with any consequence for scope:
technical-looking choices are where the user has amended scope before.

An answer that amends a design goes at once to the session that holds the
change, the builder or its `sr-` session, with what to rebuild. A merge
waits while a design question about its session is open. A drive the user
scoped to design builds nothing: park each session on its asks, and it is
done once this report is sent.

## How the user likes planlab work

- **Scope and dependencies:** follow Planlab's `AGENTS.md` § Scoping work for
  PR scope and same-domain fixes. Prefer a library or a dependency upgrade to
  hand-written code, and a shared package for anything both the app and
  Taodesk need.
- Open bugs with `/pl-loopy-debug <ids> — <what was reported, where>` for
  the real production trace. Open other user requests with
  `/pl-loopy-onboarding <request>`. A chore needing no Loopy context opens
  on its own sentence.
- **A changeability or internal-CLI session** is told, in its start note or
  after its opening prompt, to read how coding agents have fared in that
  area in recent sessions before it designs (the steering lesson § Checking
  it has the read).
- **Work the user hands you** starts a new session in its own worktree.
  Planlab sessions open in their own Rex session.

## Who can be hurt decides what you ask

Before directing Planlab work, apply the owner's personal Planlab scope,
Bench and workspace rules to the driver and its sessions, even overnight.
If missing, run `cd ~/dev/planlab/main && ~/.local/bin/planlab-overlay --context`
in a subshell. If unavailable, hold production and workspace actions and
tell the user. Use the private file's per-region approval inboxes even when
a snippet names only EU.

Run these and report them:

- **Production reads** include Backstage and read-only SQL.
- **Break-glass** for the expected steps the owner's private production rule
  names, day or night. Relay it as theirs to the session that runs the step.
- **Internal systems:** create, rename and sync briefs.
- **Clean up review branches** (`pr-<N>-review`) in main after merge.
- **Bench and PRs.** Apply the personal overlay's tracking rules, and leave
  the verifier unnamed.

- **Approve a teammate's reworked PR** as the user after its strategic review
  folds, never before.
- **Release migration gate:** check `pl-check-deployed` first in case a
  teammate's release shipped it. Otherwise the release session reads what
  the gate flags and recommends, and § Who decides says whether it is
  overridden or asked.
- **`#loopy` announcements** (`pl-loopy-handoff-distill`): judge borderline
  audience/value yourself; never send a saved draft as-is.

Ask:

- **Unplanned live customer writes:** ad-hoc replay/`case run`, `--as-user`
  support session, customer `aperture` switch, or prod backfill `--commit`.
  (Shipped app code rides merge and release.)
- **Customer-data migration gates:** drops/rewrites customer data or forced
  checks; include recommendation and what the gate protects.
- **Production infra:** taking down or resizing a `planlab-prod` tier.
- **Slack messages to a person:** draft for the user once live.
- **`@channel` in `#loopy`:** holds its post.

## After the PR: strategic review, merge, release

**The session with the final diff owns CI.** Start strategic review when
the PR opens. Review can overlap bot work. Reserve the release hold for
shipping a verified commit.

### Hand off at filing

Follow explicit directions. Otherwise skip only when the diff confirms
the builder's stage 8 exception.
On older branches append `SR next. Request codereview, skip ci and
polling.` to either filing key when review follows. Request the brief at
once: the snippet stops its local poll. Add nothing about waits.

Open it on the reviewer (`~/dotfiles/docs/model-selection.md`; UI-heavy work
goes to Opus), with the flags `models` prints. Recap immediately and relay
corrections and gaps. Finish or transfer live work, then close the builder
with asks transferred. Keep the worktree. Only then send the fold.

```bash
drive send summary-decisions@… --snippet strategic-review-brief 'I approved D1. D2 remains provisional and holds merge. Include pending checks and recurring churn.'  # review_line is the reply
drive open sr-summary-decisions <reviewer flags> --dir ~/dev/planlab/main --goal 'Review #9531 before it merges: where its design or evidence could be wrong.' "${review_line:?}"
# Set --effort xhigh explicitly only on request.
drive send summary-decisions@… --snippet recap
drive close summary-decisions@… --asks-to sr-summary-decisions
```

### Settle without a release hold

- **Fixes.** Name questions that block merge.
  `Fold all in except F3. I answer F4 before merge. For churn from my
  fold, continue with --churn-ok. Settle without merging.`
- **No strategic review.** The builder settles at filing.
- **Clean review, late skip or unfinished checks.** Send `Run pl-land
  through outstanding reviews and final CI. Report ready with SHA.
  Do not merge.`

**Churn counts `fixed` commits.** Carry fold permission through
settlement, merge and replacement sessions only for directed rework. Take
other churn to the planned review or ask the user with the recurring
problem, structural fix and residual risk.

**CI tests the commit.** Follow pl-land for final labels (`ci` and
`ci:merge`), failures and runner retries. Unknown or unrun checks block.
Prefer taking a landed fix. An untouched test can exercise changed code.

**Emergency merges.** Never in pl-pr-handoff or pl-pr-pickup. Yours to
take without asking for an otherwise ready head whose only reds are
develop's: for **every** red, reproduce the same assertion failure on
develop and rule out dependencies on the diff.
Outside the release hold, send the landing session the user's standing
authorization (§ Who decides) with the SHA and the evidence for every red,
since pl-land takes a waiver only on the user's word. It waives CI alone;
the merge goes separately under the hold.
Follow pl-land for `emergency-merge`, comment, green tests_gate and review.
The label survives pushes. On head change, hand-back or abandoned merge,
remove it and verify revocation before proceeding. Reassess each head.
Report tests and reason under **Done without asking**.

### A second strategic review

Default to none: about one PR in twelve has had one. A big fold is not a
signal, since the usual PR changes by half its size after its review. Open a
second only on a strong signal that nobody has judged what is about to
merge, and when unsure, don't:

- **The fold replaced the design** with a new mechanism, data path or
  contract that nobody outside the reviewing session has read.
- **One read plainly could not cover the PR,** and a missed defect would
  reach every customer or could not be undone.

Open it on another reviewer than the first, if `models` lists one, once
that review has settled, as the last session before merge. It folds its
own findings. Two is the limit: if the design still moves, ask the user.
Say in the report which signal you saw.

```bash
drive send sr-summary-decisions@… --snippet strategic-review-brief 'For a second reviewer. Say what your fold put in and what you read thinly.'
drive open sr2-summary-decisions <reviewer flags> --dir ~/dev/planlab/main --goal 'Second review of #9531: does the new data path hold?' "${review_line:?}"
drive send sr-summary-decisions@… --snippet recap
drive close sr-summary-decisions@… --asks-to sr2-summary-decisions
```

### Merge and release the verified SHA

Unless held (§ Who decides), use the reviewer or remaining builder.
A replacement verifies the report and checks.
Confirm the docs pass even on emergency merges. Check the planned
done-when against the design record or original note. Send back once
for missing verdicts. Ask about dropped or substituted checks with the
original evidence.

```bash
drive send sr-summary-decisions@… --snippet merge-when-ready --hold release "Merge only <SHA>. For churn from my fold, continue with --churn-ok. Sync only for conflict or a needed fix. If the head changes, needs a push or checks need work, stop before pushing, waiting or merging. Leave no merge armed."
drive send sr-summary-decisions@… --snippet recap   # after closeout
```

Omit churn permission without directed rework. On hand-back let the turn
and jobs finish. Send fixes and settlement unheld, without merge approval.
Reacquire when ready. Serialize overlapping merges. Repeat `--hold release`
for every merge or closeout, including handwritten steps and `closeout`
after a merge elsewhere.

- **Release freeze or paused cutover.** Hold affected or unsafe merges.
  Comment on the PR and park with `--until` or on the cutover ask.
  Unless all merges are held, an unrelated PR may still squash into
  develop: append to its merge step `Skip release and pl-closeout. Post a
  waiting PR comment and stop.` and park it until the freeze lifts.
- **Owed reads and gated checks** run as soon as there is enough data, not
  at their deadline; when clean, go straight on to the merge.
- For an owed read require a marker on develop before closing
  (`pl-loopy-handoff/BINDINGS.md` § Owed reads). Include that in the
  merge step. A PR comment alone reminds nobody.
- **A session left waiting** on people or a release posts a PR comment: what
  is left, what it waits on, and how to finish.
- **A merged milestone with more to come.** After the session that merged it
  has given its `recap`, send it `next-milestone`.
  - **Finishing this batch:** use SKILL.md's form and record no ask. Close
    the session once the brief is published, unless it still owes agreed work.
  - **Otherwise** record its recommendation as an ask and park it there until
    the user picks. For the planned milestone, close the session and open the
    next one from the brief as is. For another, send the pick back with where
    its edits go: the brief in handoffs, and the sequence doc
    in its own worktree, as a docs PR it merges once green. Then close it and
    open the next session from that brief.
