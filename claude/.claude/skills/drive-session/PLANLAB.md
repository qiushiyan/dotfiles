# Driving planlab sessions

Most drives are planlab batches: several `planlab-ai/main` sessions taken
from onboarding through a polished PR, its merge and release, and the
closeout. When the user names the sessions or their work, drive those; when
they ask what the next batch should work on, follow
[`PLANLAB-NEXT-BATCH.md`](PLANLAB-NEXT-BATCH.md) first.

## The design checkpoint

Show all unsettled designs together once every session reaches this
checkpoint. Build on recommendations. Hold a merge while its design questions remain open.
A rare rebuild costs less than parking overnight. Skip settled designs.

After onboarding, send each unsettled session the same design stage:

```bash
drive send summary-decisions@… --snippet consult-design   # astra and fable settle the design; it ends with its decisions
drive send summary-decisions@… --snippet spike-check      # next, where the design rests on an assumption reading cannot settle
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
then send the session on, by your call on a spec (`session-pipeline.md` §
Choosing the path):

```bash
drive record ask summary-decisions --question '…' --recommendation '…' --if-unanswered 'It builds as recommended; the merge waits for your answer.'
drive send summary-decisions@… '/write-spec Go with your recommendations. I answer the design questions before the merge.'   # spec: then /compact, then implement-spec
# Without a spec send the build message in SKILL.md § Sending.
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
- **Decisions** reach the user on one combined board, each with your
  recommendation.
- **A changeability or internal-CLI session** is told, in its start note or
  after its opening prompt, to read how coding agents have fared in that
  area in recent sessions before it designs (the steering lesson § Checking
  it has the read).
- **Work the user hands you** starts a new session in its own worktree.
  Planlab sessions open in a Rex session of their own, apart from other
  projects.

## Who can be hurt decides what you ask

Before directing Planlab work, apply the owner's personal Planlab scope,
Bench and workspace rules to the driver and its sessions, even overnight.
If missing, run `cd ~/dev/planlab/main && ~/.local/bin/planlab-overlay --context`
in a subshell. If unavailable, hold production and workspace actions and
tell the user. Use the private file's per-region approval inboxes even when
a snippet names only EU.

Run these and report them:

- **Production reads** include Backstage and read-only SQL.
- **Internal systems:** create, rename and sync briefs.
- **Clean up review branches** (`pr-<N>-review`) in main after merge.
- **Bench and PRs.** Apply the personal overlay's tracking rules. Record
  facts within the work's scope. Ask before creating obligations for people
  or disclosing sensitive information. Leave the verifier unnamed.

  | Situation | Driver's call |
  |---|---|
  | A release is waiting on EU checks | Post the verified status and next check on the PR. |
  | A related defect needs tracking | Check for duplicates and file a factual, unassigned card. |
  | Someone else's work overlaps | Link the evidence. Leave their status and priority alone. |
  | A teammate alone can grant access | Draft the request and wait for permission to send it. |
  | A card has private customer rows | Flag it privately. Keep rows out of comments. Leave deletion to the user. |

- **Approve a teammate's reworked PR** as the user after its strategic review
  folds, never before.
- **Release migration gate** (§ Who decides): check `pl-check-deployed` first
  in case a teammate's release shipped it; otherwise override and report what
  it covered.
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

Every PR gets a strategic review once its code review is handled (stage 9),
unless the build session's report opts out on stage 9's terms and its diff
bears them out. The review session has read the whole change, so it folds
the findings in and merges when directed. Before closing the builder check
its recap for corrections or work still tied to its session (SKILL.md § Report). It opens on the default model. Merging and releasing are
yours unless the user says "hold merges":

