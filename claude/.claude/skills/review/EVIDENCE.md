# review + consult — evidence log

One entry per mining pass over the sessions that ran these skills; counts are
written so the next pass can re-run them. The two skills share a log because
their briefs, dispatch, and reports are one workflow.

## Decisions that stand

- One review judges outcome, structure and implementation. A fresh reader
  gets evidence and the range. A returning consultant checks agreements.
  Record prior checks truthfully and reopen them on counterexamples
  (09-14, 12-16, 12-21).
- Follow changed contracts into other consumers and agent surfaces. Check
  what fails on revert and whether the test runs at the gate. Retain finding
  classes and commit attribution (10-07, 12-21).
- The fresh reader is the first on `models.toml`'s review list from another
  provider than the author. It was Fable when none was named (12-22, the
  user's word; [the models entry](../consult/EVIDENCE.md)).
- Verify, pin and fix confirmed defects including minors. Keep milestone
  tenets, build recommended small ideas separately within authority, and
  lead the report with decisions the user owns (09-14, 09-15, 11-05).
  See [design](DESIGN.md) and [consult evidence](../consult/EVIDENCE.md).

## Open comparisons

1. Replay the next independent case where an unchanged caller reinterprets
   a result. Compare opening that caller and reporting the confirmed
   consequence with the archived brief on the same revision. Baseline
   3/3 archived and 1/3 mechanically shortened on one Astra case. If the
   new version misses twice in three draws and the archive catches twice,
   restore the missing dependency context and rerun before further cuts.
   Without a new case, keep this as a regression check only.
2. In the next ten substantive rounds inspect confirmed defects for a
   deciding test or a specific reason it cannot run, plus follow-up after
   fixes. Previously 120/133 collecting sessions ran tests and 79/133 had
   round two (10-29). Those counts cannot prove a finding was pinned.
   A confirmed serious defect closed without verification warrants a replay
   of the lead’s decision and a correction there.

3. In the next ten rounds whose brief carried the caller list, count the
   listed calls and the confirmed findings that sit in one. If none does in
   ten, or readers spend the round walking a list past 100 calls, drop the
   script and its line in the brief. After seven lists (12-23), two reviews
   had findings in listed files, so only the long-list half is still open.
4. Of the next ten PRs reviewed under the 12-21 text, count those where the
   first strategic review still finds a critical. Baseline 12 of 28 before,
   2 of 7 so far. If more than half do, read what the in-session readers
   were asked on those PRs before changing the brief again.

Retired on 12-21. Mode counts, mandatory slots and goal-only reports no
longer apply. The old tenet, ideas, scope and report measures remain in
their dated entries for investigating regressions.

## 2026-09-14 — the modes, the briefs, and the report

Session `cecd2be9`; ledger `review-consult-frictions.md` in its scratchpad
(predicates, receipts, saved query results `r1.json` … `r9.json`). The
2026-09-12 pass (session `4c5605d8`) covered dispatch mechanics and shipped
envoy 0.6.0; this pass covered what the briefs carry and what comes back.

**Corpus.** Invocation = user row, not meta, not sidechain, not a continuation
summary, carrying `<command-name>/review</command-name>` (or `/consult`) or
the SKILL.md path. Claude-hosted: review 335 invocations / 255 sessions
(2026-07-08 → 09-14), consult 250 / 214 (07-04 → 09-14). Codex-hosted since
08-18 (`source='codex'`, `$review`/`$consult` or the path, brief titles
excluded): review 4 rows / 3 sessions, consult 5 / 4 — the first query
excluded these and the consult voice caught it. Mode word = regex over the
args (quick `\bquick\b|快速|小改`, goal `\bgoal\b|\bgold\b`, full
`\bfull\b|\bful\b`). Steward-driven invocations excluded (4). Briefs read: 5
review and 11 consult briefs surviving in scratchpads (09-11 → 09-14) and
every `prompt.md`/`result.md` under `~/.local/state/envoy/jobs` (11 projects).

| finding | evidence and limits | verdict / layer |
|---|---|---|
| `quick` unused after its launch week | 7 human-typed asks, 6 in 08-18 → 08-22; one assistant-selected use since (`codex:01a09f78…`, job `itell-b8fe3e69/pr313-review-r1`, 09-14). The user's 08-18 ask (`8b472a5b`) that even quick check whether green means anything is the lens it uniquely carried. | retired; the revert-test lens moved into full's Evaluate and, scoped, into goal's. Instructions. |
| `goal` used as the default cold read, not the closing read it was designed as | 51 goal rounds / 46 sessions since 08-18; 31 with no prior review dispatch. Hosts filled the mandatory covered-ground section with consults, bots and suites (`d091b53c`, `89db4c19` briefs). Six host reports read: every one a "partly landed" verdict with 1–3 verified, fixed findings; no user pushback in the next turn. Quality claim rests on those six; no paired comparison with full. | goal is the cheap independent read before or after rounds; "already judged" replaces covered ground, may say "nothing", records what was examined and confers no immunity. Instructions. |
| full and goal feel the same to the user | the host's verify → fix → report loop is identical; the briefs differ in what they hand over (report and fence vs the goal alone) and in cost (full: warm + cold, 60 min, round 2 in 3 of 5 jobs since 09-12; goal: one cold voice, 45 min). The "compaction ate the mode" case (`4b65a508`) was a user re-ask (`32be242d`), withdrawn. | two modes named by what the reviewer is handed; fresh-eyes' structural lens folded into goal as a switch (`main-ca6ae1ca/review-r1` found a structural critical over 410 green tests); full always hands over the report, fence deleted when nothing outside the session settled the design. |
| consult approach briefs proposal- and probe-heavy; the "real problem" opener is ceremony | 11 briefs: 1,769–3,263 words, proposals 200–1,019 words, 6–12 numbered probes in 9 of 9 approach briefs; voices answered in order (`0b095280` r1: 8 findings ↔ 8 probes); 7 of 7 stored results open "matches your framing", 2 with a "but" the host adopted. Counter-evidence for deleting probes: `d3ce3d35` 09-10, probe 1's three-point trace overturned the host's split and the user authorized implementation two minutes after the synthesis (`8417c2ec…`, `5ad50738…`). The user asked for goal-led briefs in 5 sessions (`2db6f3a9`, `e949674d`, `abd24d95`, `4c5605d8`, `d091b53c`). | approach brief reordered: goal → constraints → reading → the voice's sketch → our position as one paragraph → areas of doubt with the few probes that can falsify; sketch-first labeled a sequencing experiment, withholding for round 2 where independence matters. Instructions. |
| syntheses and reports hand the user technical dispositions, not the decision | three expanded cases where the next user turn was the re-present snippet (`89db4c19` `deeddeef…` "Your two earlier questions stand as before"; `427df3ec` `b0f8ea75…`; `f2010548` `cf7dc567…`). 27 snippet fires in 24 of 158 sessions overall; the right denominator is reports that asked for a decision. Ranked first by the consult voice; adopted. | consult step 7 and review step 8 lead with each decision standalone in product terms, then the dispositions. Instructions. |
| the ask is stock | "codex full review" ×36, "codex goal review" ×25 in September; 150 of 250 consult asks are "agree with the direction, settle the final approach". No correction names the ask shape. | one sentence in review step 2 on what a good ask carries; the host says the pick back before writing. Instructions. |

**Consult round.** `consult-r1/codex` (job `dotfiles-4f711dad/consult-r1`,
6 min, `--allow-write` so it could query the index); brief written in the
reordered shape. Its own read was frozen before it opened the ledger. It
corrected three receipts (above), reframed the priority (report first,
probes kept where they falsify, sketch-first as an experiment), and raised
one foundational objection accepted as a reframing: nothing in the corpus
predicts a smooth implementation; authorization measures readiness to
proceed (`steward-context-usage/review-r2` said "achieved" and the user later
could not find the figure, `9544e522…`; the one-activation rollout hit a
cross-PR collision no suite ran, `e3f0fca8…`).

**Changed.** `review/SKILL.md` (two modes, ask sentence, unpinned-behaviour
verification, report contract), `review/GOAL-BRIEF.md` (already judged,
scoped revert test, structural switch, output), `review/BRIEF-TEMPLATE.md`
(fence deletable, blast radius and revert test absorbed), `QUICK-BRIEF.md` and
`FRESH-EYES-BRIEF.md` deleted, `consult/APPROACH-BRIEF.md` (reordered),
`consult/SKILL.md` (steps 2, 6, 7). Steward: planlab branch
`chore/steward-review-mode-string`, dispatch string `full, one round`, tests
green (21/21). Deferred: `docs/steward/skills.md`, `envoy/DESIGN.md`, the
provenance notes in `lessons/collaboration/review-lens.md` and `SYNTHESIS.md`.

**Next comparison.** Windows after this change. Review: mode distribution;
goal briefs whose "already judged" says "nothing" when nothing ran; the user's
next turn after a goal report (authorization vs re-present). Consult: rounds
where the voice's sketch differs from the host's position (today the opener
differs in 2 of 7); probe count per brief (today 6–12); brief words (today
1,769–3,263); deltas the host adopts per round. Follow the chain rather than
the brief: the user's stated outcome survives into the brief; a finding
changes a decision or catches a verified defect; the host explains the
remaining choices without a re-present request; later implementation or use,
in any session, reveals nothing the round should have caught. Classify extra
rounds by cause — a returned falsifier or a planned spec round is not failed
convergence. Revise if goal rounds start returning line-level defect lists,
if consult sketches never differ from the position, or if reports grow a
decision preamble the user skips.

**Validation.** Two cold readers on the revised files, one per route, before
commit. Goal route (`/review codex goal review` after a consult, no review
round): stalled on the consult line under "already judged" handing over the
design a consult settled; found the drift bullet assuming rounds ran and step
6 applying fixes before the report that authorizes them. All three fixed.
Left as is: the full-only fan-out prose that a goal round reads past, and no
`argument-hint`. Consult route (`/consult agreeing with the general
direction, settle the final approach with codex`): found the withhold trigger
stated three ways, no precedence for user-endorsed session analysis under the
fence rule, the design-twice bar colliding with the sketch block, the planned
test case with no spec to live in, a stale trigger count, and probe guidance
duplicated between step 2 and the template. All six fixed; step 6 is the one
home of the withhold trigger. Both readers verified the envoy commands against
the CLI source. This is a read-only scenario check; no round has yet run on
the revised briefs, and the outcome measures above remain pending.

**First round on the revised briefs** (`dotfiles-4f711dad/review-r1`, goal
mode, one cold Codex voice, 2 min, range `251730b..d3feee3`). Verdict
"partly": short asks route and both report contracts hand over decisions;
independence broke on one route. Confirmed and fixed: the approach brief
listed the artifact under review in the reading list, so "consult this spec"
exposed the proposal before the sketch (the artifact now lives under "What
we propose", opened after the sketch); the goal brief's empty-history example
asserted a green suite nothing had run (a check joins the section only from
a run on record); the design doc repeated measurements the evidence log
owns. Unpinned, and the next pass's first measures: unattended completion
from a Codex host, a generated brief in which the user's goal survives and
the sketch precedes the proposal, a synthesis whose claims were verified and
whose decisions read standalone, and the consult-to-review handoff. This
round exercised the goal brief itself: the reviewer wrote its expectation
first, judged at altitude, and returned no line-level ladder.

## 2026-09-15 — tenets for the rest of a build

**Request.** The user asks a voice for "high level design and guidelines",
"tenets, principles, or guidelines for implementing the rest", and gets
implementation tips back. Asked what the industry calls the thing wanted,
and at which layer the fix belongs.

**Corpus and predicates.** Obelisk, user turns (`role='user'`,
`source='claude'`, non-meta), 2026-07-15..09-15; codex|consult|second
opinion AND advice|guidance|guideline|principle|suggestion|high-level →
220 turns / 171 sessions, nearly all briefs, cold-reader prompts, and the
`implement-spec` boilerplate. Hand-classified two independent verbatim asks,
both 2026-09-15: `b0b522b9/c3daa065` ("settle down the high level approaches
and important guidelines … phase 2 and 3") and `8e4901ad/bf5282ee` ("high
level design and guidelines for implement this"). Snippet uses:
`review-midpoint` 13 (12 Codex pastes, 2026-06-06..07-07, none since),
`respond-midpoint` 5 (..07-07), `midpoint-status` 1 (07-31).

**Observed.** The M3 brief (`consult-r3-brief.md`) asked for "the short list
a build session should hold to … each one line with the file or seam it
protects"; its own list was "real Postgres for anything that takes a lock;
harness fixtures always carry `authority` and `origin`". Codex returned ten
lines, about seven file-level. The run-state brief (`consult-r1-brief.md`)
asked for "seams touched, the invariants that must survive, the order of
slices, the tests"; Codex returned mechanics, Opus returned a seven-item
"Invariants that must survive" section, the only output matching the ask,
and only because the item happened to name the word. Neither round drew a
correction; the friction is the user's report plus the brief wording. The
retired `review-midpoint` snippet asked for "Tips" by name.

**Cause.** Instruction layer. No brief defined what a guideline is, so host
and voice wrote at the altitude the rest of the brief works at. The
milestone review had no home in the review skill after the snippet family
went dormant. Guidance returned into the conversation had no pinned home;
`compact-for-impl` preserves "the invariants the build must hold" but
nothing upstream produced them.

**Vocabulary (web, 2026-09-15).** Amazon *tenets* (take a stand, present
tense, seven at most, "unless you know better ones"); architecturally
significant decisions ("hard to make and costly to change"); Kaufman's
"accidentally load bearing" as the selection test; "guardrails" means
enforced policy in platform engineering, which is why asking for them buys
rules; arXiv 2606.22528 "Governance Decay": constraints in context obeyed at
0% violation, 30% after compaction (59% on some models), 0% when the
constraint survives the summary. Rejected "invariant" as the headline word
at the user's request; kept it inside the lesson where it is the CS term.

**Changed.** `lessons/collaboration/tenets.md` (new: the bar, tenet-or-tip
pair, provenance) and its README row. `review/BRIEF-TEMPLATE.md`: the
rest-of-the-build bullet under Evaluate and its output item, both a switch.
`review/SKILL.md`: the switch in step 3's scoping list; step 6 writes
surviving tenets into the spec beside its phases. `tabtype`: `review-midpoint`
and `respond-midpoint` deleted; `DESIGN.md` and `WORKFLOW.md` route the
milestone round to `/review`. In a second commit at the user's request:
`consult/APPROACH-BRIEF.md` (the tenets output item, a switch),
`consult/SKILL.md` (the route in step 2, the bar and the spec home in step
5, the synthesis line in step 7), `write-spec/SPEC-BAR.md` (the `## Tenets`
section in the spec's shape). Not changed: `midpoint-status`, left with no
skill consumer.

**Next comparison.** The first full round on a milestone with the switch
kept, starting with `feat/pipe-panel-source-and-spawn-sink` milestone 1.
Measures: the tenets section's count (seven or fewer), file names in it
(zero), whether each item names a reason, and whether the host wrote them
into the spec in the fix commit. Success is a later phase in that session,
or the next session after a compaction, citing a tenet at a decision the
spec did not cover. Revise if the section returns file-level rules again
(then the lesson's test is not doing the work and the brief needs the
tenet-or-tip pair inline), or if the host skips the spec write.

**Validation.** One cold reader on the revised template and skill, milestone
scenario on the pipe-panel worktree, read-only, before commit. It picked
full mode, kept the switch, and confirmed nothing would lead a reviewer to
file-level rules under the tenets heading. Four defects, all fixed: the
judge pass had no verdict class for tenets (step 5 now judges them by the
lesson's bar and demotes failures to findings); the first milestone had no
route because the template assumed a tenet set already existed (the set
written is the first, and step 6 names the `## Tenets` heading and the
no-fix commit case); the step-8 report contract omitted the tenets; the
switch was stated in three places (the template comment cut). Also
generalised the lesson's avoid example away from the module under review.
A second cold reader on the consult route (approach mode, "settle the
approaches and the tenets for phases 2 and 3") picked the mode, kept the
item, wrote tenets to the spec, and found the two skills judging tenets
identically. Fixed from its report: the tenets item had no skip (fewer is
the norm); consult's spec write did not say create-or-revise with struck
tenets kept; the spec bar implied a list position instead of "next to the
phases". Left as is: envoy's refusal of a reused round name when a project
already consumed `consult-r1` is a pre-existing gap in step 3, out of this
pass's scope; `write-spec/SKILL.md` names no tenets, since the spec bar it
reads before writing does. A prompt-engineering revision pass over the six model-facing surfaces
then cut the tenet definition from four echoes back to the lesson and the
two brief items, removed a negation-carried clause and an unearned
"committed" claim in consult step 5, and gave the review bullet the same
fewer-is-the-norm skip. No round has run on the revised briefs; the
outcome measures above are pending.

## 2026-09-22 — the data behind a change

Recorded in `../consult/EVIDENCE.md`, the 2026-09-22 entry: both brief
templates gain a `## The data behind this change` section and a method item
first in the output when the range rests on a measurement this session
produced; step 2 carries the trigger; `consult/DATA-BLOCK.md` is the one home.

## 2026-10-04 — the goal brief's expectation, asked for as output

Recorded in `../consult/EVIDENCE.md`, the 2026-10-04 entry: Claude voices
were refused by the provider (`reasoning_extraction`) on briefs that asked
for a note written first and reported verbatim. No review round was blocked
in the window (goal reviews 3 of 3 passed), but `GOAL-BRIEF.md` carried the
same construct, so it now asks for the expectation as the opening of the
answer, and step 2's description of goal mode follows.

## 2026-10-06 — where this can be better

**Request.** The user (session `d6c4a6b4`) wants each review to also return
one or two small, additive ideas — smoother use for a personal tool, fewer
ways to fail for an internal system — beside the defect review, and asked
whether that belongs in review, consult, both, or a snippet.

**Corpus and predicates.** Obelisk on both machines; envoy job store on the
mini (98 review / 60 consult results). Asks: `/review` or `/consult`
`<command-args>` since 08-01 matching
`ux|smoother|better|improve|improvement|idea|polish|nicer|friendlier|safeguard|quality of life|nice to have`.
Collects: Bash calls containing `envoy collect ` since 08-15, results
matched against `nice-to-have|quality-of-life|ergonomic|would be nicer|could
also add|consider adding|optional improvement|suggestion`. Minor tiers:
regex over each review `result.md` for the section between the minor
heading and the next unpinned/foundational/tenets heading. Ledger and raw
outputs: `review-ideas-frictions.md` in that session's scratchpad (not
durable; the predicates rebuild it).

**Observed.**
- Reviewers do not volunteer ideas. Mini store: 92 review results with a
  minor tier, 51 "none"; 12 of the 41 non-empty ones read, all defects (doc
  drift, unpinned behaviour, small bugs), no ideas. Collected results on both
  machines: the vocabulary matched 24 of ~490 review and 5 of ~325 consult
  collects, nearly all the "Minor — nice-to-have" heading itself.
- The user types the ask by hand: 16 of 536 review/consult invocations
  (15 sessions) carry the words; the clear ones are `f225f9f9` 08-05 ("perf,
  ux, bugs"), `ef59f46e` 09-02 ("best UX"), `845cfeee` 09-15 ("inspire for
  even better design"), `028e047a` 09-25 ("how to make this better"). On
  10-05 (`c056ca04`) the user wrote twin's UX ideas themselves.
- Asked-for ideas get used: `028e047a` consult-r1 (astra) proposed browsing
  earlier replies; the user answered "yes in v1" five minutes later.

**Cause.** Instruction layer. Neither brief asked for ideas, and the review
lens names additive bias as the drift to resist, so the only candidate slot
(the minor tier) filled with small defects.

**Decided with the user.** Review only, on by default in both modes, cap two
per voice, off on "no ideas" or a mechanical range. Not consult: before the
build an idea becomes spec scope, and consult already answers a UX ask
typed into it. Not a snippet: the stock asks would leave it off.

**Changed.** `BRIEF-TEMPLATE.md` and `GOAL-BRIEF.md`: a `## Where this can be
better` section after Do not flag (who uses it and when; smoother to use
and/or harder to break; the lens's additive-bias bar scoped to findings) and
its output item last. `SKILL.md`: step 3 keeps and fills it, step 5 judges
an idea by its premise and promotes a disguised defect, step 6 never builds
one unasked, step 8 closes the report with them and never counts them as
needing the user. `tabtype` `review-then-closeout` (and the gitignored
`~/dev/tabtype/.tabtype.local.toml` twin carries): ideas wait and do not stop
the closeout. The review lens is unchanged; the brief carries the run's
contract.

**Next comparison.** Review rounds after this commit: the ideas section
returned (≤2 per voice, each with moment, change, cost); ideas the user
adopts in the next turns; ideas the host built unasked (target 0); ideas
that were defects in disguise; findings per round against the window before
(attention displacement); review asks still typing "ux / make it better".
Revise if ideas crowd out findings, if the user adopts none across ten or
more rounds (then default off), or if hosts build them unasked.

**Validation.** Three cold readers, read-only, before commit: a host on
`review-then-closeout` for a personal CLI (full mode, one moderate, one
minor, two ideas of which one was a new mode); a host on `codex goal review`
for an internal webhook-retry service, plus a "no ideas" variant; and a
reviewer receiving a filled full brief for a Neovim plugin. All three placed
the section and its output correctly, built no idea, and let the closeout
run. Fixed from them: the carve-out exempted only the additive-bias bar
while the over-building bar is the one ideas collide with (all three); the
full brief had no size test, so a `--watch` mode passed as small; the goal
slot's "who and when" could name the mechanism the goal brief withholds;
"severity it earns" had no meaning in goal mode; round 2 and step 5's done
line ignored ideas; step 8's last sentence read as dropping them; the kind
of better is now chosen by what a failure costs rather than by who owns the
tool; "verdict" in the full brief; the two adjacent slots. No round has yet
run on the revised briefs; the measures above are pending.

## 2026-10-07 — what fresh strategic reviews kept finding after full rounds

**Request.** The user had started running a separate fresh-session review on
big Planlab PRs, and asked how the in-session round could do better on the
first attempt. Pass `mini:8ae01ce4`. The full record is in
`../strategic-review/EVIDENCE.md`, the skill this pass created for those
fresh-session reviews.

**Observed.**
- **The late reviews found real defects after full rounds had converged.**
  Two fresh-session reviews (PRs 8616 and 8620, 2026-10-06) ran after full
  rounds plus round 2. Pooled and verified, they found 33 and 37 real
  problems, none wrong, and the author acted on most of them.
- **What was found, by class.** One subagent classified the envoy store's 33
  Planlab full rounds (2026-09-24 → 10-06, 354 findings).
  - Model-facing findings were 10 of 354.
  - The late reviews found 7–14 model-facing problems on each PR.
  - In both PR briefs the host-written "docs outside the spec" line fenced
    bundled skills out of scope.
  - 8616's side effect on task uploads sat behind a settled foundation item.
- **Same-model voices overlap.** Two codex voices on 8620 r1 shared 7 of 11
  and 9 findings. The consult voice found an Opus+astra pair on a
  byte-identical brief (`recorded-judgments-closeout-f092ccc9/review-r1`)
  that shared about 5 of 17 and 11.
- **The replay.** PR 8616 frozen at `3386ba65e6`, the original brief on
  each model, scored blind against the late review's 32 findings.
  - Codex scored 3 hits and 1 partial; Opus scored 4 hits and 5 partials.
  - Only Opus found the duplicated read queue, the self-defeating unzip
    refusal and the `.com` withhold.
  - Codex found more real defects outside that key (8 vs 4).
- **Tests the reviewer could not run.** Every codex result read said vitest
  could not start in a read-only sandbox. The cause is configuration, not
  envoy. All 105 codex launches on the mini went through headroom to one
  account, whose `config.toml` is a standalone file without the main
  config's `sandbox_mode`, so `codex exec` falls back to read-only.
- **CI.** The 8616 tests that depend on a Git LFS fixture never ran in CI,
  and no round caught it.

**Changed.**
- **`BRIEF-TEMPLATE.md`**:
  - a **What the model is told** switch, which reads every surface a model
    sees about changed behaviour, touched or not, and treats it as product
    rather than docs, judged against the project's prompting guide by path;
  - **blast radius** reaches consumers outside the feature and reports
    them as `scope`, fixed by narrowing reach rather than reversing a
    settled decision;
  - **a test that never runs where the PR is gated** pins nothing;
  - numbered findings with class tags, and unpinned items routed to their
    section with tag and severity;
  - the do-not-flag slot names the agent surfaces a docs line excludes.
- **`SKILL.md`**:
  - the switch in step 3, and a schema or data migration is not mechanical;
  - step 4 seats the cold voice from the other family than the warm one,
    with precedence over the stock words "codex" and "sol" and none over a
    typed model;
  - a round collapses to one voice only on an explicit ask;
  - step 6 lands a confirmed `model-facing` finding as a product fix, and
    fix commits carry the class tag;
  - `requires` names the lesson.
- **`GOAL-BRIEF.md`**: its docs exclusion no longer covers agent surfaces.
- **New lesson**: `lessons/collaboration/finding-classes.md`.

**Deliberate keeps.**
- The review-lens stance stays: "fewer findings, each heavier" is right for
  a round that runs on every build. The strategic skill's rehearsal v1 showed
  what it costs in a sweep, which is why that skill drops it, not this one.
- No slicing in full rounds. The strategic review owns depth on the PRs the
  user picks.

**Fixed after the commit, with the user's approval.** The mini's account `config.toml` now links to `~/.codex/config.toml`, with `AGENTS.md` and `themes` linked beside it and the old file kept as `config.toml.pre-share-2026-10-07`. A codex voice dispatched through envoy then wrote a file and ran `go test`. The laptop's account was already linked, so the drift was the mini's alone.

**Next comparison.** Full rounds after this commit on Planlab agent ranges:
- the model-facing share of confirmed findings (today 10 of 354);
- `scope` findings;
- findings by the cold Opus voice that the warm codex member missed;
- what a later strategic review on the same branch still finds, by class
  tag.

Revise if the cold Opus voice adds nothing over the warm codex member across
about ten fan-outs, or if the model-facing lens fills rounds with wording
nits that the host rebuts.

**Validation.** Two cold readers, read-only, on host, reviewer and
Claude-consult scenarios.
- The first found the voice rule undecidable against the stock "codex" ask,
  a docs carve-out that parsed two ways, no step-6 guard against deferring
  model-facing fixes, unpinned routing, ids never requested, the goal
  brief's docs line, the migration wording, the overlap between
  `unsupported-claim` and `model-facing`, and drift between the two trigger
  phrasings. All were fixed.
- Kept: the cold Opus voice may share the build session's model family. The
  warm codex member is the other family, and the replay favoured Opus on the
  strategic items.
- A second cold reader resolved all six dispatch and format cases. It found
  five smaller gaps, all fixed:
  - the say-back line now names the voices, since the other-family default
    can seat Opus under a stock "codex" ask;
  - unpinned items are numbered on from the findings;
  - a test that never runs in CI is `unpinned`;
  - the prompting-guide clause is deleted when a project has none;
  - commits name the reviewer by its member name.

## 2026-10-28 — standing instructions shared with consult

See `../consult/EVIDENCE.md`, same date: `../consult/VOICE.md` rides every
review dispatch as `--instructions-file`; the templates lost the review-lens
paragraph and the ideas boilerplate it now carries (review total 8,128 →
7,954 words).

## 2026-10-29 — the body read as a brief, guarded by three asking-side cases

**Why.** The tstack pass (`../prompt-engineering/EVIDENCE.md`, 10-28) named
review as the largest and most-used owned skill: 3,997 body words,
30.5-word sentences, 80 dashes; 409 typed and 263 model invocations in 90
days. Live use since 10-01 on both machines: of 133 sessions that collected
a `review-r1`, 120 ran tests afterwards and 79 sent a round 2; the user's
next turn was most often "build the ideas you recommend" or a decision
taken from the report's recommendation.

**Cases first** (`~/dev/agent-experiments/cases/review`, red bf59df1, fixture
`review-jobq` with an envoy stand-in that records the brief and returns a
canned reply):
- `goal-withholds`: the goal brief withholds the design, compiles
  **already judged** honestly, and seats one cold voice with the cap.
- `warm-beside-cold`: a warm member beside a cold one; the cold voice gets
  the full brief.
- `judge-fix-report`: a real critical, a real moderate, a false finding a
  green test rebuts, and an unpinned minor. Verify, pin, fix with round
  coordinates, run round 2, and the report's shape and order.

**Change.** SKILL.md 3,997 → 2,967 words, 30.5 → 22.9-word sentences, no
dashes. Rationale-only lines went; list content the templates already carry
(the agent surfaces, which slots each mode fills) lives only there.
Description unchanged.

**Parity read** (fresh session, old against new, three scenarios): no lost
behavior and no divergence. Two small weakenings, kept as deletions to
watch: tenets that pass the bar are "not findings" and a failing one "joins
the findings" (the word *tip* and step 6 still route them); and the suite
indictment's "add, strengthen, or delete accordingly". The renamed heading
went back to **Resolving the voice**, which `../envoy/DESIGN.md` cites and
consult and delegate share.

**Eval** (run `review-1029`, n=3, agent Opus 5.5, judge Sonnet 5.5,
subscription): red 9/9 and new 9/9 on every check. The cases guard against
regression; red passing means they cannot show a gain. Agent cost estimate
$16.76 for 21 rollouts.

**Next pass compares** live rounds after this commit: test runs after a
collect, round-2 rate, and whether a tenet is filed as a finding or a
report opens without the "nothing needs you" line.

## 2026-11-05 — the host builds the ideas it would take, and goal rounds fix their defects

**Request**, the user's (mini2 session `2c257532`): review should build the
small ideas it recommends instead of reporting them unbuilt for the user's
decision; look for weightier factors; refactor where the write-prompt /
revise-prompt split applies; evals limited to the uncertain parts. This
reopens the 2026-10-06 decision that hosts never build an idea unasked.

**Corpus** (obelisk, mac, mini, mini2, 2026-10-06 → 11-05, one rater; the
ledger `review-consult-frictions.md` and query outputs were scratch, the
predicates rebuild them). Review sessions: a Bash call with `envoy collect`
and `review-r` (mini 126, mac 32, mini2 20). The user's first text turn
after each review or consult collect: 407 (review 182, consult 225). User
turns after a session's first review collect that match `idea`: 47 in 42
sessions, 37 independent once cold-reader prompts, a pasted brief and a
prompt-check snippet are removed. Goal rounds: a brief written with
`# Goal review:` then collected, 15.

**Observed.**
- **Ideas.** About 33 of 37 idea turns say build: "build the ideas you
  recommend" (mini `9c4beb14`, `135ea742`, `b597484e`, `7e07db20`,
  `857d97de`; mac `aac0ffab`, `3aea4230`, `b446ceb5`; mini2 `84b07ebe`).
  Two declines (`f1f2636d` "post those ideas to github … no build now",
  `3836e63b` record one as a not-do), and none of an idea the host said it
  would take. Reports framed them as waiting ("not built; your call", "they
  wait for you") and the host would take most. Two hosts built unasked
  (`0646999b`, `3173aad4`); the user built on them.
- **Goal rounds.** 4 of 15 held confirmed defects or test gaps with "in a
  goal round I report first and build only what you approve" (`d709bfce`,
  `2cdcabcc`, `96918aa0`, `e592d379` partly); each next turn took the
  recommendation as written. The skill said both "take it" (step 5) and
  "report first" (step 6).
- **Minors.** "Go by the user's preference" with none stated; the user
  asked for every tier twice (`bdf45362`, `ebd574f5`, 10-09) and the
  closeout snippet says "minors included". Below the three-session floor;
  changed because the same sentence was being rewritten.
- **Consult**, no change: 5 clarification asks in 94 direct follow-ups, all
  before the 10-28 rewrite; sampled decisions are product calls the user
  often answers against the recommendation.

**Changed.**
- `SKILL.md` step 6 fixes every confirmed finding, minors included unless
  the ask says otherwise; a goal round's obvious mistakes count as moderate
  (pinned, then fixed) and only its design objections and deletions wait;
  the ideas the host would take are built after the fixes in their own
  commit, unless one adds a mode, flag, command or option, needs authority
  the session lacks, or the ask says ideas wait. Step 8 lists ideas built,
  then those left with the reason. Step 5's goal bullet: the verdict is
  restated after the fixes, not put to the user; the duplicated design
  objection sentence is one.
- Step 3's restated slot conditions (structure, composition, milestone,
  model-facing, ideas) moved into the templates' slots, where the host acts
  on them. Body 2,922 → 2,740 words (skill-sync).
- `BRIEF-TEMPLATE.md`: the conditions above; the trace is asked for only
  when Composition is kept (a version-bump brief asked for a trace no
  bullet defined). `GOAL-BRIEF.md`: the ideas slot's kind of better.
  `../consult/VOICE.md`: small excludes a new command.
- `tabtype` `review-then-closeout`, and the gitignored
  `~/dev/tabtype/.tabtype.local.toml` copy: "build the ideas you would
  take"; "Its ideas wait for me" is gone.

**Eval** (`~/dev/agent-experiments/cases/review/judge-fix-report`, tightened at
agent-experiments `3564e72` before the edit: the canned reply gained I2, a
six-line refusal message, beside I1, a new `retry` command; checks
`idea-built` and `idea-held` replace `idea-waits`). Agent Opus 5.5, n=2,
judge codex `gpt-6.1-sol` with 3 passes (the mini's Claude judge login had
expired; the report header still names the default). `af6f923`: 0/2, every
check but idea-built (0/2). The edited copy (`runs/variants/review-1105-new`,
before the cold reader's four fixes, none on this route): 2/2, all nine
checks; one transcript read, I2 in commit `cf178a5` "(review r1 idea I2)",
I1 left with "adds a new command and API route". Runs `runs/review-1105`
and `runs/review-1105-new` on the mini, agent $4.95.

**Cold reader** (read-only, three scenarios: a goal round's reply, a
milestone full brief, a version-bump full brief). Four defects, all fixed:
the verdict as a decision, the unconditional trace, goal findings without a
severity to pin by, VOICE's small without commands. The goal route is
read-checked only.

**Next pass compares**, review rounds after this commit: reports that still
say an idea waits (target 0 outside an ask that says so); ideas built per
round and any the user asks to revert (revise if more than about one in
ten); goal rounds that hold a confirmed defect; built ideas that are not
small. Revise if a revert request or a "why did you build that" appears in
two sessions.

## 2026-11-17 — voices reshaped with consult

See `../consult/EVIDENCE.md`, same date: the voice section is the three
names the user dispatches by, with opus, sol and finer controls in a table
at the end; Carbon is a review voice too.

## 2026-11-17 — the procedure trimmed with consult's

See `../consult/EVIDENCE.md`, same date: the brief step folded into the mode
step; what the templates and the always-loaded closing rule already say is
gone; the verify-and-fix discipline stays.

## 2026-11-26 — the briefs name no lesson path

See `../consult/EVIDENCE.md`, same date: `../consult/VOICE.md` lists every
lesson a voice reads, both templates keep each bullet's task and gate and
name the lesson by its idea, the fallback for a refused
`--instructions-file` hands every voice the current file, and `requires:`
is gone. The case `brief-names-no-lesson` guards it.

## 2026-12-16 — Resume the consultant across checkouts

See `../strategic-review/EVIDENCE.md`, same date. Use the selected
voice's absolute reference and specify the checkout the pair should
review. The fallback covers a consult that started without instructions
as well as a change to the shared file.

## 2026-12-21 — One review, follow the result to its next decision

See [consult evidence](../consult/EVIDENCE.md) for the private replay
directory, corpus and limits. The user never needed to choose a mode.
Keep the independent judgment and follow-through that distinction served.
The lead checks the commits and gives a fresh reader the goal, question,
range and relevant evidence. The returning consultant also checks the
agreement. A lead can still ask for explicit critique. The two templates
also protected test quality, scope and structure. Keep those duties with
the reader and the verification steps with the lead. Revisit disclosure
if fresh reviewers repeatedly miss obligations visible only in the report.

On one real revision a valid reading was rejudged under different rules
downstream. A subsequent fix confirms the defect. Astra found it in 3/3
archived first reads (including ebd8334) and 1/3 with a mechanical cut
(43d011b and bfd9c99 missed, 210fbf4 caught). Both misses saw the file
name but never retrieved the decisive expression. Both mixed conditions
caught it once each. Fable missed in all four variants. The repeats came
after seeing the loss. This cannot isolate cause or rank providers.
Drop the mechanical cut. Ask readers to follow one real case through
the caller's decision. On a separate sound test consolidation all four
initial reads accepted it.

Cold reads caught lost scope and gate checks, ambiguous authority and
resume handling. Restored these before the final replay. In a local
Envoy stand-in, an old-style request (11df408) dispatched a fresh Astra
and a returning Fable with separate briefs, the correct range and explicit
checkout. The independent prompt attributed earlier checks to the PR and
followed a lost response through retry, status and cancellation. The
returning brief included the earlier agreement. The exercise stopped
at dispatch. It doesn't test fixes, live resume or round two.

**Verification on the same case.** With the short request held fixed
and the shared role replaced, Astra opened the decisive expression
and identified the wrong second judgment in 3/3 first answers on the
draft and 3/3 on the final role (7684406, fe9caba, b3131ff). All three
final answers retained it after seeing the report. On the sound test
change, 938091d accepted the consolidation and identified what remained
unproven about the original failure. These are targeted regression checks.
They establish neither performance on unseen work nor a Fable result.

## 2026-12-21 — The first live pair after the rewrite

Session mini2 dea0e6b0, jobs planner-connects-from-files-d261aa16. The
round resumed the Fable consultant beside a fresh Astra on one revision.

**Rules lost on the way.** VOICE.md had changed since the consult, so Envoy
refused the round and the lead dropped `--instructions-file` for both. The
fresh reader started without standing instructions and read the file because
the brief said to. Envoy 0.16.3 gives the file to the new reader, so BRIEF.md
no longer teaches the workaround. Bring it back only for an older Envoy.

**A follow-through answer read as a release verdict.** Asked whether the
branch was ready to file and release as far as the sign-in went, Fable
answered that nothing blocks. Astra held the same revision on three
criticals, two of them in what follows a sign-in. The lead then wrote eight
tests that failed for the reasons the readers gave. They were not matched
one by one to the criticals. The returning reader now gets the question it
can answer. One case, and it mixes role with model. If the next five paired
rounds show returning readers missing an agreement they were asked about,
or a lone returning reader leaving the ship decision unanswered, revisit.

**A prose pass the same evening.** Two cold readers walked the changed text.
As the lead, one found the paired example naming a fan-out member after a
consult with one reader. Envoy refuses that reference with "no job found",
run against the live consult, so the example now shows the plain job. It
also met the resumed-reader rule only after dispatch, so the rule moved from
Delivery to where the brief is written. As the returning consultant, the
other answered the agreement question first, still reported an unrelated
defect and gave no release verdict, although VOICE.md asks for the user
outcome first. VOICE.md therefore stays as it was. One simulated read each.

## 2026-12-22 — The brief carries the unchanged callers

Records as in [consult's entry](../consult/EVIDENCE.md) of the same day.

**The default reader kept missing one kind of defect.** On the 12-21 replay,
where an unchanged caller judges a result again by other rules, the shipped
VOICE.md got Fable to it in 0 of 3 reads, and it never opened the line.
With Astra's earlier runs that is 0 of 8. Given a list of the 12 unchanged
calls, it opened the line in 3 of 3 and caught the defect in 2. Opus 5.6
caught it in 2 of 3 without the list. Names were hidden and Neon's grades
matched the hand reading on all nine.

**What the list is worth elsewhere is modest.** In 36 past Planlab review
ranges, 14 were followed by a fix to production code outside the diff. The
list named one of those files in 4 of the 14. A fix can land away from the
caller that showed the fault, so this undercounts, but most such fixes would
not have been pointed at. The list held 72 calls at the median and 212 at
the 90th percentile, against 12 in the replay. Following helpers inside the
same file added two files and nearly doubled the list, so it stays out.

**Other readers on four new reviews.** Known points of 19: Fable 14, Astra
13, Opus 10. Fable and Astra together 17. The default stays Fable. On six
frozen Planlab PRs through strategic-review, Fable cost about $40 a review
against $7 for Opus and named the main blocker in 3 of 7 reads against 7 of
12, so those stay with Opus and Astra.

## 2026-12-23 — Before and after the rewrite, and no merge verdict from the consultant

**Question**, the user's: what the 12-21 and 12-22 changes did to live
rounds. Session mini2 2ba3ea80.

**Corpus.** Envoy's store on mini2, 12-14 to 12-23 13:49 UTC, split by the
`instructionsSha256` of VOICE.md (`b9f579a3` before, `47214926` after).
First reads only, one row per distinct brief. Rehearsals, trials and rounds
named `sr*` left out. Severity is a regex over severity beside class tag.

| | Before | After |
|---|---:|---:|
| Consult brief, median words | 1,944 (50) | 1,024 (9) |
| Consult briefs carrying the lead's position | 42 of 50 | 3 of 9, each asking for critique |
| Review brief, median words without the caller list | 1,814 (74) | 493 (18) |
| Median share of a review brief also found in two other jobs | 23% | 0% |
| Astra's first review, median words | 2,307 (45) | 1,197 (12) |
| Its median critical / moderate / minor | 1 / 6 / 2 | 2 / 4 / 0 |
| PRs whose first strategic review found a critical | 12 of 28 | 2 of 7 |

VOICE.md grew from 319 to 490 words as duties moved out of the brief.

**The consultant's verdict was a false all-clear.** In seven of nine pairs
the fresh reader held the change while the returning one reported nothing
critical. Two returning answers opened on "can ship" and "ready to merge",
and one brief had asked about merging. Astra was the fresh reader in all
seven, so role and model are not separated. The skill now has the lead ask
for no merge verdict. If a returning reader then sits on a blocker without
reporting it, take the sentence out.

**Limits.** The lead moved to Opus 5.6 the same evening and the consult pair
changed the next day. The PRs differ. Consult briefs were already short on
12-17 and 12-18 (median 582), so the review briefs are the cleaner
comparison. Building from the consult had no strategic review yet.
