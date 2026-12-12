# write-spec — evidence log

The dated entries below are the passes in order: what was mined, what was
found, what changed and how it was checked. This changelog is the short
form, one line per change with the principle behind it, for a reader who
wants the shape of the skill's history before the receipts.

## Decisions that stand

- **The bar owns the shape; the project owns placement** (09-18).
- **Formats make a gap visible instead of forbidding it** (09-21): `Today:`
  and `After:` lines, the state table, held-by lines, numbered obligations.
- **Unknowns the design turns on are settled by running them before the
  spec is ready** (09-18).
- **Length is not a quality bar** (11-10, replacing 10-29's 4,000 and 6,000).
  Across 49 builds from 1,959 to 12,797 words nothing measured got worse
  with size. The bar asks that each binding rule sit under a heading that
  names it or in a numbered obligation, which is how builds return to it.
- **One cold read, then the build's pickup is the next reader** (11-10).
  Re-reads never converged and seven of nine final revisions went unread
  anyway.
- **The validation consult stays** (11-10): 5 to 10 minutes, code-cited
  defects, none of ten voices raising a foundational objection.
- **The user does not read the spec** (their word, 11-10). Its readers are
  the cold validator and the build after each compaction; the report is the
  user's surface.

## Open comparisons

Each is a measurement the next pass can run. Answer or retire them before
adding more.

1. **Run time.** Predicate: invocation to the report turn, as in the 11-10
   entry. Baseline: median 53 minutes (37 to 80, n=9), the checks 60 to 70%
   of it. After the one-read rule: the next five runs. Expected about 30 to
   35. Revise if the checks still take over 25 minutes.
2. **What a second read would have caught.** Predicate: a build departure or
   a review finding that traces to an ambiguity in the spec as built from.
   Baseline: none traced in 8 builds, with two or three reads each. Reverse
   the one-read rule at two in the next ten builds.
3. **Rules the checks added that the build or its review removed.**
   Baseline: 2 of 9 runs (`f9153d42`, `56d867aa`). After the reaches test
   for folds and the check of a reader's claim at the file: the next nine.
4. **Re-anchoring after a compaction.** Predicate: of mid-build compactions,
   the share followed within 40 tool calls by a read covering § Summary or §
   Tenets. Baseline: 17 and 14 of 77; rules forgotten by a build, 2 of 56,
   both stated in the Summary. After `implement-spec` asks for the reread:
   the next ten builds. If the share does not move, the line did not survive
   compaction and the home is a hook at compaction.
5. **Size, as telemetry.** First commit median 5,971 words, final 6,810
   (n=9). No action is tied to it unless run time grows with it.

Retired: "reports name what earned the words past 6,000" (10-29; 7 of 9 did,
and the exit is gone); whole reads against ranges (answered 11-10: one whole
read, then ranges, at every size); build-side discoveries against size
(answered 11-10: no relation).

## Changelog

- **2026-08-31 — founded from the snippet family.** The hand-typed
  preamble and the post-spec choreography (commit, validation consult,
  compact) became the skill; the "adapt and simplify" licence stayed in
  the body. Principle: a workflow the user retypes every time is a skill
  waiting to be written.
- **2026-09-18 — the spec as a measured procedure.** Step 1 settles the
  unknowns the design turns on by running them (source read, existing
  test, production read, thin spike, thirty minutes each) instead of
  deferring them to a build phase; the bar took five authorities (Intent,
  Behaviour, Design, Verification, Delivery), a labelled summary block for
  re-grounding after compaction, premises that separate a decision from
  its basis, situations with today/after/mechanism/recurrence, and an
  Opus cold reader that reports what a model with no conversation cannot
  reconstruct. Reports present open decisions as bets with costs.
  Principle: the spec is read by two models that hold none of the
  conversation, so it must carry its evidence and its vocabulary, and the
  journey stays out.
- **2026-09-18, later — the bar owns the shape.** Project convention
  decides placement, front matter and index rows; headings, order and
  prose are the bar's, and sibling specs are not a convention. Both checks
  run at once; a re-read inherits the resolved-term list and the changed
  sections. Principle: a rule loses to an example the model has been
  reading all morning, so the example set must be the bar's own.
- **2026-09-21 — formats that make the gap visible.** From five builds:
  `Today:`/`After:` lines in Wiring, a state table with entry and exit
  rules, a held-by line on every tenet, responsibility-first Structure,
  numbered obligations, requirements rather than verbatim text for
  anything a model or judge reads, revision by replacement; two scripts
  for references and statistics; the pickup gate re-reads `Today:` lines;
  As built assembled from commits. Principle: wrong claims about existing
  code are inevitable, so the format types each sentence as observation,
  design or assumption and the build re-checks the observations cheaply;
  a missing state or an unheld invariant is made visible by an empty cell
  or an empty line rather than forbidden by a rule.

- **2026-10-29 — a size bar, and the checks pay for what they add.** The
  09-18 reversal signal fired: specs grew past the medians it recorded.
  The bar now aims at about 4,000 words for a one-PR change. Past 6,000,
  the report names the decisions that earned the rest. A fold pays for
  its words with a cut from what the build owns. A later phase keeps its
  goals, not its design. The report states the size and the growth since
  the step-3 commit (`spec-stats.py --against`). Principle: a spec the
  build no longer reads whole hides its rules in the ranges it skips.

- **2026-10-02 — a name points at one thing; a bound says what it covers.**
  Asked whether to adopt ASD-STE100. Taken from it: one meaning per word,
  one name per thing, no pronoun that leaves a choice. Added beyond it:
  counts, windows, sets and limits state what they cover, and an unset
  value is a gate. Left out: its sentence caps, dictionary and grammar
  limits. Unvalidated until runs support it. Principle: what a cold reader
  cannot pin is as often a decision the spec never made as a loose word,
  so the rule asks for the binding and sends an open one to its decider.

- **2026-11-10 — one cold read, and size is no longer a bar.** Nine runs
  since 10-29 took a median 53 minutes, most of it in two or three cold
  reads that never converged; the consult found real defects in minutes.
  Step 4 is one pass. A finding that asks for handling names what reaches
  the case, and a reader's claim about code is checked at the file. The
  word ceiling and its "earned" exit are gone: across 49 builds size
  changed nothing measurable, and builds return by obligation number and
  heading. `implement-spec` asks for § Summary and § Tenets again after
  each compaction. Principle: a check that never comes back clean is not a
  gate, and a number is a rule only when something degrades past it.

Held constant through every pass: the premises section, the summary
block, the situations and the ordered delivery, which carried every
unattended build; and the evidence standard, that a change ships with the
sessions that motivated it and the measures that would reverse it.

## 2026-08-31 — founding pass (improve-tool over the snippet family)

Corpus: obelisk index through 2026-08-31; signatures = each snippet's
distinctive phrase in user text (`%wherever this project conventionally
keeps specs%` for write-spec). A codex consult
(`~/.local/state/envoy/jobs/dotfiles-4f711dad/20260831-231951-consult`)
independently re-ran the mining; its corrections are folded in below.

Usage shape:

| snippet | msgs / sessions | window |
|---|---|---|
| write-spec (current text) | 33 / 29 | 08-06 → 08-30 |
| compact-for-impl | 46 / 20 | 08-06 → 08-30 |
| update-spec | 33 / 15 | died 07-07 |
| review-spec-again | 20 / 11 | died 07-03 |
| update-spec-again | 12 / 9 | died 07-07 |
| review-spec | 2 / 2 | died 06-25 |
| compact-for-plan | 1 / 1 | 07-03, once |

Frictions and verdicts:

- **F1 — hand-typed preamble, 33/33 invocations** ("general mindset below,
  adapt as you see fit"). Verdict: this skill; the adapt/simplify license is
  standing in the body.
- **F2 — post-spec choreography manual.** Riders: commit 5/33, bundled
  validation consult 5/33, validation consult as the next turn 5/33
  (codex counts); immediate `/compact` next in 17/17. Rider sessions
  executed fully without further prompting (6–12 envoy calls, e.g.
  361f63c6, 8c728f33). Verdict (user): **commit + validation consult
  hardcoded as defaults**, free-text arguments override; the consult is
  warm (continuing the session's prior consult, 26/29 sessions had one) or
  fresh (3/29 had none); **no compaction instructions** — stage transitions
  are the user's, never the skill's; the skill never dispatches envoy
  directly — it invokes `/consult`.
- **F3 — dead limbs.** Round-2 snippet chain superseded by `/consult` since
  early July; compact-for-plan dead (the plan stage collapsed into the
  spec). Verdict: deleted review-spec, update-spec, review-spec-again,
  update-spec-again, compact-for-plan from the tabtype config; the
  write-spec snippet **kept** as the paste-in escape hatch; doc-loop.md's
  stale plan-stage language replaced.
- **F4 — per-project riders** (issue-first 5/4, branch handling 4/3,
  cross-repo ordering, standards riders 3/3). Verdict: outside the skill —
  free-text arguments and project workflows own them. Spec-location
  detection already works (20/20 recent specs in the conventional dir); the
  skill spends one line on it plus a read of documentation-standards.md
  when present.
- **PR boundaries** (user vision + codex-refined): pushback toward one PR
  in 8 msgs / 6 sessions (9b313950, 2ef842f1, f10869c8, 024a9e0e,
  42ebd772, fcf7bce5). Doctrine: one PR **and one session** by default;
  phases across ≤2 sessions on one branch as the rare escalation (PlanChat
  exemplar, 2ef842f1 → f4d85b55); multiple PRs only when every intermediate
  PR is independently correct *and* a concrete constraint benefits from the
  seam (cross-repo receipt: 95c0ad90). Landed as
  `lessons/collaboration/pr-boundaries.md`; reach is the skill's Scope
  pointer only, by user decision — see re-measure below.
- **Emphasis heuristics** (user vision, codex-reframed): the axis is where
  the change's load-bearing novelty lives, with refactor → structure/API
  and feature → product as worked examples, explicitly inspirations rather
  than a taxonomy (receipt for the refactor example: PlanChat round-2 rider
  "naming and model structures are very important", 2ef842f1).

Non-frictions (measured): spec quality — corrections after write-spec are
substantive design steering, not process repairs; a spec-shortfall sweep in
implementing sessions came back near-empty. Specs are read by 3–7 later
sessions each (top: durable-steer-inbox 7s/12r).

Consult findings adopted: spike-before-spec ordering (a blocking technical
unknown stops the skill, step 1); "validation consult" naming (round-2
collided with /consult's own resume semantics); spec-only staging, revision
commit only on change, report path/SHAs/out-dir; SPEC-BAR.md split
(261-line body buried the hot path); the two-condition multi-PR rule; the
vocabulary fix (domain/interface naming is the spec's, call-site rename
inventories are not). Rejected: widening the lesson's reach to consult and
exploration surfaces — kept at the Scope pointer per user decision.

Cold readers (two routes: warm consult + rider; fresh + "don't commit"):
both stalled at step 4's warm branch — no route to resume mechanics, and
/consult's round-2 trigger list didn't sanction spec validation. Fixed by a
pointer to /consult step 6 + a fourth-trigger line added there, a decidable
branch condition (out-dir in reach), a fall-through when the set can't
resume, and the override-cascade sentence ("don't commit" carries into
validation reading uncommitted files). SPEC-BAR's reading list now scales
to the novelty; its design-it-twice procedure deduped to the lesson it
already cites. Deliberate keeps, flagged by readers but kept on purpose:
the Emphasis closing note (user-mandated independent-thinking echo of the
opening license); the Scope section's in-line two-condition rule (the spec
author needs it without a file hop; the lesson adds why + exemplar); the
frontmatter defaults line (human-facing gallery text); the vague-verbs
enumeration (trigger vocabulary).

Goal review (codex, cold, out-dir 20260831-235200-review): verdict
"partly" — the phase runs end to end, but SKILL step 2's follow-the-project
convention and SPEC-BAR's own anatomy had no precedence. Fixed: convention
governs names/order/format, SPEC-BAR governs decisions and doneness, its
layout the fallback. Also trimmed on its findings: the interview recipe's
clustering/anatomy scripting (batch discipline kept), the generic
form-submission tree (the prose and the structure/API sketch carry the
pattern). Escalated, recommended keep: rebuilding SPEC-BAR as an outcome
rubric instead of a document anatomy — the anatomy is the user's measured
formula; revisit only if specs come back formally complete but
over-sectioned. The first-party doctrine behind the objection, a sketch of
the rubric variant, and the switch/hold evidence bar are researched in
`RESEARCH-goal-driven-specs.md` (2026-09-01): verdict hold-until-trigger,
then migrate by deletion-with-evals.

## 2026-09-01 — first consumer (itell platform, c6dd7939)

`/write-spec "…lets now write the spec"` ran the whole phase in 17 minutes
with zero corrective user turns: read SPEC-BAR and the project's
documentation-standards.md, settled its one blocking unknown by reading
Payload source (no interview needed — correct skip; no spike needed —
reading sufficed), wrote and committed the spec alone, took the **warm
branch correctly** (resumed the session's codex consult as round 2, label
consult-r2, 10 findings, none foundational), committed the revision
separately, and reported path + SHAs + what settled. The manual
choreography this skill replaced ran 3–4 user turns; here it was one.

Friction, fixed: **none of the six SPEC-BAR lessons were read**, on a
change with real design shape (a read-policy layer, a discriminated result
type). The goal-review reword ("scale the reading to where the novelty
lives") scaled to zero on its first run. User verdict (2026-09-01, stated
as conviction, not measurement): normal runs should read most of the
lessons; trimming is the exception. Reading-list intro reworded to make
reading the default. Next pass still counts lesson read-rate — now to
check the strengthened wording lands, and whether the lessons measurably
earn it.

Re-measure next pass: does the default choreography hold without riders;
warm-vs-fresh consult branch taken correctly; do split proposals persist in
consult rounds (if so, escalate the lesson pointer into /consult's brief
guidance); snippet-vs-skill door counts; sessions-per-PR against the ≤2
default.

## 2026-09-18 — second pass (improve-tool; spec quality and the writing bar)

Corpus: obelisk index through 2026-09-17. Invocation predicate: a user
message carrying `<command-name>/write-spec</command-name>`, or the two
by-path forms, from 2026-08-31; sidechains and the session itself excluded.
Population 44 sessions; 6 steward-eval worktrees set aside; 38 human runs.
Spec sample: 48 unique specs across develop and the worktrees; 36 recoverable
at their first commit before any as-built edit (`git log --all`, first
version without an as-built mark). Query and results: the session
scratchpad (`75e316e5…`), ledger `write-spec-frictions.md`.

What held from the founding pass: commit + validation consult ran unprompted
in 36/38; the warm consult branch was taken whenever a prior consult existed
(34/38); a lesson was read in 35/38 runs, mostly head-of-file or the bar
sections (the 09-01 reword landed); the interview fired once, correctly;
the snippet door had 0 uses. The post-report ritual (`/compact`, then
"reread the settled spec … implement end to end") appeared in ~25/38 and
stays the user's.

Frictions and verdicts:

- **Open decisions not decidable from the report** — 4 sessions
  (81ba94fc 09-02, 4b65a508 09-14, 75b26ed1 09-16, daac7f82 09-17): "can
  you elaborate the trade-off in plain terms? what bet is it relying on?".
  Verdict: SKILL step 5 now carries the decision form (experience per
  option, the bet, the cost if wrong, recommendation, what waits) with a
  worked example lifted from the 09-17 run.
- **Report scheduled the build into another session** — 3 sessions
  (5cd2512a, ff69f762, 37865012). User verdict: not the skill's; those
  sessions began from a spec-focused brief on a `spec/` branch. Dropped.
- **Branch already carrying a spec** — 4 branches, three handlings. User
  verdict: rare; named by hand. Dropped.
- **The specs themselves** (user's priority). First-commit medians: 3,885
  words (p75 4.8k, max 10.4k); summary 418 words; 27 words per sentence,
  18% of sentences over 40 words; journey sections (consult settled, the
  cut, owner decisions, review record) in 31 of 36 at ~5% each. Read
  closely: corpus-reuse (3.6k), authored-artifact-integrity (5.4k), card-ux
  (5.0k), runaway-output (5.5k). Defects verified by reading, not counting:
  a rule stated three ways that drifted (card focus, lines 194/430/556 of
  its first commit); a target shape that could not represent two legal
  states the build had to add; a summary promising a bound the spec's own
  Phase 0 still had to measure; fixtures prescribed from a database the
  build could not reach; an owner assigned a check whose dependency it
  could not import. Build departures (89db4c19, 0b095280, ca31201d,
  952764c4) split into changed realizations and unbuilt commitments listed
  together. No build in the corpus stalled on a spec gap; user turns during
  builds were next-stage commands.
- **Documentation-standards read** — 33/38 runs read the 2,170-word
  project file because step 2 asked. None of its spec-relevant rules were
  in SPEC-BAR. Verdict: six rules absorbed at their homes; step 2 reads the
  specs README and the project bindings only.

Consults (codex, warm chain `dotfiles-4f711dad/consult-r1b` → `consult-r2`
→ `consult-r3`; sketches not blind, the position was in each brief).
Adopted: keep the anatomy; readiness over artifact (design-changing
unknowns settled inside the run, 30 min per question, `/spike` where
reading cannot settle it); decision status split from basis and outstanding
verification, with a local evidence block beside each consequential
premise; one home per rule with derived views allowed; situations including
"if it recurs"; owners must reach their dependencies; behaviours bind,
names are sketches, realizations reported apart from unbuilt commitments;
open questions only for unresolved choices with owner and build dependency;
the cold comprehension check as a resolution task with inspectable output.
Corrected by the voice: the first length baseline was inflated by as-built
edits (5.3k → 3.9k median); shortening demoted from headline to one repair.
Rejected: cutting the Tenets section (`/consult` step 5 writes there).

User decisions: cold read by an Opus subagent (cheaper than the Fable
primary), hard-coded; summary as complete short sentences one per line, not
fragments (the Fable prompting guide's brevity and re-grounding text, over
the "sacrifice grammar" line); Tenets kept for cross-cutting invariants;
full set of forms with positive examples and one avoid case.

Web research (scratchpad `research-notes.md`): first-party guidance on
specs (self-contained, files and interfaces named, out of scope stated,
end-to-end verification) and on brevity by selection not fragments;
spec-kit's clarify (question + why it matters + recommended option) and
analyze (terminology drift and duplication as a severity table) shaped the
open-question, report and cold-read forms; MADR's Confirmation slot became
"outstanding verification"; the ubiquitous-language pattern and a measured
telegraphic-compression result informed the shorthand mechanism and the
summary's sentence form.

Changes: SKILL.md rewritten (procedure settles unknowns; step 2 reads
project bindings; step 4 cold read then validation; step 5 decision form;
Emphasis compressed); SPEC-BAR.md rewritten around the reader contract,
five authorities, the forms with examples, writing rules, readiness;
COLD-READ.md added (the subagent prompt). Example numbers verified against
the source spec's § Evidence; a reproduction path invented in the first
draft was replaced by an honest "not retained" line.

Validation: a warm review (structure, semantics) and a cold codex review
(prompt quality against the rulebook), jobs `dotfiles-4f711dad/spec-skill-review-r1`
and `-r2`. Round 1: both "ship after fixes". Fixed on their findings: the
premise examples taught closure without evidence (date, revision and a
design-preserving fallback added; the "outstanding then settled" line and
the failed-spike duplicate cut); the Design example spliced two domains
and dropped the selection payload (now one domain, payload restored);
the summary collapsed worker death into run death and named a risk without
its guard; step 4's re-entry after validation and the final-revision cold
read were missing; "two cold readers" overstated a resumed consult; Tenets
placement conflicted with `/consult` step 5 (both now say one section where
the spec bar places it, struck-tenet reasons in the synthesis); the report
example never introduced its terms; COLD-READ's example sat outside the
dispatched block; the finding form forced invented alternatives. Round 2:
remaining items were scoped claims in examples (a fallback with no basis,
"nothing can fail a send", "in the kernel", reachability as an import) and
the journey-exclusion sentence the first cut had removed; all applied.
Deliberate keeps: the reproduction line that says the command was not
retained (the form must show how missing provenance is marked); the
Structure writing rule the cold reviewer called doctrine (one of the six
rules the user asked to absorb); SPEC-BAR at ~2.5k words rather than the
reviewer's 20% cut, by the user's choice of the full example set. Not
tested: a live run of the rewritten skill; the cold-read subagent on a real
spec.

Re-measure next pass, over runs after this change ships, against the
baselines above: missing states or behaviours discovered during build or
review; commitments unmet at the first build report; departures split by
kind; unresolved terms returned by the cold read and how many survived to
the build; clarification turns per open decision presented; spec length
and summary length at first commit; whether design-changing checks ran
inside the run (tests, production reads, spikes in the window) instead of
landing as a Phase 0; documentation-standards reads (expect ~0).
Revision or reversal if: runs stall inside the 30-minute boxes without a
decision; the cold read returns mostly false ambiguity; or specs grow past
the current medians with no fall in build-side discoveries.

## 2026-09-18 — first two runs of the rewritten skill

Corpus: the two `/write-spec` runs after commit `8131715` shipped, both on
2026-09-18, both Fable sessions with Opus cold readers: `cc8ba647` (loopy-os
M4 OPC slice, `docs/loopy/specs/loopy-os/23-…`, five commits) and `51310e66`
(coordinator loop gauge, `docs/loopy/infra/specs/2026-09-18-…`, three
commits). Neither has been built yet; this pass measures the spec and the
procedure only. Predicates: the session jsonl (skill text markers, Agent
dispatches with `model`, envoy runs, commits) and the subagent transcripts
under each session's directory (turns, tool calls, usage).

What held: both sessions read SPEC-BAR and COLD-READ at step 2, dispatched
the cold-read block verbatim to Opus, ran the first cold read in parallel
with the warm validation consult, and reported in the step-5 form (the OPC
report carried three decisions with bet, cost and what waits; the gauge
report said nothing was open). The gauge run settled premises in-run with
three scratchpad scripts, a production CloudWatch read, the package test
suite and `tofu validate`, and moved one assumed premise to measured when
the validator asked. The cold reads returned real gaps (two deadline
definitions, a double start at a hand-off, switch-gated hygiene stranding
rows, a ceiling documented as 24 against a release of 64, an existing host
sampler the spec had not mentioned) and listed the coined loopy-os
vocabulary as resolved from the tree docs, so the shorthand check works.
`/spike` was not invoked; the scripts were written directly, same outcome.

What did not hold: prose form. Gauge 5,758 words, mean 33.5 words per
sentence, 26% over 40; OPC 9,621 words, mean 47.1, 40% over 40, longest
paragraph 655 words — the worst profile in the corpus, against a v0 median
of 3,885 words. The OPC spec has no labelled summary block and its status
paragraph names consult rounds and finding counts; the gauge spec ends on a
Consult dispositions section. Cause, from the OPC transcript: SKILL step 2
let project convention govern "format", and the loopy-os siblings (written
under the old bar) supplied a prose summary and a journey paragraph the
model copied. The writing rules lost to the sibling attractor.

Cost: each cold read was 51–79 Opus turns, 30–45 shell calls walking the
docs tree, 26–40k output tokens, 6–9.5 minutes. The first pass overlapped
the consult; the serial re-reads cost 15 min (OPC, two re-reads) and 10 min
(gauge, one). Re-reads re-resolved the same terms from zero. The write-spec
phase was 38 and 28 minutes of sessions lasting 3h17 and 1h45.

Changes: SKILL step 2 — the spec is written to SPEC-BAR; the project
decides placement, front matter or status header, index row, and sections
a written project rule requires; headings, order and prose are the bar's;
existing specs are not a convention (user's call: the loopy-os siblings are
the old skill's output, not a standard). SPEC-BAR's shape says the same. SKILL step 4 — both checks
dispatched at once, one revision; a re-read carries the previous reader's
resolved-term list and the changed sections, reconstruction blind; the
arrow chains and the bold emphasis removed. COLD-READ — two re-read inputs;
resolve from the spec's cited documents first, docs root only for what
they leave open; resolved terms as a bare list; the reconstruction kept to
what the corrections need. SPEC-BAR — the block sits under the project's
summary heading; one topic per paragraph with its reason; "strip the
journey" echoed in Before you finish, naming the opening as its home.
Description names the cold read. doc-loop.md's line updated.

Validation: one Opus cold reader with five route scenarios (both checks
dispatched together; re-read inputs and what stays blind; the sibling-prose
directory; "skip the checks"; an unmeasurable gate premise) resolved each
as intended and flagged four wording defects: Tenets described both inside
Intent and as a sibling section (fixed: a sibling, the project clause
dropped); "the committed spec" against the "don't commit" override (fixed:
"the spec as it stands"); a validation "round" named as a regression's
provenance against the journey rule (fixed); the thirty-minute box not
observable by the agent (kept: the user's chosen bound, a heuristic).

Deliberate keeps: the "adapt and simplify" licence (F1 of the first pass);
the thirty-minute box as a heuristic rather than a measured clock;
the `never`-free boundary at the end of the cold-read block (a reader would
otherwise read code); the five-input block for first reads, where the two
re-read lines carry "none".

Re-measure next pass: sentence and paragraph profile of the next specs in
the loopy-os tree specifically (the sibling attractor is strongest there);
presence of the block under the tree's `## Summary`; journey text in status
paragraphs; re-read duration and shell-call count against 30–45; whether
re-reads still find cross-section contradictions after the delta scope
(reversal condition: a build-side discovery the narrowed re-read would
have caught); build-side departures and missing states on these two
branches once built.

### Third run, same day — the PDF callback spec (`f078881d`)

Loaded the intermediate text (both checks at once, re-read inputs, the
paragraph rule and the journey echo; not yet the "existing specs are not a
convention" line). Tree: `docs/loopy/specs/`, not loopy-os. Spec
`2026-09-18-pdf-callback-uploads-outside-the-proxy.md`, three commits,
3,844 → 5,741 words; the growth is design the validation forced (finite
ceilings, header authentication, the wire change split into a second PR),
not journey: zero mentions of consult, round or cold read in the spec.
Labelled block under `## Summary`, 17 lines; mean 23.9 words per sentence,
10.9% over 40, the best profile in the corpus. Situations, premises with
basis and "does not establish", rejected shapes with their constraint, a
complete failure-class table, obligations with real/substitute/limit, one
open question in the form, three observations parked. Report in the
step-5 form with the one decision carrying bet, cost and what waits.

Timing: spec phase 24 min. First cold read and the fresh consult
dispatched 40 s apart; the consult returned in 3 min. Re-read with the
inherited term list and the changed sections: 16 turns, 8 tool calls,
8.4k output tokens, 3.4 min, against the first read's 65 turns, 37 calls,
29k tokens, 7 min — and it still found a cross-section gap (the text
route's new failure states against § Goals) and a term collision with
`deploy-coupling.md`'s "contract migration". The delta scope did not lose
the whole-spec check on this sample. Supports the hypothesis that the
loopy-os siblings were the prose attractor: this tree's siblings are mixed
and the block appeared without the later step-2 line.

## 2026-09-18 — the three builds (spec → implementation, same sessions)

Three Opus analysts, one per branch, read the build phase of each session
(after the compaction that followed the spec) with the brief in this
session's scratchpad (`build/*.brief.md`; reports `build/*-report.md`).

| | OPC (`cc8ba647`) | gauge (`51310e66`) | PDF (`f078881d`) |
|---|---|---|---|
| build wall time | 1 h 43 | 4 h 34 (incl. 4 review rounds, docs, CI) | 1 h 56 |
| commits | 6 | 18 | 11 |
| user corrections of a spec misreading | 0 | 0 | 0 |
| spec reads during the build | 6, in 3 bursts at phase boundaries, none after the auto-compaction | 1 | 1 |
| measurements re-run | none | none | only the two the spec marked unreachable |
| departures | 8, none in the user report, 4 + 9 in the review brief | 8, all in § As built | 8, all in § As built |
| spec statements wrong against code or itself | 1 (§ Phases vs § Target shape on named sets) | 2 (`close()` on the cleanup list; "registry untouched") | 2 ("unchanged in behaviour" gate; "list is complete") |
| review findings the spec could have prevented | no result landed | ~5 (timer leak, projection, matcher map, partition rule, two closed states) | 3 of 7 (two tenets written after review, pass-through rule) |

What held (all three): unattended builds with zero corrections; premises
and measurements consumed as given, D1/P7/P1 never relitigated; an
assumed premise with a fallback (OPC P9, 64 KiB) implemented and verified
without a detour; § Phases held against a user push to collapse PR 2
(PDF, answered with no tool call); test standards used as a checklist.

What failed, recurrent: (1) facts about existing code stated outside
§ Premises carried no verification and shipped defects — gauge ×2, PDF ×1,
OPC's self-contradiction is the same class; (2) the Structure sketch was
followed literally — PDF's `callback_credentials.ts` produced the review's
only critical finding, gauge's file list omitted the projection; the
"sketches" hedge did not bite; (3) invariants held implicitly and written
only after review — PDF two tenets, gauge "one matcher map per kind";
(4) rules far from the code they bind or restated with drift — gauge's
partition rule in § Delivery, OPC's named-set rule in two sections, the
close-reason precedence never ordered; OPC's 10k words cost a `grep -n
"^#"` index at every phase boundary. Singletons to watch: non-goals that
close a state with one sentence became the gauge's two largest departures;
the org's alarm policy was absent and overturned a specified alarm; the
PDF spec drafted model-facing sentences that failed a prompt pass; the OPC
eval rung vanished with no report, and its departures reached the reviewer
but not the user (the user had deferred docs; the report is the build
skill's).

Proposed bar changes, not yet applied: A. a claim about existing code
outside § Premises carries sha and line or says unverified; B. Structure
names responsibilities and the invariant each protects, file names
optional, rejected shapes rejected by property; C. each phase in
§ Delivery names the sections that bind it, and the verification list is
answered item by item in the build report (the report half belongs to the
build/handoff skill); D. the first cold read also looks for a rule stated
in two sections with different answers. Keep unchanged: § Premises, the
summary block, the situations.

## 2026-09-21 — two more runs on the final text, and five builds in total

Runs `ae6b98fe` (spec/eval-configuration-matrix → built in `d732b40f`, a
separate session, PR #7358) and `81e8cdd7` (feat/eval-trial-record-and-facts,
built in-session). Both loaded the final step-2 text. Both in
`docs/loopy/specs/`. Reports in `build/cfg-report.md`, `build/trial-report.md`.

Spec phase: configuration 29 min (docs tree first), trial 30 min; both
dispatched the cold read beside the warm validation round (Codex and a
Fable voice); re-reads 20 and 22 tool calls, 5 and 7 min, against 30 and
27 on the first read. Labelled block present in both, grouped (15 and 20
lines, 4 gaps); journey words 0. Words: configuration 4,105 → 6,404 at
last spec commit (mean 32.7 w/s, 25% over 40); trial 7,296 → 10,270
(26.9/17% → 32.2/25%); the Design section grew 3,727 → 5,540. The checks
add prose and never remove it, and the sentence profile degrades through
revision. Every spec on the new bar (5.7k–10.3k) is longer than the old
corpus median of 3.9k.

Builds: configuration 9 h 19 wall (4 h 24 of by-hand screen runs), 13
commits, 2 review rounds, zero corrections of a spec misreading; trial 1 h
33, 6 commits one per § Delivery step, zero corrections, no review round,
nine new modules citing the spec's sections in their headers. Premises
reused in both; the configuration's onboarding gate re-verified eight
premises at source and all held.

Recurrent across the five builds (OPC, gauge, PDF, configuration, trial):
- statements about existing code outside § Premises found wrong: 4/5
  (gauge `close()` and registry; PDF "unchanged" gate and "complete" list;
  configuration `step_timeout_ms` "carried by the adapter"; OPC's
  self-contradiction) plus an unbound noun ("the catalog's level map",
  four greps);
- invariants asserted without a mechanism or written only after review:
  3/5 (PDF two tenets; gauge matcher map; configuration r1-critical "so
  the two cannot disagree", and recorded-vs-enforced manifest sources);
- state vocabularies without entry/exit rules or an unordered precedence:
  4/5 (configuration unmeasured/pending, r1 F5; OPC close reasons; gauge
  claimed-not-admitted, partial materialization; PDF over-delivered body);
- Structure sketch followed literally with harm: 2/5 (PDF credentials
  helper, gauge file list);
- verbatim model- or judge-facing text authored by the spec failing in
  reality: 2/5 (PDF failure lines; trial rubric sentence flaky on Bedrock,
  and a determinism escape clause that would have excused it);
- verification obligations dropped without a report: 3/5 (OPC eval rung;
  trial three; configuration said so for two);
- departures reaching the reviewer or a commit but not § As built / the
  user report: OPC, configuration (two), trial (docs deferred).
Singletons: a four-hour wall estimate that ran 1 h 18 (the bar already
excludes estimates); the gauge's org alarm policy; "except where the
judge answered differently" as a tolerance.

Held in all five: unattended builds; premises consumed, no measurement
re-run; ordered § Delivery executed as commits; the summary block and
situations; the phases holding against a user push (PDF).

Proposed bar changes, evidence now at 3–5 of 5: A. a claim about existing
code carries its path, and where a sha matters the sha, or says
unverified; a noun naming a code artefact carries its path; B. an
invariant names its mechanism or becomes a § Verification obligation, and
a recorded fact says whether anything checks it; C. a state list carries
each state's entry and exit rule, and an ordered evaluation is written as
an order; D. Structure names responsibilities and the invariant each
protects, file names optional, rejected shapes by property; E. text the
build will hand to a model or a judge is bound by what it must say, and
if written verbatim it is a premise that ran; F. § Verification
obligations are numbered so the build answers each, and each phase names
the sections that bind it; G. a revision replaces the sentence it corrects
rather than appending a clause, and the final reread cuts what the
revisions duplicated; H. the first cold read hunts a rule stated in two
sections with different answers.

## 2026-09-21 — the layered pass: format, tools, and the build gate

The user reframed the eight proposed rules as patches on one layer and
asked for root causes, formats that make the mistake visible, and
mechanisms over instructions, accepting that wrong claims about existing
code will keep happening and must be cheap to catch. Applied:

- Format (SPEC-BAR): Structure entries carry responsibility, owner, the
  invariant protected, today's file, and a placement sketch last; legal
  states go in a table (entered when, left when, written by); Wiring
  describes today in `Today:` lines read from the file while writing and
  the proposal in `After:` lines; a tenet closes with what holds it, a
  mechanism or a numbered obligation, and one with neither is struck or
  moved to its seam; obligations are numbered and answered by the build;
  text a model or a judge will read is bound by requirements, and written
  verbatim it is a premise that ran; revision by replacement; the Design
  example rewritten to show all of it. Summary sits under `## Summary`.
- Tools (`scripts/`): `check-refs.sh` resolves every cited repository
  path and `§ Heading` (package-relative paths resolve under a directory
  another citation established; other documents' headings are skipped);
  `spec-stats.py` prints words per section, sentence length, the longest
  paragraph and the summary block's shape. Tried on the five specs: the
  post-build trial tree reports only the files the build deleted; the
  configuration spec 2 misses, the PDF spec 3, all references to other
  documents or vendor paths.
- Build gate (handoff/pickup build.md and design.md): a spec's `Today:`
  lines are premises for the source check.
- Handoff (planlab `pl-loopy-handoff`, branch
  `docs/handoff-as-built-from-commits`, commit 0a3037deda, not pushed):
  § As built is assembled from the branch's commits, not from memory.

Validation: an Opus cold reader with seven scenarios resolved the gate
moving case (Today lines, re-read by the build), the state table, the
unheld invariant, the refusal message, the revision procedure and the
Structure order as intended, and flagged nine wording defects; seven
fixed (the disposition of an unheld invariant; the walk linked to the
table; the summary heading named; "the cut" disambiguated; the
reproduction line no longer contradicts "Settled"; the PR boundary
stated always; thresholds for the numbers; the example labels the owner;
the docstring's ordering). Two are pointers to files outside the read
set and stand.

Measure next: `Today:` lines present in Wiring and whether the pickup
gate re-reads them (transcript: reads of the cited paths in the first ten
minutes of a build); state tables present where a spec has states;
held-by lines on tenets and how many are struck at writing time;
obligations answered by number in build reports; spec growth through
checks (target: under a quarter); words per sentence at the last spec
commit against 27.7/19% (trial) and 21.9/7% (PDF). Reverse the Today
convention if the gate's re-reads cost more than the review rounds they
replace, or if writers fill Today lines from memory anyway (wrong Today
lines at the same rate as before).

Cold Codex review (`dotfiles-4f711dad/spec-skill-review-r3`, 2 min,
rulebook first, surfaces second, this log last): verdict ship after
fixes. Applied: the state-table example made coherent (failure and
absence rows, every exit named); the fallback example names the edge
where the premise becomes blocking; the cold reader always returns a
compact reconstruction, then corrections or "none"; the commit boundary
includes the project's index row; corrections replace and missing content
is added at its owning section; Behaviour's mechanism is one line
pointing at Design, the example trimmed to match; proposed placements are
sketches, not citations; thresholds are cues for a reading, not
diagnoses; the checker's header and the bar describe it as heuristic
with its exclusions, a clean run meaning no detected misses; the
statistics docstring says approximate; the headings named in order
instead of "five sections" plus two; the cold-read example tagged; the
report example labelled as the opening and decision portion; the
reader's boundary permits file-reading tools. Cut: the "twice the length"
multiplier and the "writing the line is how the writer finds out"
sentence. Kept against the review: "Writing a spec is a procedure, not
only a document" (it is the anchor for step 1's settle-by-running, the
user's framing); the design-it-twice paragraph (the pointer plus what the
document carries); "Leave out what isn't yours to pin" stays in the
closing rules rather than beside Design, since it covers tests, docs and
estimates too.

## 2026-09-21 — first run on the layered text (headroom, `3fa78b3c`)

A separate Go project (`~/dev/headroom`), spec `docs/specs/codex-support.md`,
three commits 9d361c8 → 691ec5c, unbuilt. The session loaded the current
text (scripts, Today lines, held-by, the re-read inputs all present).

Procedure: spikes ran before the consult (CODEX_HOME isolation, `login
status` latency, the usage endpoint, session sharing across homes, an
unstarted window measured twice); the consult round then the spec. In the
spec step: SPEC-BAR read, the six lessons read, then five minutes reading
the exact files the Wiring section describes (`app.go`, `accounts.go`,
`refresh.go`, `http.go`, `prepare.go`, `launch.go`, `usage.go`, `state.go`)
plus the vendor's source tree, `make check` and `make test-pty` run green,
the spec written at 09:34, `spec-stats.py` run before the commit, both
checks dispatched together at 09:35, re-read with inherited terms at
09:42, report at 09:47. Spec phase 21 minutes; zero user turns inside it.
Cold reads: 22 and 19 tool calls, 5 and 4 minutes.

The spec: 7,147 words (5,307 at first commit, +35%), mean 16.5 words per
sentence and 3% over 40 at both commits, so the revisions did not degrade
the prose; a 19-line grouped summary block; zero journey text; every cited
path and heading resolves. Structure entries carry Owner / Protects /
Today / After; Wiring has five Today and five After bullets, each Today
naming its file and symbols; six tenets each close with a held-by line
naming a mechanism or an obligation number; four tables (row identity,
reset states, allowance order, health and eligibility order, all with
entered-when columns); seventeen numbered obligations mapped onto four
phases; seven premises with measured or from-source bases, two assumed
with fallbacks that move a number. Eight Today claims checked against the
source by this pass (prepare/prepareWith and the parallel health query,
Assemble's newest-observation choice, Start/fetch/interpret, the picker's
fields, Prepare's order and ExecPath's argv, CooldownMax and spacing(),
FreshWindow, the three ParseLimits call sites): all eight hold.

The re-read still found a cross-section contradiction (the parse
dispatch could not feed the identity check as written), an obligation
numbered out of order, two terms and six gaps; the last revision closed
them and was not re-read, which the report says. Growth through the
checks stayed above the quarter target, on design content (the allowance
state, the spacing floor, bootstrapping).

No change made from this run. Next evidence: the build on
`codex-support` — whether the pickup gate re-reads the Today lines,
whether obligations 1–17 are answered by number, and which departures
appear against the four tables.

### The headroom build (same session, after `/compact` at 09:52Z)

Report in `build/headroom-report.md`. Four phases in 35 minutes (09:52 →
10:27Z), 74 files, +7,356/−970; docs, two review rounds (a warm Codex
voice continuing the validation session beside a cold one) and their fixes
by 12:11Z. Zero corrections of a spec misreading across ten user turns;
both review voices returned no foundational objection.

Today lines: the build read the spec once, then every file the `Today:`
lines name within 35 seconds, all before the first edit, and no Today
line was wrong. This happened from the user's kickoff prompt, not from
the pickup gate (no brief was picked up). Premises were reused; the one
re-derivation was a 25-second grep of the installed binary for the seams
the source-tree premises named.

What the spec did not hold: (1) a Structure entry's Protects line, "no
operation accepts a scope beside an account or an account list", had no
obligation behind it and was violated within the hour (`setOf(scope,
list)`), the cold voice's critical finding; tenets carry a held-by line,
Protects lines do not. (2) P3 was measured over a body whose
`rate_limit_reached_type` was null, so the allowance rule bound a field
the measurement never exercised; the source reading took it for a string,
it is an object on the wire, and round 2 found it. (3) The build's report
was organised by commit and answered none of the seventeen obligations by
number; 12, 14, 15 and 16 were satisfied nominally (a hand-routed page
test, instant stubs, a fixture name both vendors share, equal percentages
in a column test) and one promised test had been truncated away by a
later edit. The spec bar's "the build answers each number" lives in
SPEC-BAR, which the build never reads. (4) An unresolved term, whether
`auth_mode: null` is present or absent, cost a review exchange; the
build's reading stood.

Reviews: roughly half of round 1's findings trace to the spec (the
aliasing instances under obligation 2, the Protects invariant, the null
versus empty reason term, the offline plan with no owner); the rest were
ordinary (the 401 wrapper, the rounded percent, the pty harness leaking a
real root).

Applied from this build: a Protects line closes with what holds it, the
mechanism or the obligation number, as a tenet does, or is struck or
demoted; the Verification section opens with one line addressed to the
build asking for each obligation answered by number as pinned, nominal or
skipped, with the reason, since the spec is the one surface the build
reads. The Design and Verification examples show both. Measure next: the
share of Protects lines with a held-by, and whether the next build report
answers by number and marks nominal tests as nominal.

## 2026-09-21 — two runs on the text with held-by lines and the build line

Both sessions ran on `claude-fable-5-1` and loaded the skill at `cf402d1`
(the bar text with "as a tenet's held-by line does" is in both
transcripts). Sessions: `6814be22` (planlab, `feat/eval-matrix-runner-and-judge-comparison`)
and `5b4757dc` (planlab, `perf/large-schedule-script-cost`).

### The eval matrix spec (`555a015ba1` → `f6e29b78c5`)

Design consult first (`consult-r1/codex`, 5 min), three user decisions,
then `/write-spec` at 12:27Z. Step 1: 13 grounding reads in 8 min, no
spikes, since every premise is a code-shape claim. Written at 12:35Z at
8,142 words. Checks in parallel: cold read (Opus, 35 calls, 5.9 min) and
the warm validation round (`consult-r2/codex`, resumed by job path,
7 min). The first read returned 7 terms and 15 gaps, one load-bearing
(whether the deployed endpoint refuses a record in the new observed
state); the writer read the endpoint and settled it: opaque on submit,
decoded on read, no nightly hold. The consult returned 12 findings, 11
adopted. The revision was a whole-file `Write`: 10,639 words (+31%). The
re-read was told "rewritten whole", so its scope was the whole document:
23 calls, 6.0 min; it found two state conflicts (a deadline attempt's
phases against the state table; the retry-budget arithmetic) and three
unnamed things. 14 edits, +4%. A third read on the changed sections:
27 calls, 6.3 min; one genuine contradiction introduced by revision 1
(moving the screen's long cases into the nightly's directory against the
spec's own "nightly unchanged" goal) and eight clarifications. 11 edits,
+2%. Report at 13:05Z: 38 min in the skill, 18 of them cold reads.

Final: 11,305 words, the largest of the eight specs so far; 19-line
summary in four groups; 6 tenets and 13 Protects lines, every one with a
held-by; an 11-row attempt state table; 19 `Today:` lines (three
hand-checked at the spec commit, all true); 15 premises, 12 with an
Establishes line, 1 with Does not establish, 2 with fallbacks; 15
obligations under the build line, which the writer rewrote with the
definitions inline after the first read. Prose sentences 25.3 words
mean, 74 of 422 over forty (17%), concentrated in Verification Observe
lines (12), Behaviour After lines (11), Premises (11), API (10) and
Wiring (8).

What the writer ignored, four times: `check-refs.sh` printed "11
unresolved" on every run, and `spec-stats.py` printed 12% → 17% → 18% →
18% over forty with a 283-word "longest sentence". Neither reached the
report. The eleven are all sketches (`matrix/plan.ts` after "sketched
as", which the bar itself says is not a citation) plus the model slug
`x-ai/grok-4.6`; the 283-word sentence is a table row. Both tools cried
wolf, and the honest numbers (0 misses, 17% long) were buried under the
false ones. Engine defects, both.

### The select vocabulary spec (`0fa6c8914f`)

No design consult; a user discussion, then `/write-spec` at 12:26Z. Step
1: 29 calls in 8 min, four of them spikes (classifying 144 production
refusals under the proposed rule; comparing a staged file's keys against
the schema per entity; the literal-select share; distance-2 suggestions),
plus a frozen install, a fixture conversion and a bundle build. Written
at 12:34Z, measured, two sentences fixed, committed. Cold read (Opus, 39
calls, 5.6 min) and a fresh approach consult (`consult-r1/codex`, 5 min)
in parallel. At 12:37Z, before either returned, the user said "implement
end to end … defer doc updates", so the spec was never revised: the
findings went into the build and six spec-text ambiguities are listed as
owed in the session's `deferred-doc-pass.md`.

Final: 3,867 words, 15.9 words mean, 4 of 223 sentences over forty (1%);
16-line summary in four groups; 5 tenets and 4 Protects lines, all with
a held-by; two verdict tables; 8 `Today:` lines (three hand-checked,
including "two entries" in the alias table, all true); 6 premises; 10
obligations; every reference resolves.

The cold read on this small spec was the richest yet: the verdict table
let the reader name a legal state the table lacks (`{project: '*'}`
alone); it found the fallback premise contradicting obligations 2 and 3,
the same finding the consult reached independently; the derivation of
keys for record and union entities; four alias hard cases; the reversal
of a recorded seam decision with no review; the pass line of obligation
9; and "pinned, nominal or skipped" as terms nowhere defined. That last
one is the bar's defect: the rule text defines the three words and the
example line does not, and both writers copied the example. The eval
writer added the definitions after its read; the select writer never
got the chance.

One premise broke in the build: "the schema import adds nothing material
to the sandbox bundle. Settled." Its basis was real (one schema already
in the bundle) and did not establish the claim (the table schema drags
the XER parser stack; the vocabulary ships as generated data). It was the
one premise of the three settled ones without a Does not establish line;
the two that carried one held. One observation, noted for the count.

The build: library commit 15 min after the spec (1,688 lines), the
model-facing commit 8 min later, a paired eval of five trials per arm
(0 of 5 → 5 of 5), a corpus read by nine subagents, then `/review`. The
build report was organised by commit and did not answer the ten
obligations by number, the second build in a row; here the user's
"commit at milestones" shaped the report. Same session, no compaction,
so this was not a cold-artifact test of the spec.

### Disposition

Held constant: the block, the held-by lines, the state tables, the
Today lines, the build line, parallel checks, the warm resume. Applied:
the checker skips a path on a line that calls it a sketch and a token
whose extension is digits; the stats leave table rows out and count the
tables; the Verification example line carries the three definitions and
the rule points at it. Rerun on the three latest specs: every reference
resolves, and the eval spec's honest count is 75 of 412 over forty. A
premise cue (settled premises with no Does not establish line) was
proposed on one observation and dropped as overfitting. Measure next: whether a clean checker and an honest
sentence count get acted on or reported; whether a build report answers
by number (0 of 2 so far).

## 2026-09-21 — the prompt-engineering pass over all three surfaces

Requested as one revision toward short, clear instructions with examples
over prose, and no overfitting to single runs. Rewritten whole: SPEC-BAR
3,684 → 3,111 words, SKILL 1,416 → 1,229, COLD-READ 490 → 427, with all
ten examples kept and the Design example cut by one entry. Cut: incident
narration, mechanism narration, procedure the model derives, the Readiness
bullet (its content lives in the done condition and the gate sentence),
the "Current, searchable names" rule (folded into References resolve).
Merged: Intent and Tenets under one heading; Emphasis and Scope kept as
two short sections since SPEC-BAR cites § Scope.

Cold read (Opus, eight scenarios, 2.3 min): every scenario answered from
the files; one contradiction found and fixed (the failed-invariant rule
had different outcomes in Tenets and Structure; Structure now defers to
the tenet rule); the obligation vocabulary was defined only in an example
the file calls "a form", so Verification now opens with the example's
first line as written; the override sentence became a four-item list with
"the checks" scoped to step 4; "documentation bindings" and "the baton"
replaced with plain words; reasons added for the time box, the own
commit and the reader's model. Left as is: the consult is not re-run
after a revision (the cold read is), and the forty-word cue keeps its
number.

## 2026-10-02 — the ASD-STE100 question: names, bounds and deciders

Asked: whether to adopt ASD-STE100 (Simplified Technical English), a
controlled language people were recommending for agent writing, and how to
fit it to specs, folded into the existing rules with no section of its own.

Corpus: obelisk index, user messages carrying
`<command-name>/write-spec</command-name>`, not sidechain, 2026-09-21T14:00Z
to 2026-10-01: 15 messages, 14 sessions (09-21 → 09-29), all Claude, all
worktrees of one repository (planlab). Cold reads: sidechain agents whose
first message opens "You are the cold comprehension reader", last assistant
text read whole through `raw()`: 33 reads, 19 of them re-reads. Queries,
outputs and the per-term table: session scratchpad `e74b8435…/consult/`
(`q-*.mjs`, `cold-reads.json`, `first-read-terms.txt`, `term-classes.tsv`),
ledger `write-spec-frictions.md`. No earlier session discussed STE.

Findings. The 14 first reads list 96 unresolved terms in item 2, 3 to 11
per run, median 6.5, beside 20 to 50 terms each resolved from the docs
tree. One rater's primary class per term, terms / sessions of 14:

| class | terms | sessions |
|---|---|---|
| a definite phrase two existing things fit ("the run id") | 26 | 12 |
| one word, two meanings, in the spec or against the docs ("owner", "hold") | 13 | 9 |
| one thing or rule in several wordings ("exceed" / "reach" the ceiling) | 6 | 5 |
| a count, window, set or limit with no value, unit, scope or edge | 18 | 9 |
| a pronoun or ellipsis with no referent given ("the next one") | 8 | 5 |
| a decision the spec never made, reported as a term | 21 | 12 |
| a coined label with no findable referent | 4 | 3 |

The line between a loose word and a missing decision is soft. The voice
moved four rows to "missing decision" on its own reading, and a check of
those four against the merged specs found three passages now stating a
value, a set or a rule the first reader found absent, and one ("the
largest relations … a page byte target … a total ceiling") merged
unchanged, so the build chose. The merged files carry As built sections,
so the check shows the final wording and not when each binding arrived.

Prose since 09-21, from each run's logged `spec-stats.py` results: last
measurement 14.6 to 23.8 words per sentence, 0% to 14% over forty; 13 of
the 13 runs measured twice grew. Split at the median of first-measurement
sentence length, the seven shorter runs averaged 7.1 first-read terms and
the seven longer 6.6: no association, on fourteen runs, between mean
sentence length and unresolved terms.

STE100 against these: its one-meaning-per-word, one-term-per-thing and
unambiguous-pronoun rules match three classes; it has nothing for counts
and bounds or for missing decisions. Read from a third party's summary of
Issue 9, not the standard. The agent skills that popularised it report
compliance with their own linter, and one says in its README that this
measures rule obedience, not what a reader sees.

Consult (codex gpt-6.1-sol, one warm voice, `dotfiles-4f711dad/consult-r1+6`
→ `consult-r2+3`): no foundational objection. Its blind read reached the
same shape. Adopted from it: the problem is unresolved referents,
predicates, scopes and decisions, not wording alone; a bound rule that
accepts "a premise will set it" hides an open choice; a flat checklist of
attributes would make writers invent resets and anchors; aliases across
code, screen and docs are mapped, not flattened; a renamed label does not
make a decider findable; the first draft's window example left open the
edge its rule demands; the stager example overstated what the code does.
Not taken: a paired-draft experiment before shipping (the voice agreed in
round 2 that it is not a prerequisite).

Changes, SPEC-BAR only:
- § Writing rules: the naming half of "One claim per sentence" became "A
  name points at one thing" (say which of two existing things; a project
  word keeps the docs' meaning; aliases mapped once; the noun repeated
  where a pronoun leaves a choice), with a second example pair.
- § Writing rules: "Numbers keep their scope" became "A limit, a count or
  a set says what it covers", each attribute tied to the kind it applies
  to, a value or its determining rule, an open choice a gate; one example
  pair.
- § Shape: a restated headline uses the home's terms and numbers.
- The person who settles an open question is the decider, by name or by a
  role the docs resolve; where the writer has neither, the spec gives the
  role and the report says the name is missing (§ Delivery and its
  example, § Before you finish, the summary example). A gate is reported
  with "the person who can settle it". "Owner" stays for the module that
  owns a responsibility.
- § Design's fallback example states its trigger and its rule ("if the
  measured p99 exceeds 16 MiB: raise the bound to twice that p99") where
  it said "plus margin", and its assumption is a p99 over a dated window,
  the quantity its check measures.

SPEC-BAR grew from 3,111 to 3,546 words, the two rules and their example
pairs.

Rejected: STE's 20- and 25-word caps and six-sentence paragraphs (the
forty-word cue stays, as on 09-21); its dictionary, part-of-speech, tense
and punctuation limits (no first-read finding traces to one); a named STE
section or a linter (the owner's call, and the measurable rules are the
ones with no finding behind them).

Validation: two Opus cold readers on the changed bar, each given draft
sentences from the corpus and asked what the bar makes the writer do. The
first (seven scenarios, 2.3 min) answered five as intended and found eight
defects, six fixed: an open value had three routes (the new rule, the gate
definition, Delivery's technical-unknown line) and now follows § Premises;
no move existed for a decider nobody can name; "two things that exist"
excluded a proposed thing; "qualify it" had the ambiguous pronoun the rule
warns of; the rewritten fallback had no trigger; the name-or-role clause
had two homes. The second (four scenarios, 1.7 min) confirmed those routes
and found seven more, five fixed: a fallback demanded of every proposed
value against § Premises asking it of an assumed one; the fallback
example's assumption was a maximum checked by a p99; "can name neither …
gives the role"; a bare basename in the example that asks for a path; "a
report is held" in the rule that uses "hold" as its two-meaning word. The
last revision was reread by the writer, not by a third reader. Not tested:
a live `/write-spec` run on this text.

Deliberate keeps: the avoid cases under both new rules, since the default
being displaced is a sentence that reads complete to its writer; the
decider named in the Delivery and summary examples, so the form shows a
findable person (the second reader flagged that a writer could copy the
name; the examples' "a form, not the project at hand" line is the guard);
the good bounds example settling "distinct" one way, since it shows the
settled form and the rule above it routes the open case; the restatement
sentence in § Shape beyond the added clause (both readers questioned
"the headline" and the pointer, wording older than this pass).

Status: unvalidated. Measure over the next ten runs, one outside planlab
as exploratory: item-2 and item-3 findings at the first cold read,
deduplicated by the implementation choice left open, against a baseline
adjudicated the same way (the 96 raw findings are not that baseline); each
finding's state in the final spec (closed, blocked, unresolved) and the
build-side choices the survivors caused; values or sets the spec commits
to with no basis and no fallback; draft growth. Revise or remove a clause
that repeatedly induces unsupported values, false gates or extra content;
remove the added rules if comparable runs show no repeated benefit.

Owed to the next pass: unseeded whole-document cold reads of several
final specs, to test the voice's doubt that a re-read inheriting resolved
terms can miss a gap a changed section opens. Outside this skill: "explain
in plain terms" in 19 of 62 write-spec sessions since 09-01 (4 of 27
messages after 09-21), aimed at chat reports, not spec text.

## 2026-10-04 — first run on the 10-02 text, against the last run before it

Pair, both planlab on the office mini, both 2026-10-02, read from the
mini's obelisk index and the branches' commits:

- New text: `2c408cef`, `perf/end-of-run-summary-off-terminal`, spec
  `docs/loopy/specs/2026-10-02-conversation-summary-owned-by-the-thread.md`,
  `48737f64fe` → `ce9a36ecc7`, unbuilt. The session `cat` the bar at 15:39Z
  and its output carries "A name points at one thing" and "A number with
  no basis settles neither".
- Old text: `d4cdf757`, `infra-runtime/worker-liveness-exit-on-fatal`,
  spec `docs/loopy/infra/specs/2026-10-02-pool-processes-exit-on-fatal-error.md`,
  `a4bc712c2f` → `6fe2931ae5`, then built. Its read of the bar carries
  "Numbers keep their scope".

| | new text | old text |
|---|---|---|
| words, first → last spec commit | 6,290 → 8,978 (+43%) | 4,431 → 6,460 (+46%) |
| words per sentence, first → last; over forty | 14.3 → 14.7; 1, then 2 | 16.6 → 17.9; 1, then 0 |
| item-2 terms, first cold read | 8 | 4 |
| item-3 gaps, first cold read | 12, plus 6 small | 7 |
| last cold read that returned (pass) | 3 terms, 7 gaps (3rd) | 5 terms, 7 gaps (3rd) |
| validation consult rounds in the phase | 3 (`consult-r2`, `-r2b`, `-r2c`) | 1 (`consult-r2`) |
| phase, invocation → last spec commit | 15:38 → 22:47Z; 18:43 → 22:47 a reader stalled twice | 12:40 → 13:29Z |

The first read's eight terms, by the 10-02 classes: two phrases two
existing things fit (today's eight-message trigger; "a legacy thread" as
pre-change or legacy-host), two one-rule-in-two-places, two counts or sets
without scope ("the last three exchanges", "purged text"), one word with
the codebase's other meaning ("continuation"), one missing decision. The
old run's four: two phrases two things fit, one rule in two places, one
"its own" with no referent. Per thousand words, 1.3 against 0.9. One pair
on changes of different difficulty (two hosts, a migration and purge
semantics against two process shells) shows no reduction at the first
read; it cannot show an effect either way.

Visible in the new text:
- The decider rule landed. "Qiushi decides, as product owner. Nothing in
  the build waits on it", and the replay's failure choices are "Qiushi's";
  the old spec has "Open: none" and module owners only.
- The count rule's shape appears in revision. "The last three" became the
  three newest send rows before the current input, with the current send,
  a wake, an access continuation and an auto-retry each placed. The spend
  category's observation start, which the second reader called "no
  defensible literal value", became a determining rule (the planned deploy
  day, moved by whoever runs the release if it slips) with the cost of
  either error stated, rather than a date. Whether the bar or the cold read
  produced either cannot be separated here; neither was in the first draft.

Cost: no added cost traceable to the new rules. The long phase is the
validation consult continued twice and a final reader that returned no
text twice (an agent stall); the writer retried once, reread the changed
sections itself and reported the read as not completed, unprompted, so no
instruction is added for it. Every re-read that returned found a real
contradiction in the changed sections (adoption onto a purge's epoch-only
row; adoption of an errored run's summary), which bears on the deferred
question about scoped re-reads: here they caught what the revision broke.

No change made. Run 1 of the ten the 10-02 entry asks for; the pair is not
the adjudicated, deduplicated baseline that entry names.

## 2026-10-29 — the size bar (improve-tool pass, fork of mini `4404a72d`)

**Corpus.** The user's October planlab specs: 51 files under
`docs/**/specs/2026-10-*.md` whose adding commit is by qiushi.yann, read at
`develop` a5184d2a1f9. Develop squash-merges, so a spec's revisions are not
on it. Each was measured up to its first `## As built`, `## Owed` or
`## Progress` heading, counting words outside code fences.

- **Size.** Median 7,827 words (p25 2,239, p75 11,153, max 17,506). That is
  against 3,885 at first commit in the 09-18 corpus and 5.7k–10.3k for the
  five builds on the 09-21 bar. Design holds 49%, Verification 14%,
  Behaviour 8%, Delivery 6%, and Summary, Intent and Tenets about 4% each.
  Within Design, API, Premises, Wiring and Structure hold about 18% each.
- **What the words are.** I read a sample of long paragraphs in
  `changeability/specs/2026-10-21-m2-variation-decided-once.md` and
  `specs/2026-10-25-instruction-pages-loopy-follows.md`.
  - Most of it is binding design: rules, owners, paths, and premises with
    evidence. No drafting journey.
  - The build's own work also appears: a Verification obligation
    enumerating six test cases, and numbered Design items of 500–990 words
    that walk transport and gate mechanics step by step.
- **How builds read them** (obelisk, both machines, Read, Bash and Grep
  calls on `/specs/2026-` paths since 10-01): 2,082 `sed -n` ranges, 926
  heading greps, 533 Read calls with an offset or limit, against 150 whole
  Reads. No Read on a spec failed for size. The counts include writers and
  reviewers as well as builders.
- **The user's words.**
  - mini `683c9858` (10-24): "update the spec holistically with our
    decisions, distill where discussion and other options is no longer
    needed after the decision, and keep it high level without
    implementation details".
  - `a1d22ac5` (10-22), as /write-spec arguments: "more details (the level
    this skill asks for) for pr1 and leave more empty room for pr2 (only
    the high level design goals)".
- **The 09-18 reversal condition.** It read: "specs grow past the current
  medians with no fall in build-side discoveries". The growth half holds.
  Build-side discoveries were not re-measured in this pass.

**Changes.**
- SPEC-BAR **Size**: about 4,000 words for a one-PR change. Past 6,000, cut
  what the build owns and what restates a decision. The done condition
  says under 6,000, or the report names the decisions that earned the
  rest. "High level" is bound to § Before you finish, not to the
  interfaces, states and wiring that bind.
- Verification: an obligation names what is observed, not the cases.
  "Leave the build" covers per-case lists inside an obligation.
- SKILL step 4: a fold that adds words pays with a cut from what the build
  owns or what restates a decision. A finding's reason stays, stated
  without the round.
- SKILL step 5: the report states the size and the growth since step 3's
  commit, when there is one.
- § Scope: a later phase gets its goals, boundary and binding decisions.
  A premise that gates the whole change still settles now.
- `scripts/spec-stats.py`:
  - A `size` line counts every word outside code blocks. The old counts
    dropped tables and indented lines, which are a median 3% and up to 35%
    of a spec.
  - `--against <rev>` prints each section's growth since that revision.
  - Fixed the stale "§ The summary" in its summary hint.
- Plainer sentences: SKILL 27.8 → 22.1 words per sentence, SPEC-BAR 28.8 →
  25.9. Both sizes are held at their records (body 1,207, total 6,163). The
  additions were paid for by compressions, and the "Strip the journey"
  bullet was folded into the opening.

**Parity read** (headless `claude -p --model opus`, read-only, old files
from `git show HEAD`; report in the fork's scratchpad `f3/parity-report.md`).
- Restored: "on the current branch" at step 3, "and numbers" for a
  restated headline, the before/after flow as a permission, and the
  journey staying out of a fold (as "stated without the round").
- Six risky additions, each resolved:
  - the undefined size condition;
  - a fold cut with no target;
  - an unbounded "high level";
  - the counter missing indented lines and tables;
  - `--against` with no commit under "don't commit";
  - a later-phase rule that could defer a gate.
- **Deletions to watch:**
  - Re-running `check-refs.sh` after the fold is no longer named; the done
    condition's "every cited path and heading resolves" carries it. Bring
    it back if a build meets a dead `§` reference added by a fold.
  - "adapt it to the change" is folded into "a bar, not a form".

**Eval** (`~/dev/agent-experiments/cases/write-spec/idempotency-spec.md`, new).
- Fixture `jobq-plan`, with the spike case's settled premises handed over
  and "skip the checks". Red bf59df1 against WORKTREE, n=3 each.
- Agent Opus 5.5 on the subscription; judge Claude Sonnet 5.5 (default).
  The fixture is a toy repository; nothing private left the machine beyond
  the rollouts and the judge going to Anthropic.

| check | red | new |
|---|---|---|
| schema, resend, header, workers, cli, open, committed | 3/3 each | 3/3 each |
| build-owned (no function bodies or per-case lists) | 0/2 | 2/2 |
| report-size | 0/3 | 3/3 |
| size, words outside code (median; range) | 3,226 (2,817–3,303) | 3,193 (3,061–3,584) |
| Verification words (median) | 550 | 386 |

- The case shows the per-case rule and the size report working, with no
  loss of a settled decision.
- It cannot show the bar shortening a spec. A 225-word plan yields about
  3,200 words at both revisions, under the 4,000 bar.
- A case that tests the cut needs a design that drafts past 6,000 words.
  None exists yet.
- `green` is 31a662c, the commit that shipped this pass.

**Decided by the user** (10-29, on the recommendation): 4,000 and 6,000
stay fixed numbers for a one-PR change. A larger change leaves by the
report naming the decisions that earned the length, so the bar scales
without the writer guessing a change's size up front. Reports that name
"earned" past 6,000 as a routine (the reversal signal below) are the cue to
scale the numbers instead.

**Next pass compares** the user's specs written after this commit against
the October median of 7,827 words before As built:
- size at first commit and at the final revision;
- the growth the report states;
- whether build sessions read whole (whole Reads against `sed -n` ranges
  and heading greps);
- build-side discoveries (departures, review findings a spec could have
  prevented), the half of the 09-18 condition this pass did not measure.

**Revise or reverse if:** a build misses a binding decision the shorter
spec dropped; the cold read starts returning gaps in Design that earlier
specs covered; or reports name "earned" past 6,000 as a routine.

## 2026-11-10 — one cold read; size against what builds do (improve-tool pass, mini2 `427f5995`)

**Ask.** The user finds write-spec slower and more verbose than it should
be, thinks writing answers back helps, and suspects the consult's revision
rounds are mostly wording or conceptual. Later the same day: they never read
the spec; its worth is as the anchor a long build returns to across
compactions; is a size cap empirical or arbitrary?

**Corpus.** Obelisk on all three machines. Runs: user turns holding
`<command-name>/write-spec`, 9 since `31a662c` (10-29), 8 planlab and 1
itell, 7 driven; the ten before it for timings. Specs at each commit from
planlab's object store on mini2 (7 of 9; two sizes are the reports' own).
Consult results from mini2's envoy store (10 voices, 5 runs). Builds: 56
sessions sent `implement-spec` since 09-18, 49 with a size at the version
the build read. Ledgers and raw files: that session's scratchpad,
`ledger-B.md`, `ledger-D.md`.

**Comparisons answered** (10-29's "next pass compares").
- Size: first commit median 5,971, final 6,810, against October's 7,827.
  None near 4,000. Growth through the checks: median +12%.
- The report: 9 of 9 state the size, 8 of 9 the growth, 7 of 9 are over
  6,000 and name what earned it; the other two sit at 5,904 and 5,999. The
  10-29 reversal signal fired.
- How builds read: whole once (9 of 9), then 111 `sed -n` ranges and 92
  greps against 34 whole reads.
- Build-side discoveries: review found a serious build bug in at least 3 of
  8 builds traced; none traced to a spec gap.

**Observed.**
- **Where the time goes.** Invocation to first write: median 13 minutes.
  Checks to report: median 37, which is 60 to 70% of a run. One cold read
  takes 9 to 15 minutes; two cost 23 to 26 minutes of checks, three 37 to
  42. The consult returns in 5 to 10, as a continuation of the design round.
- **Cold reads do not converge.** Gaps per pass: 10 → 9 → 6, 12 → 4 → 6,
  12 → 9 (floors; stored reports are capped). Seven of nine reports say the
  last fold was never re-read. In the third-read folds of four runs about
  21 of 59 hunks change a rule; the rest pin wording or cut.
- **The reader's model.** Step 4 named `opus`, "a different model from the
  writer's"; the writers ran Opus, and four reports flag it.
- **The consult is not the wording round.** Its voices spend 55 to 75% of
  their words on code-cited breaks and about 10% on tenet verdicts. Both
  voices ran `4d9f0eae`'s proof method and broke it (fold
  `251e4652701→8105c458db2`); `dab6cfd3`'s fold scoped a rule that would
  have refused every in-process snapshot. Across six itemised runs the
  design consult and the spec checks removed about 14 rules that would have
  been built wrong (ledger C2).
- **Checks also add what is later removed.** `f9153d42`: a cold read's
  claim that the chat does not remount became a `Today:` line and a rule;
  the build removed it ("I got this wrong in the spec"). `56d867aa`: folds
  grew symlink handling from 3 to 9 mentions and added a frame re-proof;
  review cut both ("production holds 0 in 40,283 rows").
- **Write-back** took two minutes in each of the two runs that did it,
  just before `/compact`.
- **Size against use** (49 builds, 1,959 to 12,797 words). After 77
  mid-build compactions: 3 whole re-reads, 47 range reads, 2 greps, 25 with
  nothing in 40 calls, of which 20 came back before the next compaction.
  Rank correlations with size are near zero (re-read share −0.02, spec
  edits 0.13, departure mentions 0.13); the one correlate is the change's
  own size (0.29). Rules forgotten: 2 of 56 builds, both in the Summary.
  Builds name obligation numbers (509 mentions, 50 builds) and `§` headings
  (325, 44 builds); tenets 52 mentions in 17 builds. One clean build sits
  under 4,500 words, so a cap there cannot be tested either way.

**Verdict on the hunch.** Slow and long: yes. The consult rounds as the
cause: no. The cost is the cold-read loop, and a cap would cut binding
design to no measured gain.

**Changed.**
- SKILL step 4: both readers once, one fold. An ambiguity is resolved where
  a builder taking the reader's guess would build wrong. What the reader
  says the code does is checked at the file. A finding that asks for
  handling names what reaches the case, or the case becomes a non-goal.
- The reader's model is no longer named.
- SPEC-BAR Size: no ceiling. A binding rule sits under a heading that names
  it or in a numbered obligation. Past about 6,000 words, cut what the
  build owns before adding more. The done condition drops the word test.
- SKILL step 5 drops "names the decisions that earned it".
- The opening no longer says the user approves the document.
- `implement-spec` (TabType): reread § Summary and § Tenets after each
  compaction.

**Cuts, with what each guarded.**
- The re-read loop and COLD-READ's two re-read inputs: a fold that changed
  the reconstruction going unread. Bring back at comparison 2's signal.
- The 6,000-word done condition and "earned": drift back toward October's
  sizes. Bring a number back if run time grows with size.
- "let me read it first": a user who reads the spec before the checks. Not
  used in the nine runs. Bring back on the user's word.
- "on the `opus` model, a different model": a reader that shares the
  writer's blind spots. No run shows it mattered either way.
- "a fold that adds words pays with a cut": growth through the checks.
  Bring back if run time grows with size.

**Not established.** Whether a build with the code open would have caught
the consult's findings itself. The first folds, hunk by hunk. Whether the
`implement-spec` line survives a compaction. Tokens and cost.

**Verified.**
- *The existing guard case* (`~/dev/agent-experiments` `write-spec/idempotency-spec`,
  run `write-spec-cand-1110`, the revised skill as a directory, n=3, Opus
  5.5, three judge passes): schema, resend, header, workers, cli, open,
  committed and report-size all 3 of 3. Sizes 2,221, 2,653 and 2,613 words
  against a median 3,193 at `31a662c`; Verification 325, 325 and 335 words
  against 386. The judge marked build-owned down (0.17 over two decided
  runs) from transcripts it says were truncated; read whole, the three kept
  specs carry numbered obligations that name what is observed and no
  per-case lists. The case runs with "skip the checks", so it does not
  exercise step 4.
- *Step 4 itself* is untested: no replay holds a consult and a cold read.
  Its claim is comparison 1, measured on the next live runs.
- *By reading:* a fresh reader ran revise-prompt's pass over every touched
  surface with none of this pass's reasoning. For write-spec it found two
  things, both fixed. Step 4 still said a fold that adds words pays with a
  cut while the bar now asks for cuts only past about 6,000 words: the
  step's sentence went (it guarded growth through the checks, median +12%;
  bring it back if run time grows with size). And "the reader opens no
  code" overstated COLD-READ, which only leaves code unrun: the reader in
  `f9153d42` did cite a file. It also found consult's Traps bullet still
  sending every trap to "the spec's test plan" as a planned case; consult
  now sharpens a § Verification obligation when something reaches the
  case, and names a non-goal when nothing does.

