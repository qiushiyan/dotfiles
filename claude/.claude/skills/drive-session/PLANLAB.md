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

**Start strategic review at filing** unless the diff confirms the
builder’s stage 9 exception. Explicit user direction wins. On older branches append
`SR next. Request codereview, file without ci or polling.` to either
filing key when applicable. Already waiting? Stop local polling, leave
remote jobs running and request the brief now.

Open read-only on the default model. Recap immediately, relay corrections
and gaps, transfer asks and close per SKILL.md § Each step. Keep the
worktree. Finish or transfer outstanding work before edits. Name user
questions on the fold and hold the merge for answers.

```bash
drive send summary-decisions@… --snippet strategic-review-brief 'Include pending checks and where any churn recurred.'
drive open sr-summary-decisions --dir ~/dev/planlab/main --goal 'Review #9531 before it merges: where its design or evidence could be wrong.' '/strategic-review 9531 @<the brief file>'
# opt-in variants: --cli neon (Neon), or --model fable / --effort xhigh (Claude)
drive send summary-decisions@… --snippet recap
drive close summary-decisions@… --asks-to sr-summary-decisions
drive send sr-summary-decisions@… 'Fold all in except F3. I answer F4 before merge. Continue through churn from my fold with --churn-ok. Settle without merging.'
```

**Settle without a hold.** The fold or no-SR builder runs pl-land.
After a clean report or later skip, send `Run pl-land through outstanding
bot work and final CI. Report ready with SHA. Do not merge.` Follow its
label rules (`ci` and `ci:merge` on the final head). Carry directed-rework
churn permission on each fold, settlement and merge, including replacement
sessions. Append `Continue through my fold's churn with --churn-ok.`
only where it applies. Take other churn to strategic review if due,
otherwise ask with the recurring class, structural fix and residual risk.

**Merge and release** unless held by the user. Once ready and cleared
below, include these overrides even on older branches:

```bash
drive send sr-summary-decisions@… --snippet merge-when-ready --hold release "Merge only <SHA>. Sync only for conflict or a needed fix. If a push is needed, the head changes or checks need work, stop before merging or starting any wait. Leave no merge armed."
drive send sr-summary-decisions@… --snippet recap   # after closeout
```

On hand-back let the held turn and jobs finish. Send fixes and settlement
unheld, explicitly without merge. Reacquire on readiness.

- Follow § Who decides. Serialize overlapping merges. Re-pass `--hold
  release` for every merge or closeout, including handwritten steps
  and `closeout` after a merge elsewhere.
- Verify the planned done-when against the design record (otherwise the
  note). Send back once for missing verdicts. Ask about dropped or
  substituted checks with the original evidence.
- **Paused releases and cutovers:** during a release freeze or while a
  multi-PR migration cutover is paused, hold merges for PRs that touch the
  cutover or cannot safely sit behind it (post a waiting PR comment and
  park with `--until` or on the cutover's ask). Unrelated PRs may still
  merge into `develop` unless the user held all merges: send `--snippet
  merge-when-ready --hold release` with explicit trailing text telling the
  session to squash-merge to `develop`, skip the production release and
  post-deploy closeout (`pl-closeout`), post a waiting PR comment, and stop
  (park until the freeze lifts).
- Merge from the reviewer, otherwise the builder. Replace a lost session
  with one that verifies the checks and report.
- **Red CI.** Follow pl-land, including retries for runner faults. Time,
  churn and untouched files prove nothing. Use the driver's standing
  emergency instruction only when **every** red reproduces the same
  failing assertion on develop, no dependency reaches the change and all
  relevant checks passed. Unknown or unrun checks block. Prefer picking
  up a landed fix. Where pl-land permits, explicitly request the waiver
  once otherwise cleared, outside the hold. Apply `emergency-merge`,
  comment the evidence, await green tests_gate and recheck review.
  The label persists across pushes. On head change, hand-back or abandoned
  merge remove it and confirm revocation before further work. Reassess
  each head. Report tests and reason under **Done without asking**.
- **A docs pass runs before every merge**, the emergency merge included.
- **Owed reads and gated checks** run as soon as there is enough data, not
  at their deadline; when clean, go straight on to the merge.
- For an owed read require a marker on develop before closing
  (`pl-loopy-handoff/BINDINGS.md` § Owed reads). Include that in the
  merge step. A PR comment alone reminds nobody.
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
