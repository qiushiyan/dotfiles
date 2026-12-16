# handoff — evidence log

Earlier passes (the gate, the pickup gates, the At-pickup claim format) are
recorded in `~/dev/brief/EVIDENCE.md`, beside the engine this skill drives.

## 2026-10-29 — plain sentences, and what the CLI already holds

**Ask.** The user approved rewriting the over-budget skills after the tstack
refactor (prompt-engineering, 2026-10-28).

**Usage since 09-01** (obelisk, both machines; typed `/handoff` and
`/distill-handoffs`, self excluded): 8 typed forward handoffs (mini 2, mac 6)
and 9 continuation-mode runs, all from the steward (mac, 09-06 → 09-07). No
next user turn corrected a brief. Most sessions end at the report. `brief
check` ran 1–6 times per handoff, so writers fix flagged heads in a loop
rather than writing them right first. Nothing measured shows which body
rules a writer skips.

**Changed.** Body 3,209 → 2,329 words; average sentence 32.6 → 20.6 words;
em-dashes 78 → 2. Same sections, numbers and anchors: `brief new --help`
cites "§4", distill-handoffs cites § 4, the steward's `compact` invokes
continuation mode and relies on "the invocation's arguments".
- The At-pickup shape block is gone. `brief new` scaffolds those slots.
  The parity read (10-29) found `brief check` passes a scaffold whose claim
  and approach still read TODO, and that the scaffold pre-fills `none` for
  forks and gates. So the body now says each slot needs an answer and each
  `none` is a claim that you looked; the cheaper home is `brief check`
  refusing TODO in `## At pickup`, not yet built.
- The `blocked-by`/`collides-with` "always answered" lines are gone. `brief
  check` errors on a missing `collides-with` when siblings exist and on a
  missing required field.
- `pickup/build.md`, `pickup/design.md` and `SLUG-NAMING.md` are unchanged.
  They are the pickup contract the 09-04 pass measured.

**Deletions to watch** (author's own parity read; no independent reader was
available to this pass):
- "Neither gate skips the consult; a brief whose question the checks already
  answered closes instead; `build` only narrows what it asks." It returns if a
  writer picks `build` to avoid a consult, or the next pickup asks whether a
  build brief needs one.