```bash
drive send summary-decisions@… --snippet strategic-review-brief   # replies with the review's opening line
drive open sr-summary-decisions --dir ~/dev/planlab/main --goal 'Review #9531 before it merges: where its design or evidence could be wrong.' '/strategic-review 9531 @<the brief file>'
# opt-in variants on that open: add --cli neon (Neon), or --model fable / --effort xhigh (Claude)
drive send summary-decisions@… --snippet recap
drive close summary-decisions@… --asks-to sr-summary-decisions    # once clear, transfer asks and keep the worktree through merge
drive send sr-summary-decisions@… 'Fold all in, minors included, and leave F3 for me. I agree with your recommendations; I answer F4 before the merge.'   # on its report: F3 has no recommendation, F4 is asked
drive send sr-summary-decisions@… "F3: <the user's answer>. Fold it in."   # the finding left for the user
drive send sr-summary-decisions@… --snippet merge-when-ready --hold release "Its one red check is the advisory every branch fails. If #9531's merged record has no marker for its owed read, add one on develop in a docs PR and merge it."
drive send sr-summary-decisions@… --snippet recap
```

- **A planned session's done-when is the bar for its merge step:** the
  checks its design settled, on its record, or its note's where the design
  moved none. Send it back once for a settled check its report shows no
  verdict for. A check dropped or swapped after its design goes to the user
  as a design question, with what the old check showed.
- Once the stages the pipeline doc's § Who decides lists have run,
  `merge-when-ready` merges and closes out, releasing (or confirming a
  release in flight shipped it) and taking a migration gate as above. Send
  it by its key with `--hold release`, so no other session releases at
  once, and put what the session should know after the key; a hand-written
  merge step, and the `closeout` key for a PR merged elsewhere, need the
  same hold.
  PRs that touch the same code merge one after another.
- **Paused releases and cutovers:** during a release freeze or while a
  multi-PR migration cutover is paused, hold merges for PRs that touch the
  cutover or cannot safely sit behind it (post a waiting PR comment and
  park with `--until` or on the cutover's ask). Unrelated PRs may still
  merge into `develop` unless the user held all merges: send `--snippet
  merge-when-ready --hold release` with explicit trailing text telling the
  session to squash-merge to `develop`, skip the production release and
  post-deploy closeout (`pl-closeout`), post a waiting PR comment, and stop
  (park until the freeze lifts).
- A PR that skipped its review merges from its builder. A PR whose session
  is gone gets a new session for its merge, so the merge runs where its
  checks and its report are.
- **Red checks that are not the PR's:** when the failing tests also fail on
  develop, or sit in files the branch did not touch, the merge step says so
  and has the session attach the `emergency-merge` label and merge, with no
  ask, since `pl-land` stops at a red check it did not cause. Name the tests
  under **Done without asking**.
- **A docs pass runs before every merge**, the emergency merge included.
- **Owed reads and gated checks** run as soon as there is enough data, not
  at their deadline; when clean, go straight on to the merge.
- **The fold step names what waits for the user** (stage 9): that holds the
  merge, and the rest folds meanwhile. The fold counts toward the code
  review's churn budget, so the merge step after it adds `If the review stops
  on churn, that's my fold: continue with --churn-ok.`
- **A builder that stops on churn before its strategic review** goes to the
  review, not to the user: open it, and have the builder's brief say where
  the fixes kept landing.
- **A read owed after the merge** closes its session once it is a marker on
  develop (`pl-loopy-handoff/BINDINGS.md` § Owed reads), as the merge
  step's message asks: a PR comment alone reminds nobody.
- **A session left waiting** on people or a release posts a PR comment: what
  is left, what it waits on, and how to finish.
- **A merged milestone with more to come, unless finishing this batch.** after the
  session that merged it has given its `recap`, send it `next-milestone`,
  record its recommendation as an ask and park it on that ask. The ask waits
  for the user's pick, with no brief rewritten on the recommendation alone.
  When the pick is the planned milestone, close the session and open the
  next one from the brief as it stands. Otherwise send the pick back with
  where its edits go: the brief in the handoffs repository, and the sequence
  doc in a worktree of its own, as a docs PR it merges once green. Then
  close it and open the next milestone's session from that brief.