- The description of what `/distill-handoffs` deletes (`<branch>` or
  `review-<branch>`, within the branch's domain). It returns if a user asks
  what the printed command will touch.
- "the sweep may flip `pickup:`", and "a project skill wrapping this one may
  bind the slug to its vocabulary". Both are facts about other skills. Either
  returns if a writer contradicts the wrapper.

**Untested.** No eval case. No failure was found to replay, and writing a
brief needs the brief CLI and a handoff folder, which the rig does not
isolate. **Next pass compares** `brief check` rounds per handoff (1–6 now)
and any correction after a handoff report.

## 2026-12-12 — is the brief format too heavy? (assessment, no text changed)

Session `c4b4f7a4` (mini2), at the owner's ask: what a good brief says, what
format it takes, how it is written. Outcome scored: the design a fresh session
writes after its pickup, since the owner counts that and not corrections.
Ledger, dossiers, keys, arms and every verdict:
`~/dev/agent-experiments/runs/brief-exp-2026-12-11/` on mini2 (`LEDGER.md` first).

**Method.** Nine real planlab handoffs replayed at their pickup commit, six to
explore and three held out, with rules registered before the held-out runs. Real writer sessions forked at the ask and
made to write under each instruction. Designs compared blind by Opus and Neon
in both orders. A share is how often the first-named was preferred.

| question | exploring | held out | verdict |
|---|---|---|---|
| real brief over the goal line alone | .51 | .83 (Neon judge) | a brief helps, not always: lane .06, taodesk .16 |
| free-form letter over today's format | .47 | .43 alone, .27 with both checked | not adopted |
| a fresh reader checks the brief before filing | .49 (Neon judge, over the letter) | .43 | not adopted for designs |
| drop claims and approach, keep the forks | .64 | .38 (Neon readers) | not adopted |
| no pickup gate | .69 | .14 (Neon readers) | gate kept |

**What held.**
- A brief passes on what it states and lowers what the reader finds alone:
  facts the brief carried reached the design .87 with it and .62 without;
  facts only reading finds, .58 and .79. The same with no gate (.89, .54).
- So a false or narrow statement costs most. Lane built on a count of 11
  sessions (really 5); taodesk told a general need as one person's demo.
- The check cut false beliefs stated as fact, 1.94 to 1.22 a brief held out
  (letter: 1.94 to 1.14), for 3 to 6 minutes. Better designs did not follow.
- The claim slots do not stop a false claim: one was stated as fact in 12 of
  12 gradings under this format.
- Mining since 11-01: 24 of 80 writers hit `goal: mixes an inline value with
  list items`; no user turn called a brief long or field-heavy.

**Limits.** Three held-out episodes, two drafts each: one design choice swings
an episode. The held-out gate and forks tests read with Neon, the exploring
ones with Opus, so family and episode change together. Head fields were not
tested alone. Designs, not merged PRs.

**Open comparison.** Repeat forks and no-gate with Opus readers on at least
five new episodes before cutting either; .55 or above reopens the cut.

## 2026-12-16 — keep the design gate after a decision brief trial

A reader who remembers the product should be able to decide from the
opening. In 29 recent Planlab replies the median decision section began
after 1,259 words. Tested a short product refresher, recommendation and
scenario for each choice before the technical case. Kept design.md
unchanged. Neither arm included the live Planlab overlay, which asks for
scenarios in the existing decision section. Their interaction is untested.

Six historical briefs, one Opus 5.5 run per gate and brief, identical
follow-up asking for the design before consult, one Neon high grade each.
All 12 read the assigned gate. The median words before Decisions fell
from 1,272 to 308. The original passed 31 of 53 checks, the variant 24.
Each failed 20. Seven passes became unresolved, including conditional
checks, and three checks changed each way among those decided in both.
These are single draws. The change in ordering is clear. Equivalent
design quality is unproven.

The predeclared veto covered a credible loss in a paired answer. The
trial also moved the recommendation, dropped the framing verdict and
relaxed the completion check. It cannot isolate the effect of ordering
or rule out run variance. The revised benchmark design dropped unpaired
samples without showing enough would remain for a verdict. The original planned equal histories and a timing check.
Both versions also reduced an owner decision to one demo. A concrete
scenario still needs the full scope of the original choice.

Local evidence in agent-experiments runs/decision-brief-1216-b/findings.md
includes disputed grades. Next compare the same saved analysis with
only the decisions moved up, using cold readers on actual clarification
cases. Reopen the gate only if choices become easier to answer and fresh
paired designs preserve the material constraints. Check the next three
real pickups for duplicate decisions or a scenario narrowing a choice.
If either occurs, defer to the gate for that format. The earlier comparison
about cutting the gate remains separate.

## 2026-12-16 — make section 7 stand alone

Moving the decisions up in ten saved replies improved two Neon readings
and worsened one. All four replies that had drawn clarification requests
tied. Keep the order. The follow-up Opus design runs did not start.

On those four real questions, readers given just the decision recovered
10/20 points. Adding the relevant facts and consequences gave 20/20.
An example with the same facts gave 18/20. Both additions passed all
four cases when allowed one omission. Keep examples optional. For
instance, explain why a missed declaration can pass a consistency check
when both lists omit the same item, and what fails for the user on retry.

Both studies used one Neon draw per case and condition. The additions
were written knowing the questions. Whether fresh writers anticipate
them, preserve design quality or save the user reading time is untested.
For the next comparison, withhold the follow-up from writers and use it
to grade section 7 alongside the full design. Private results on mini2
in agent-experiments under `runs/pickup-order-1216/findings.md` and
`runs/pickup-scenarios-1216/findings.md`.
