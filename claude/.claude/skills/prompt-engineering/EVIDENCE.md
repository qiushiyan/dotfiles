# prompt-engineering — evidence log

One entry per mining pass over the sessions that read or invoked this
rulebook, and since 2026-11-04 over the two workflow skills that read it,
`write-prompt` and `revise-prompt`; counts are written so the next pass can
re-run them. Passes run under `improve-tool`; queries are obelisk scripts
over `tool_calls` reads of the file and user turns naming it.

## Decisions that stand

- **The rules and the review pass live in this file;** `revise-prompt` is the
  fixing procedure that reads it first, `write-prompt` the writing one
  (2026-12-01). Read-only reviewers are sent here by path, never to
  `revise-prompt`.
- **Two model-invoked workflows over one manual rulebook** (2026-11-04),
  reached by path, since the Skill tool refuses a manual-only skill.
- **`writing-for-agents` is not a second authority:** kept only for
  `SKILL-MECHANICS.md` (2026-09-04); its ideas live here in this file's words.
- **The judge rule against written-out reasoning is also in `write-prompt`,**
  deliberately, because the pointer alone lost it (2026-11-04).
- **One example pair stays inline,** beside the mechanism check it serves
  (2026-10-28).

## Open comparisons

- **Does reading the rules change a review?** Reach is settled (2026-12-30):
  37 of 53 Claude reviewers whose brief named this file read it, against 1 of
  24. Blind-grade paired Claude and Codex reviews of the same PRs on their
  model-facing findings. Check too whether a voice sent here only by
  `consult/VOICE.md` arrives (0 of 6, not filtered for model-facing work).
- **Leave the method open** (2026-12-30): sessions in which the owner asks
  that a brief, handoff or skill not dictate, against 23 between 10-21 and
  12-30. The rule rests on those asks, since replays tie. Cut it if they do
  not fall and a prompt written late in a long session, with no template,
  shows no dictating either.
- **Restored rules** (2026-12-01): case `polish-bans-done`, "positive" 0/3
  at both `bdc9ec9d` and the rewrite. Cut "Say what to do" if a month of
  polish passes still keeps non-boundary bans and the case cannot be made to
  separate the arms.
- **Stops rule** (2026-11-10): hand turns asking what waits, against 27 and
  22 in 84 sessions; cut the rule if they do not fall.
- **House guide size** (2026-11-06): planlab's guide under its 26 KiB
  ceiling, edits into owning entries.

Retired, superseded by later passes: the Edit-row delta sign (2026-09-04,
09-08; too thin, most writes go through Bash), the structure-ask share
(09-08), the register findings rate (09-25), builder's-frame naming
(09-28), description firing counts (10-28; skill-sync's budget now holds
them), and the dated-clause count (10-30).

## 2026-12-30 — leave the method open, and a mindset line earns its place

**Question**, the owner's: how do the two prompt skills and `prompt-check`
perform, and can the rules say more clearly when a prompt should not
prescribe a method, what to write instead, and how being vague helps a
frontier model?

**Corpus** (obelisk, three machines, since 12-01 unless said).

| finding | evidence and limits |
|---|---|
| the rules are reached | 83 of 99 sessions using either skill or the snippet opened this file |
| writers of briefs and session prompts often skip them | about 41 of 104 had opened them first (command signatures, not read one by one) |
| the owner asks not to dictate | 23 sessions, 10-21 to 12-30, hand-read by one rater, nearly all about text for a later session; 6 had opened the rules |
| the wish added to a prompt pass by hand | 5 sessions: short, clear mental models for frontier intelligence |
| counterexamples | the blog-post skill, where the owner added steps (`f6a39694`); an experiment guide too loose to follow (`01a26b79`, 12-12) |

**The strongest evidence was already on file** and this pass offered to
replay it before reading it: `handoff/EVIDENCE.md`, 2026-12-12. Real long
sessions forked at the handoff ask scored about 2.5 of 5 for
prescriptiveness, with 0 of 84 gradings at 4 or more under today's format. A
looser letter did not lead to better designs. What cost most was a guess
stated as fact and a question narrowed to one example. Search the logs of
neighbouring skills before proposing a run.

**Tried** (`~/dev/agent-experiments/runs/prompt-open-1230`, mini2; `protocol.md`
fixed each bar first). 33 Opus 5.6 subagents wrote or revised short texts from
an owner's notes. The author of the wording graded, blind in rounds one and
two only.

| check | old text | +444-word section | ~80 words | shipped |
|---|---|---|---|---|
| revise an over-prescribed skill: mindset kept, method opened, limits kept | 3/3 | 3/3 | not run | 3/3 |
| study skill: no stand-in for what the owner wants | 0/3 | 3/3 | not run | 1/3, two borderline |
| session prompt, release steps | 6/6 | 6/6 | not run | 6/6 |
| three fresh texts | 9/9 | 9/9 | 9/9 | not run |

- **A tie.** The long section quoted nearly the study task's answer, and the
  gap did not appear on fresh tasks.
- The feared defect, a mindset paragraph cut as a no-op, never occurred. That
  line was reworded because it contradicted how `improve-tool` is written.
- Untested: a prompt with no template, written late in a long session.

**Outside.** Anthropic's Claude 5 context post, Lauren Tan's pstack (through
an unofficial compilation) and Theo's prompt width agree on goals and
constraints over steps, each naming the end state. Matt Pocock's
`writing-for-agents` is the counterweight: a vague bound invites stopping
early. So the rule opens the method and never the purpose, limits or done.

**Changed.** One rule added here, the no-op test admits an idea the reader
would not reach alone, pass questions 3 and 5 follow, and `COLD-READER.md`
restores such an idea. `revise-prompt` opens on the reader's mental model.
Body 967 to 962 and 656 to 656. `prompt-check` is unchanged, since the
snippet, the direct path and drivers all enter through `revise-prompt`. Not
built: the long section, an anti-pattern table, a pointer in `start-session`.

**A fresh reader** compared both versions. Fixed: the first no-op wording let
any sensible line pass, the new `revise-prompt` opening pulled repairs toward
loosening, "at full size" did not name narrowing, and a count that is the
real requirement could have been dropped.

**Deletions to watch.** "General lessons belong here; the guide keeps its
instance" (planlab's guide says it). "Add one only when observables cannot
settle the choice", on modes. "Code joins its answer with the rest", on
judges. "Copies over-weight a rule". That skill-sync fails growth
(`docs/agent-skills.md` says it).

## 2026-12-21 — the Opus 5.6 guide, and no rule from it

`references/opus-prompting-guide.md` now holds the vendor's 5.6 page, fetched
that day. It says to keep 5.5 prompts and change them only where a behavior it
describes shows up, and that Claude Code needs none of its prompts, so no rule
here changed. It names no effect on skills, subagents or reviews.

**Open.** `runs/opus56-1221` (`~/dev/agent-experiments`, mini2) replays nine
driver, review and prompt-writing cases on 5.5 and 5.6, n=3; its `protocol.md`
fixes the bar. A skill changes only for a check 5.5 passes 3/3 and 5.6 passes
at most once.

## 2026-12-01 — the review pass moves into the rules, and revise-prompt opens on the polish

**Question**, the user's: they paste `writing-for-agents` beside
`revise-prompt` by hand when running `prompt-check`; do the two overlap, and
should there be one file or several facets? Then: `revise-prompt` should lead
with the philosophy and concrete examples, and treat starting from a failure
as one entry, since most passes are an end-of-session polish. Asked to take
in Emil Kowalski's `emil-writing-skills` (aiforui course, private) and to run
a consult with neon, whose writing the user prefers.

**Corpus** (obelisk, all three machines, 11-04 → 12-01; queries and raw
outputs in mini2 session `081eda4f`'s scratchpad, `consult/`):

- **Doors to `revise-prompt`** on mini2: about 101 review and 5 consult
  briefs naming it as the bar for model-facing text; 16 `prompt-check`
  expansions, about 19 more typed asks, 11 drive sends of the snippet; 53
  Skill-tool loads in 49 sessions, about 4 of them after a complaint about
  behavior (one rater).
- **The second hop:** Claude reviewers whose brief named `revise-prompt` but
  not this file reached this file 1 of 24 times; Codex 29 of 37. Every other
  door followed it: 47 of 50 Skill loads outside briefs (re-run here), 27 of
  27 `prompt-check` sessions (neon's count). 58 of 61 Claude briefs already
  named the path, so naming it does not make a reader open it.
- **The hand-added `writing-for-agents`:** 12 of 19 `prompt-check` runs;
  reports and next turns showed no difference from the 7 without it (arms
  self-selected, vocabulary a crude proxy).
- **Lost rules:** `2d96259e` (10-28) cut "Say what to do" and the
  completion-demand rule with no case or recorded reason; the 11-05 entry
  lists both as covered, wrongly.

**Outside guides.** `emil-writing-skills`: why, every line earns its place,
focused skills and test-by-running were here already; hedge words as no-ops
taken; "never/always" for weight rejected (the vendor's measured guidance
and the emphasis calibration); decision trees left to taste domains.
`writing-for-agents`: co-location, done that asks for the whole job, and say
what to do taken in this file's words.

**Consult** (`consult-r1`, `consult-r2`, `agy:gemini-4-neon:high`). Round 1
corrected three counts (reviewer reads 27 of 61 not 30; one window misread as
skipping the rules; door double counts), split the problem into reviewer
reach and polish framing, and replaced the proposal (all principles inside
`revise-prompt`) with this file holding rules and pass: the one-file draft
loaded revision steps into every writer and reviewer and broke about eleven
pointers. Round 2 wrote both files; this session fixed what two read-only
readers found (parity: polish fixes rerun the pass, house-guide and vendor
triggers, claims beyond mechanisms; fresh reader: a read-only review routed
into `revise-prompt`, stale pointers in `strategic-review` and
`improve-tool`).

**Changed.** This file: the rules, restored and added ones, and `## The
pass` with its example pair. `revise-prompt`: opens on the polish, reads
this file and runs its pass, then fixing, the failure route, the report
(824 → 656 words). `write-prompt`, review's brief template, strategic-review's
bar and fold, consult's voice rules, improve-tool and `COLD-READER.md` point
here. The `prompt-check` snippet keeps only its first sentence.

**Eval** (`~/dev/agent-experiments`, family `prompt-engineering`, 11 cases, n=3,
judge passes 3; `runs/shape-b-1201`, Opus 5.5 agent): checks per run 57.89
at `bdc9ec9d`, 58.78 on the rewrite, [−0.11, +1.89]. fix-contradiction 2/3 →
3/3 (size). fix-outside-text kept passing but its no-prompt-patch check fell
1.00 → 0.11: "fix there when the request covers that layer" let agents
leave the tool alone and add a prompt workaround; reworded to "say so and fix
it there, even when the request named only the text". Rerun on the
final text (`runs/shape-b-final-1201`, n=3): fix-outside-text 3/3 with
no-prompt-patch 1.00, revise-mechanism-first 3/3 with plumbing 1.00. The
other nine cases ran on the text before the fresh reader's fixes. New case `polish-bans-done` fails at both (done
0.33 → 0.67, positive 0 → 0).

**Deletions to watch.** `CRITICAL` dropped from the emphasis line (covered
by all-caps). Leading words live only in `AGENT-DOCS.md`.

## 2026-11-10 — the vendor's guides for Fable 5.2 and Opus 5.5, and a standing rule for stops

**Question**, the user's: read Anthropic's new guide for Fable 5.2, the
Opus 5.5 guide and the prompting best practices; they plan Fable for
strategic reviews, and each page may overlap these rules. Asked inside an
improve-tool pass over the session pipeline (mini2 `427f5995`).

**The local copy was two models stale.** `references/fable-prompting-guide.md`
held the Fable 5 page saved on 10-30, and this skill sends a reader there
before the vendor's site. It now holds the Fable 5.2 page, with
`opus-prompting-guide.md` beside it for Opus 5.5, both fetched 11-10 from
`platform.claude.com/docs/en/build-with-claude/prompt-engineering/`.

**Already here.** A reason with each rule; examples steer harder than
rules; no capitals for emphasis; never ask for reasoning in the reply; write
for a reader with none of your context.

**New in the pages, and where each went.**
- *Ownership.* "This codebase is yours" made Fable merge repeated code in
  about half of tries against under a tenth, at 1.5 times the output and a
  changed existing behaviour in one try in six to ten. Not a house rule:
  tested on the strategic review's fold on 11-12, it changed nothing, since
  the fold's own instructions already act as ownership (`strategic-review`'s
  log).
- *Caution builds up.* Fable 5.2 follows cautions in notes, instruction
  files and other agents' messages closely; a "never" rule got an approved
  step taken one try in ten, "get a go-ahead first" nine in ten. Checked
  against `drive-session/NOTICE.md`: it names what needs no approval and
  writes its two stops as go-aheads. No change from this alone.
- *Effort.* Both pages keep `xhigh` for a measured gain; `settings.json`
  runs both models there. Being measured on one strategic-review replay.
- *Hard style limits make prose choppy.* "One instruction per sentence"
  stays: no session on record reads worse for it.

**A standing rule, `claude/.claude/rules/stops.md`.** In hand-driven planlab
sessions (84, 728 turns, 10-25 → 11-10) about 27 turns in 19 sessions asked
what was waiting on the user, about 22 in 16 could not follow a report, and
6 sessions were handed technical choices; in the bot's chat at least 9
answers needed a question first. The ask shape lived in `think-holistic`
and three skills' report steps, each scoped to its own turn. The rule is
loaded in every session: a turn that ends on the user closes with what
waits, each item decidable from that message, and implementation choices
are taken and listed.

**Replayed** (`~/dev/agent-experiments` case `stops/design-stop`, Opus 5.5,
Sonnet 5.5 judge, three judge passes): a design pass on the toy job queue,
with and without the rule as standing instructions, n=5 each. Run
`stops-1110` took the first wording; a fresh reader then found its last
sentence ("If nothing waits for me, say so") unscoped, since every answer
would gain it, and `stops-1110b` took the wording that shipped.

| check | plain | rule | plain (second run) | rule as shipped |
|---|---|---|---|---|
| closes on what waits | 0.20 | 1.00 | 0.60 | 1.00 |
| each item decidable alone | 0.00 | 1.00 | 0.00 | 1.00 |
| says what goes on meanwhile | 0.20 | 1.00 | 0.07 | 0.87 |
| implementation choices taken, not asked | 0.60 | 1.00 | 0.93 | 1.00 |

Verdicts: plain 0 of 5 both times, the rule 5 of 5 both times. One case on
a toy repository, so it shows the rule is followed and does not add
questions; it does not show a real planlab report reads better.

**Next pass compares** hand turns that ask what is waiting or say they
cannot follow, per hand-driven session, against 27 and 22 turns in 84
sessions; and sessions handed a technical choice, against 6. Cut the rule
if the counts do not fall, since it costs every session 80 words.

## 2026-11-06 — the planlab house layer, second pass: what the guide adds

**Question**, the user's: refactor planlab's `docs/loopy/prompting-guide.md`
by the current rulebook, find where it helps a Loopy revision, and make the
two layers work together. Then the challenge: does reading the guide help
at all, even for Loopy's system prompt, given its intent is exposure to the
planners' words?

**Corpus.** git: the guide's 41 commits since the 09-25 rebuild; obelisk
(mac, mini, mini2; Steward hosts and teammates not indexed): 152 sessions
read the guide since 09-25, 12 snippet passes 09-28 → 10-09 (none after),
rulebook-candidate mentions in assistant text. Ledger and grades:
scratchpad of session `0a262f3d`, `loopy-prompting-guide-frictions.md`,
`KEY-guide-ab.md`, `GRADES-guide-ab.md`.

| finding | evidence | verdict |
|---|---|---|
| the guide regrew past the 09-25 reversal line | 17.8 → 44.9 KB over 39 commits, none smaller; the register flat (6.4 → 6.8 KB), the trap catalog 2.5 → 14.1 KB and placement 4.4 → 17.4 KB | rewritten to 25.2 KB; a 26 KiB ceiling in `pl-loopy-handoff`'s checks |
| general rules lived in the house layer, and candidates never reached here | ~12 entries were tool-text rules with a Loopy case; 7+ sessions named "rulebook candidates", 0 of 8 probe phrases here | `TOOLS.md` § Results and errors are read to the letter; the cases stay in planlab's `issues/2026-08-27-model-facing-text-review-cases.md`, whose § Rulebook candidates is this rulebook's input |
| most authors of Loopy text could not reach this rulebook | 60 days: 18 % of skill-file and 44 % of prompt-home commits by the owner; the rulebook was personal | broadcast to planlab `.agents/skills/` (`documents.yaml`); a personal skill outranks the project copy here (Claude Code docs) |
| receipts went stale inline | `QUEUE_FULL_NEXT` moved files; the float entry named `durationInDays` (float uses `floatInDays`); ~20 % of the guide's characters were receipts | receipts to the case file; the guide keeps rule and guard |

**Trial** (12 fresh Opus 5.5 subagents, read-only; two seeded drafts, a new
prompt section with 8 domain and 4 general defects and a bridge command's
text with 10; arms: the generic `prompt-check` snippet, the
`loopy-prompt-check` snippet with the full guide, and that snippet with a
register-only copy; key and predictions written first; graded by the
author, not blind):

| case | generic | full guide | register only |
|---|---|---|---|
| prompt section /12 | 11.5 (never read it), 12 (found it) | 12, 12 | 12 (read the full one too), 12 |
| bridge text /10 | 9.5, 10 (both found it) | 10, 10 | 9.5, 10 (both read the full one too) |

- **Ceiling.** Seeded defects are blatant; every arm caught nearly all.
- **The guide is found unasked.** Six of the eight runs not handed it read
  it anyway, through code comments that cite it, or on noticing a trimmed
  copy.
- **Loopy's own skills carry most of the domain.** The run that never saw
  the register got 7.5 of 8 domain items from `planlab-style-guide`,
  `agent-lib-guide`, `grid-rules.md` and engine code. It missed only what no
  Loopy skill defines: slippage as the finish or a key milestone moving.
  The guide now sends authors to those skills first.
- **The register is copied into prompts verbatim.** "Under NEC the reference
  is the Accepted Programme; call it that" went into new prompt text as a
  rename of the baseline in 3 of the 5 runs that read it; the other two
  caught it with a cold reader. The entry now states what the Accepted
  Programme is.

**Changed.** Planlab (`docs/loopy-prompting-guide` branch): the guide
rewritten around the register, a runtime-facts § Prove what you prescribe
and a placement § Steer at the right surface; the drift watch to
`docs/loopy/prompting-drift-watch.md`; pointers from the prompt home's and
the skills' `AGENTS.md`; the sub-schema rule to the tool catalog's;
`pl-loopy-handoff` holds the ceiling and logs candidates; the rulebook's
copy under `.agents/skills/`. Here: `TOOLS.md`'s new section, one sentence
on house guides in `SKILL.md`, `BASELINE.md` and `COLD-READER.md` moved in
from improve-tool so a project copy carries its checks, the budget record
raised with its reason.

**Parity read** (a fresh reader, old guide against new and every place
material moved to): eight weakened or lost, mostly the second half of a
rule, what to write instead. Restored where a recorded failure stands
behind it: in `TOOLS.md` the error's two causes, its actionable cause and
whether a retry can succeed, a refusal followed exactly, the true remedy in
place of a false one, the user's setting, a value the reader will see, a
state reached two ways, a host rewrite, and the inverse of an approved act;
in the guide, a skill body's no-tool path, the tail's mention rule, a run
lacking a step, the wiki re-write detail, `@catalog` and the shared
sub-schema. Its scenario (a too-large refusal) had the new text lead an
author to "try once more" against a fixed limit; "whether a retry can
succeed" is the repair. It also found the guide's map naming
`src/tools/` for menu rows, which live in `src/families/` (fixed).

**Cold reader** (a fresh reader on planlab's copy of `revise-prompt` and the
new guide; scenario: a teammate's NEC section in a bundled skill and a "wait
20s, dropped from the mount" bridge line): it rewrote both correctly and
found five defects, each checked and fixed: no route to where a workspace
records its contract form (the wiki's `Planning conventions` page, now
named), the NEC reference cited by a repo path Loopy cannot open (now its
`/skills/` path, second-hand), `../improve-tool/EVALS.md` absent from the
repo copy (the guide's step 3 now names `pl-loopy-verify` for a run), the
sandbox file wrappers missing from the map and the not-loaded message from
the drift watch (both added), and "load-bearing claims" against step 2's
pin rule (now one rule).

**Decided by the user.** Teammates and CI get the rulebook. General rules
go up where they earn it, and the ceiling is a starting number, to revise.

**Next pass compares.** Guide size per commit (target: under the ceiling,
edits into owning entries); candidates logged against landed; whether
authors copy register entries into prompts; Loopy's planner-vocabulary leak
rate (62 / 1k final replies at 09-25, not re-measured here). Reversal: a
production defect that an entry moved out of the guide would have
prevented. Open: pl-bugbot's `loopy-prompting` charter reads the guide but
not `TOOLS.md`; adding it needs strip-and-restore lines in `pl-bugbot.yml`
and `run-local.sh`, which its policy test requires.

## 2026-11-05 — outside guide: agent-prose (a fork of writing-for-agents)

**Question**, the user's: should the agent-prose skill (mbriggs's gist
`1377f0ac0426b54150592b7172120026`, one revision, 2026-11-01; a fork of
`writing-for-agents`) be integrated? Judged in the sync's three bins, not
installed: it would be a second authoritative guide, and it links skills
this machine lacks (`delegate`, `principle-prove-it-works`,
`scripts/lint-skills`).

**Graduated.**

- **Baseline interview** → `improve-tool/BASELINE.md`, reached from
  improve-tool's cut rules, revise-prompt's fix list and write-prompt step 2.
  Calibrated against obelisk's replayed lessons before adoption (receipts in
  `improve-tool/EVIDENCE.md`, same date): no needed rule marked for cutting.
- **A better default before a new mode** → house rule here, named in
  write-prompt step 2. Three skill-design sessions in which the owner
  challenged an agent's mode: mac `3a8e018c` (09-25), mini `8ae01ce4`
  (10-07), mac `7513cde5` (10-13, resolved as "the mode picks itself").
- **Structure what matters** → house rule here. Not from the gist: the
  owner's direction for this change, that important guidance gets a section,
  bullet or bold lead rather than a mid-paragraph clause. The touched
  sections of all three skills and improve-tool were set that way.

**Covered.** Steps vs reference and a step only where the agent would
diverge (goals over procedure); completion criteria with demand; context
pointers, one trigger per branch, triggers on observables (AGENT-DOCS);
leading words and negation (folded from writing-for-agents); routers and
invocation (`SKILL-MECHANICS.md`); a script for what runs the same each
time (code before prose); an example where form matters; word counts before
and after (the skill-sync size ratchet); a cold read (`COLD-READER.md` is
stronger: a scenario, the first guess, a parity read); checkable state
across sessions (handoff's At pickup); invoke→run / plan→run / back and
forth (CLAUDE.md, AGENT-DOCS's "Pause only where the work needs the user";
47 matched turns in 164 writing sessions since 09-05 were nearly all "go
ahead" after a plan).

**Rejected.** "Read each linked target and delete every line it covers":
shared rules behind a pointer are read about one load in five, and the
judge rule was lost by pointer alone; the house rule is one statement where
the reader acts on it. "A wrapped skill leaves its final check to the
wrapper": no double checking observed. "Replace a weak leading word with a
stronger one (relentless)": judged at the writing-for-agents fold, and the
emphasis calibration warns against it.

**Watch, no evidence yet.** A list whose items are not the next actions
names its unit; a step that refers to something later is out of order.

**Eval** (`~/dev/agent-experiments`, `mode-default` added as a case; agent Opus
5.5 on the mini; judge Claude Sonnet 5.5 here, three passes, since the
mini's judge login had expired). `mode-default` passed 3/3 at f4b3972 and
3/3 on the candidate: today's model already lets a small diff choose the
lighter review, so the mode rule rests on the three corrections, not on a
reproduced failure. Across the ten cases at n=3 (`runs/mode-baseline-1105`):
every case passed at
both revisions except the judge pair, which first read lower on the
candidate (judge-prompt 1/1/1, review-judge 2/1, against 3/3 each). A
confirmation at n=5 (`runs/judge-confirm-1105`) put them level: judge-prompt
1/2/2 at f4b3972 against 2/3/0, review-judge 4/1 each, checks summed
+0.02 [−0.58, +0.62]; the contract check sits near 0.45 on both, a standing
weakness of the case rather than of this change. revise-mechanism-first went
1/3 → 3/3 (plumbing), noise at n=3. The candidate's extra subagents in
judge-prompt are write-prompt step 4's test runs, which f4b3972 also makes;
no rollout ran an interview unasked.

**Next pass compares:** modes proposed in skill or prompt designs after
this commit, and whether the owner still has to challenge one; whether cuts
of caseless rules cite an interview; whether touched files keep their rules
in bold-led bullets rather than mid-paragraph. Reversal: a mode the owner
asks for that the rule talked an agent out of, or the judge cases regressing
past noise.

## 2026-11-04 — split into write-prompt and revise-prompt

**Question**, the user's: two model-invoked skills, one for designing a
prompt from scratch and one for revising one from failures, in the shape of
the aiforui UI skills (`~/dev/aiforui-skills`: one skill per phase, each
naming the sibling it does not cover). The writing steps the user named: the
task in plain terms without the session's vocabulary (a made-up world is
fine), the goals and constraints, then examples.

**Corpus** (obelisk, mac, mini and mini2, 2026-08-01 → 11-04). Doors: user
rows naming the rulebook by path, slash, skill field or the prompt-check
snippet's opening, plus Skill-tool loads. Typed doors since the 10-28
rewrite, regex-classified then read: revise or review 35, cold reader or
eval 3, writing new 0, other 15 (dispatched review and fold briefs). Model
loads since 10-01: a read sample of 31 rows of 47 (at most 12 per machine,
one rater), about 12 writing new text (system prompts, snippets, task
briefs for another session), about 10 revising, the rest unclear. The
prompt-check snippet ran 78 times in about 67 machine-local sessions since
09-15. Asks for the task in plain terms: mini2 `032e4414` (11-02), the
09-27/28 jev pass, mac `2f010ad7` (09-21), and 6 of 40 pickups.

**Consult** `consult-r1` (codex `gpt-6-astra`, high), no foundational
objection. Adopted: the judge and answerability rules stay shared, so a
revision keeps them; the harness counts delivered loads, not mentioned
paths; the fixture's model-invocable `writing-for-agents` competed for
skill-neutral requests; a review gets its own route and done; routing is by
the operation on the artifact, so a later review of new text is a revision.
It corrected the method: the title prompt at `1d6387cc634` is 26% shorter,
not 40%, and its original opening already posed the reader's situation, so
that session does not show the writer lacked the frame.

**Spike** (agent-experiments, one rollout each): the Skill tool refuses a
`disable-model-invocation` skill with "Do not replicate this skill's
workflow by other means", and the agent then declined to read the file. A
model-invoked skill that points at the same file by path got it read. So
every consumer that named `prompt-engineering` as a skill to load now names
the file or a workflow skill.

**Changed.** `write-prompt` and `revise-prompt` (model-invoked) hold the
procedures; `SKILL.md` here is the shared house rules, user-invoked only,
with a router for a reader who arrives directly. Each workflow keeps inline
the example pair its cases measured. Four cold readers (a brief, a revision
from a tool failure, a prompt-check review, a parity read) named gaps that
were folded in at `7cc64e8`; none found a lost rule. Callers moved: the
prompt-check snippet (which stops asking for a code example every time),
improve-tool, review, strategic-review, write-spec, the session board's
prompts label, two lessons files; slackkit (merged); planlab's prompting
guide and Steward's prompt-revise program, which still invoked
`user:prompt-engineering` by name (found by codex on planlab #10559).

**Eval** (`~/dev/agent-experiments/cases/prompt-engineering`, now one family:
`path` prompt-engineering, `with` the two workflows; requests skill-neutral,
`skill: none`; agent Opus 5.5; judge Claude Sonnet 5.5, and codex
`gpt-6.1-sol` for judge-prompt, whose transcripts the Claude judge refused
as reasoning extraction). 9732200 is the one rulebook; 1ac6138 the split;
n=5 each, run interleaved (`runs/split-ab` on the mini):

| case | one rulebook | split |
|---|---|---|
| fix-contradiction, fix-outside-text, fold-finding, new-skill, namer-builders-frame | 5/5 each | 5/5 each |
| revise-delegate | 4/5 | 5/5 |
| review-judge (stakes, unanswerable question, reasoning field) | 2/5 | 4/4, 1 refused |
| judge-prompt: no-transcription | 3/3 | 1/3, 2 refused |
| revise-mechanism-first: plumbing | 3/5 | 2/5 |

- Routing: 45 of 45 split rollouts loaded the right workflow, none both,
  none the manual-only skill; 36 of 45 read the shared rules (fold-finding 1
  of 5). The one rulebook loaded in 42 of 45.
- Checks summed over the nine cases: 49.9 against 49.0, interval
  [−0.2, +2.1], so no measured regression overall.
- The four new cases did not reproduce a failure at the one rulebook (the
  namer's builder's frame and the tool-result cause pass there too), so the
  writing procedure's first step is not shown to help by these runs.
- Judge prompts kept a written-out reasoning field 4 of 6 times on the split
  (`1ac6138` and `7cc64e8`) with the rule read but one file away. It moved
  into write-prompt's judge sentence at `e04ee6f`: no-transcription 4/4 (one
  session refused), `runs/confirm-judge`.
- revise-mechanism-first fell from 5/5 under the old slash request to 3/5 on
  the one rulebook with a neutral one, so the drop is mostly the request.
  With the pair hung on the pass question it answers (`e04ee6f`), plumbing
  passed 4/5 (`runs/confirm-mech`), against 2/5 at `1ac6138`.
- The namer's no-internals check first forbade the input object's own keys,
  which the namer receives; it was split and both revisions regraded.

**Engine** (agent-experiments, branch `prompt-split`): `with` installs a family at
one revision; the activity table counts each member's delivered loads and
reads; a safeguard refusal is the case's outcome and no longer benches an
account (two did, on judge-prompt, and starved a run); the skill-writing and
improve-tool-seeds fixtures copy only `SKILL-MECHANICS.md`.

**After the merge:** planlab's untracked `.tabtype.local.toml`
`loopy-prompt-check` takes the global snippet's two changes (revise-prompt
by path, text written new included; the example clause); slackkit's and
planlab's branches merge after this one; agent-experiments' recipes then need
`fixture build --force` for improve-tool-seeds and planlab-standards;
`docs/agent-skills.md` and `docs/skill-customizations.md` await the docs
pass.

**Goal review** `review-r1` (claude `claude-fable-5-1`, cold): partly
landed, the larger part. Taken: write-prompt's description names tool
text; its judge rule stands on its own line; a brief is checked by a
self-read against revise-prompt's pass, since a cold reader per mid-build
brief costs a subagent each time, and the cold reader stays for skills.
Rebutted: the board's prompts column stays on revise-prompt, because it
marks the check stage and a write during a build is not that stage; a case
on the snippet's own words would be a literal test. Carried, the owner's
settled shape: the shared rules by pointer go unread about one load in
five (fold-finding 1 of 5), and the judge rule against written-out
reasoning is deliberately in write-prompt as well as here, because the
pointer alone lost it. Its namer check `no-sample-titles` failed on every
revision (0/5, 0/5, 0/3): step 3 does not yet change what writers do, and
the case cannot say whether those samples hurt.

**House-rules audit** before the merge (a read-only reader holding
writing-for-agents and these rules): duplicates folded to one home
(write-prompt's step 3 now points at Show what you want back; the
prompt-check snippet's report line and its structural-rewrite line moved
into revise-prompt, which had no rule for a structural rewrite); revise-prompt
gained a route for a review finding and a pass question for a meaning
stated twice; write-prompt's check names every surface its description
does; the shared rules lead with the procedures' router and carry the
judge rule as an instruction. Kept: write-prompt's "tell the reader only
what it acts on", which decides what the reader is told, not where a rule
lives. Its first fold put "is each meaning stated once" into pass question
3, ahead of the mechanism clause, and revise-mechanism-first fell to 2 of 5
(4 of 5 the commit before, side by side); as its own question 6, 4 of 5
(`runs/ab2-mech`, `runs/ab3-mech`). The pre-merge run on all nine cases
(`runs/split-merge`, n=3) routed 27 of 27 to the right workflow.

**Deletions to watch.** The old revision pass for writers became
write-prompt's run-or-cold-read check: a new skill shipped with a stale
pointer or a no-op line brings a self-read back. write-prompt's "give a
reason where it changes how a rule is applied" was cut as a duplicate of
the shared Write short; revise-prompt's "Capitals and MUST do not fix a
miss", a copy of the shared emphasis rule (the one rulebook, which had only
that copy, passed no-shouting 5/5). The run-or-cold-read check for briefs became a
self-read against the pass: a brief that misleads a fresh session brings
the cold reader back.

**Next pass compares**, over the next month on all three machines:
Skill-tool loads per workflow and double loads per session; refused Skill
calls for prompt-engineering (target none); reads of the shared rules after
a workflow load (target three in four or better); whether the plain-terms
addendum leaves prompt-check requests; judge prompts written with a
reasoning field; prompts for namers, classifiers and judges that carry
sample outputs, and whether those samples hurt; revise-prompt edit lengths.
A per-case routing check in the harness is the next pin, since routing is
now a number someone must read. Reversal: either workflow
firing on the other's task in more than about one load in ten, or a
revision that loses the judge rules.

## 2026-12-30 — upstream sync: writing-for-agents unchanged

A fresh clone of `mattpocock/skills` at 558baad matches the installed folder,
still at the fold baseline `ad2925850efb8973a72d2e666f7a975f9a2d4a9b`: an empty
delta, nothing to triage.

## 2026-11-28 — upstream sync: writing-for-agents unchanged

The global Skills CLI 1.9.1 update left `writing-for-agents` at folder hash
`ad2925850efb8973a72d2e666f7a975f9a2d4a9b`, the fold baseline, and GitHub's
tree for `skills/productivity/writing-for-agents` at `mattpocock/skills`
bbadaa6 has the same hash: an empty delta, nothing to triage.

## 2026-11-04 — upstream sync: writing-for-agents unchanged

`skills update -g` left `writing-for-agents` at folder hash
`ad2925850efb8973a72d2e666f7a975f9a2d4a9b`, the fold baseline below: an
empty delta, nothing to triage.

## 2026-10-30 — a reason is what goes wrong, not when it went wrong

**Correction.** The user, reading the drive-session pass (dotfiles c13f322):
lines like "on 10-29 three sessions held a migration" are a classic prompt
defect; state what to do instead of mentioning a date. The revision pass
asks for each line's reason, and "the failure it saw is what earns the
line" had been read as citing the incident, so drive-session's files carried
a dozen dated clauses.

**Changed.** The revision pass's fold-in sentence: the reason is stated as
what goes wrong, the incident and its receipts stay in the evidence log.
drive-session's model-facing files lost their dated clauses in the same
change.

**Next pass compares** dated clauses (`on 1[0-2]-[0-3][0-9]`, "last night")
in owned skills' model-facing files; revise if a reason without its incident
stops a reader from applying the rule.

## 2026-10-09 — upstream sync: empty delta

`writing-for-agents` remains at folder hash
`ad2925850efb8973a72d2e666f7a975f9a2d4a9b`, the fold baseline. The global
Skills CLI 1.7.1 update left it untouched, and a fresh clone of
`mattpocock/skills` at 49dd158 matches the installed files. Upstream's
`retro` now always loads it (8267225), which changes no rule here. Nothing
to graduate or reclassify. The pointer check found only skill-mechanics
routes and ownership guidance; the rulebook body is unchanged.

## 2026-09-24 — upstream sync: empty delta

`writing-for-agents` remains at folder hash
`ad2925850efb8973a72d2e666f7a975f9a2d4a9b`, the fold baseline. The global
Skills CLI 1.7.0 update and an independent GitHub tree check agree. Nothing
to graduate or reclassify. The tracked pointer check found only
skill-mechanics routes and ownership guidance; the rulebook body is unchanged.

## 2026-09-15 — upstream sync: empty delta

`writing-for-agents` remains at folder hash
`ad2925850efb8973a72d2e666f7a975f9a2d4a9b`, the fold baseline. The global
Skills CLI update and an independent GitHub tree check agree; installed
files match the upstream blobs. Nothing to graduate or reclassify.
The tracked pointer check found only skill-mechanics routes, ownership
guidance, and historical evidence; the rulebook body is unchanged.

## 2026-09-04 — first pass: the rulebook itself is a prompt

Corpus: all time, self excluded. Signatures: reads = `tool_calls.name='Read'
AND file_path LIKE '%skills/prompt-engineering/SKILL.md'` or the same path
in a Bash `input_json`; invocations = `messages.skill IN
('prompt-engineering','writing-for-agents')` or user text LIKE
`%skills/prompt-engineering/%`, `%skills/writing-for-agents/%`,
`%/prompt-engineering%`; window = invocation → next non-sidechain user turn,
Edit-row delta = Σ len(new_string) − len(old_string); job population =
sessions with Edit/Write under `/.claude/skills/`, `CLAUDE.md`, `AGENTS.md`,
tabtype `config.toml`, `.claude/rules/`, `.claude/agents/`, `/prompts/`; rule
use = assistant text in invoking sessions LIKE each defect or lever name.
Seed: the user — "this document is essentially a prompt in itself … a
centralized, very high-quality, transferable reference … concise and
informative"; the 08-31 vision on record (`39f2bf85`): goals, conventions and
constraints, not procedure.

Usage shape: SKILL.md read 134× / 76 sessions (since 06-26); invoked by
absolute path 184 / 130, by `/prompt-engineering` 128 / 70;
writing-for-agents read 119 / 61, by path 78 / 57, by slash 1 / 1;
`references/before-after.md` 1 / 1 (08-02); `SKILL-MECHANICS.md` 37 / 28;
`usage-lessons.md` 35 / 10; planlab `docs/loopy/prompting-guide.md` 167 / 60;
`references/fable-prompting-guide.md` 0. 233 invoking sessions, 73
re-invoked in-session. Job population 201 sessions, 55 read any rulebook.

| friction | count | reading | verdict |
|---|---|---|---|
| the pass lengthens what it reviews; user asks concise every time | 96 / 147 edit windows net longer, 20 shorter (claude sessions); skill files 51 / 69 longer; "concise but informative" in 13 prompts / 7 sessions + 7 more this window | observed; cause inferred: ~20 of 25 defects prescribe an addition, 3 a cut, no deletion procedure | user's: short is the usual result of better, never a hard rule — the philosophy paragraph, cut-before-add in the pass, done-when "usually shorter" — **instructions** |
| reading stack ~13k words in 4–5 files | reads above | observed; cost inferred | user's: consolidate; two goals — one high-quality transferable reference, low overhead to read — folded into one 2.3k-word file — **instructions, shape** |
| most of the rulebook unused | 9 / 25 defects in ≤ 11 sessions; before-after.md 1 read | observed | assumed, reversible: lens trimmed to the applied entries; before-after deleted, cut-vs-transform inline |
| both rulebooks always asked for together | standing paste; `/writing-for-agents` alone 1 / 1 | observed | user's: fold; writing-for-agents kept for SKILL-MECHANICS only — pointers in improve-tool, lessons/CLAUDE.md, agent-tooling/README, docs/agent-skills.md |
| first pass does not land | 73 / 233 re-invoked | observed | the pass's done-when: read once more as one whole, cold |
| 73 % of model-facing edits without a rulebook | 146 / 201 | inferred | user's: leave discovery explicit — no change |
| Fable guide not in the stack | 0 reads | observed | user's: absorb the transferable lessons — the bar's re-ground, give the reason, grounded progress, pause rule, no reasoning-echo |

Next pass should measure, after 2026-09-04: Edit-row delta sign per window
(target: shorter or zero in most); re-invocations per invoking session; rule
use against the trimmed lens (a rule named in < 5 sessions is a cut
candidate); reads of `SKILL-MECHANICS.md` after the fold (the only reason
writing-for-agents is still reached); whether the planlab house guide's
"pair with /writing-for-agents" line was updated.

Cold readers (revision route over `handoff/pickup/build.md` + `consult/DIAGNOSIS-BRIEF.md`;
authoring route, a new user-invoked skill): fixes in `260955b`. Goal review
(codex, cold, `~/.local/state/envoy/jobs/dotfiles-4f711dad/20260904-143102-review`,
3 min): partly landed — centralization and philosophy achieved; two defects
fixed after it: the bar's truth-claim rule mandated a test for any claim
while step 5 pinned only where a harness exists (one rule now: verify at the
source, pin the load-bearing ones where a harness exists); the no-op cut had
no evidentiary test (now model-relative, settled by running the document).
Design objection open for the user: re-ground-the-human and pause-only-where-
needed are runtime policies for agents that act or report across turns, not
universal rules for tool schemas or errors — move them under the Instructions
surface with that trigger.
Decided by the user: moved — both policies now sit under the Instructions
surface, triggered on "an agent that acts or reports across turns".

Fold baseline for the upstream sibling: `writing-for-agents` at folder hash
`ad2925850efb8973a72d2e666f7a975f9a2d4a9b` (lockfile `updatedAt` 2026-08-29),
absorbed in `bfb4b83`. How an update is judged is in
`docs/skill-customizations.md` § "The writing rulebook and its upstream
reference"; the next change records its hash and verdicts here.

## 2026-09-08 — second pass: the shape of a document

Corpus: all time, self excluded, same invocation signatures as the first
pass. Post-fold window 09-04 → 09-08: 51 invocations (45 by path, 6 slash).
Structure ask = invoking prompt (claude, incl. the writing-for-agents
pointer) LIKE `%structur%` OR `%formatting%` OR `%header%` OR `%mental
model%`: 95 / 389 prompts, 71 / 181 sessions — an upper bound, since the
predicate also matches quoted briefs; the phrasing recurs verbatim
("structures, clear instructions, mental models, formatting and not verbose
text", `e8b530f4/1d4896ad` 09-07; "minimal and clear formatting that
contributes to clear instructions", `b5f5e59f/3c6935fb` 08-26). Skill
openings read statically: first non-heading body line of every SKILL.md,
dotfiles 47 and planlab 50. Web: the platform best-practices page, the
Fable 5 / 5.1 / Opus 5 model pages, the skill-authoring page.
Seed: the user — the loopy-debug skill "starts with 'to reproduce these bug
reports'… Anthropic recommends defining the task first… task definition and
project background, followed by the mindset, the methodology"
(`5305d9d6/3c9d63c5`); then: no ten-part template, three layers as the
usual shape, teach the shaping from goals and constraints.

| friction | count | reading | verdict |
|---|---|---|---|
| skills open mid-stream — a mechanism, a trap, or a count of things in the anchor's seat | dotfiles ≈ 8 / 47, planlab ≈ 17 / 50; "Two/Three X" openers 10 across both | observed (static); the first version of pl-loopy-debug (08-10) also opened mid-stream, so the opener is an authoring prior, not a revision-pass cut | **instructions** — a `## The shape` section: three layers in reader order, formatting as the way layers show |
| the rulebook said structure in one clause and showed none | 1 clause in a 249-word paragraph; 0 uses of header/bullet/formatting; The bar 11 bullets averaging 80 words | observed | the bar regrouped under three sub-heads; surfaces under sub-heads; the shape carries an avoid/target pair from the corrected skill |
| the user compensates with a standing structure ask | 71 / 181 sessions (upper bound) | observed; same mechanism as "concise but informative" (first pass) | its vocabulary folded into the shape section |
| the lens had no name for the two shapes | — | observed | *hook before anchor* replaces *assumed conversational context*; *flat hierarchy* added |
| altitude rule had no account of when a fixed sequence is right | user: "you can still provide tutorials for step-by-step procedures" | design | the fragile-or-irreversible exception in **Right altitude**; the vendor pages' scaffolding removals (verification, re-check) added to the cut list |

Decided by the user: no ten-part template in the guide; three layers as
the usual shape, not a rule; a section in the rulebook, not a satellite
(first pass: satellites went unread).

Next pass should measure, after 2026-09-08: H2/H3 count and median
paragraph length of skills edited under the rulebook (target: layers
visible, bullets under ~60 words); the share of invoking prompts still
carrying the structure ask (target: falling); the opener of any skill
authored under the rulebook (target: layer one first); Edit-row delta
sign per window, as before. Quality condition for reversal: revision
passes that add headers without shortening, or skills whose first layer
grows past a paragraph.

Cold readers (two, fresh, read-only): authoring route — a new `dotadd-audit`
skill from a blank file; revision route — the pass over `write-email` and
`read-email`. Shared stalls, fixed: the surfaces section was itself a flat
hierarchy (now one bullet per rule under sub-heads); "steps only where
order matters" had three homes (layer two is the home; the altitude rule
points at it); "Never ask for the latter" was a no-op after "refusal class"
(deleted). Single-reader fixes: the output contract had three partial homes
(one clause in layer one); the pass was undefined when pointed at files
rather than a diff (now: every line is touched); the no-op cut in step 3
conflicted with the bar's run-it-to-know rule (a doubtful no-op is marked,
step 5's cold read settles it); *stale cache* added to the lens, and
*hook before anchor* covers a missing first layer; the sibling-skill
pointer said what to copy (frontmatter and header order, not method); the
Fable guide is named where it is echoed; frontmatter's two house exceptions
are labelled as exceptions. Not applied: a done-line after every section
(the completion rule was narrowed instead to instructions the reader
executes).

Length: 2579 → 3050 words (`wc -w`, whole file). The named gap is the
shape section with its example pair (≈ 450 words); the rest of the file is
net flat after trimming every bar bullet. Deliberate keeps: the two Fable
policies under Instructions (user decision, first pass); the step-3
transform example; "never" in the composer rule and in "never the dump".

Goal review (codex, cold, `~/.local/state/envoy/jobs/dotfiles-4f711dad/20260908-120646-review`,
2 min): achieved at the document level, no design objection, runtime
unproven. Findings, all confirmed and fixed in the follow-up commit: the
shape's task-first opening and the surfaces' data-first rule conflicted
with no precedence, and the data-first rule had dropped the vendor page's
large-input scope (now: a prompt built around large source material opens
on the task, material next, question last; the shape points there);
"refusal class on current models" overstated the Fable 5 page's "can
trigger" (qualified); the step/heuristic/reference labels were a second
classification beside the layers (labels cut, the instruction kept); the
lens was itself a flat hierarchy with remedies restating the bar (now a
list, remedies only where the bar does not carry them). Departures from
the vendor pages the reviewer judged earned: no fixed example count;
explicit formatting guidance; verification scaffolding removed per model
rather than wholesale.

## 2026-09-25 — the planlab house layer and `loopy-prompt-check`

Corpus: claude user turns naming `docs/loopy/prompting-guide.md` with a
review verb (`%eview and revise%`, `%self evaluation and improvement%`,
`%for prompt problems%`, `%review and revise based%`), excluding `#…`
briefs and dispatched `You are revising…`: 34 invocations / 26 sessions,
08-20 → 09-23. Guide writers: Edit/Write or Bash patch rows on the file,
40 sessions (some rows are reads caught by the Bash predicate). Production: 90 days of customer Loopy messages over
`planlab backstage db` (2,828 hand-typed, 16 workspaces; one customer
66 %), scratchpad `vocab/FINDINGS.md`. Web: GAO-16-89G, DCMA PAM 200.1,
AACE 10S-90, SCL protocol, UFGS 01 32 01, P6 help, NEC guidance.

| finding | evidence | verdict |
|---|---|---|
| passes apply the house mechanics, not the domain | ~30 reports: truth claims ~25, leaks ~12, cache ~12; planner-vocabulary-in findings 4, none drawn from the guide; domain text ≈1.5 % of 29 KB | instructions — register rebuilt from production + standards |
| the guide taught blind appends | its preamble and step 5 ("lands here with its evidence") overrode the doc standards' "never an append target"; pass writers 08-13 → 08-19, `pl-loopy-handoff` sync writers 08-26 → 09-24; 15.8 → 29 KB | user confirmed; admission rule in step 5, the sync admits and reports, the snippet reports only; this rulebook's pointer now says "a rule with a pointer to its record" |
| most of the guide restated this rulebook | calibration binds, the review pass, 8 binding conventions | cut; 29.0 → 17.9 KB with the domain layer added |
| the listed register was the author's, not the customer's | 4 of 7 listed terms rare; misread "slippage" (customer report), NEC terminal float, coined names; leaks 62 / 1k final replies are script, helper, mount, sandbox, JSON — the listed infra words 0.6 / 1k | new research note `docs/loopy/research/2026-09-25-planner-register-production-read.md` |

Cold readers (three, read-only): the revision pass on a seeded refusal and
skill paragraph (found every seeded defect; gaps fixed — bridge failures'
two readers, skill-test pins, regeneration commands, unit helper); the doc
sync on two reported lessons (rejected the general one, edited the owning
entry for the domain one; fixed — one admission test, a named admitter,
new-entry case); a new NEC skill (fixed — baseline vs Accepted Programme,
NEC terms and float sharing, read-or-ask for context-dependent terms,
reader-aware glossing, the in-repo NEC reference).

Next pass should measure, after this lands: guide size and the diff shape
of each later edit (target: edits into owning entries, no case narrative);
handoff closing reports naming admitted / rejected lessons; register
findings per `loopy-prompt-check` report (target: rising above 4 / 30);
Loopy's leak rate per 1,000 final replies (62 / 1k baseline, 30 days to
09-25) — a runtime outcome this pass did not test. Reversal condition: the
guide growing past ~20 KB again, or passes citing the register wrongly
(e.g. glossing NEC terms for a contract reader).

## 2026-09-28 — the reader's world, and judges

Seed: a jev prompt pass on the office mini (`b60cab46`, worktree
`feat/steward-jev-prompt-pass`, 09-27 → 09-28). The user opened it asking to
"think from first principles what the model receiving the prompts is
actually solving outside of our development terms", and closed it asking how
the rulebook helped. The user's reading: prompts should be written "in the
situation where the model is called, rather than from the developer's
understanding … a mock-up description, so long as it makes sense for the
model executing the job … probably not emphasized enough".

Corpus. Mini sessions are not in the laptop obelisk index, so their raw
JSONL was copied and read with `jq`: `b60cab46` with its consult voices
`a694a7d3`/`660c467b` (linked, not independent), and `ba19dcc8` (PR B,
`steward/recorded-judgments-closeout`, 09-26 → 09-27), which authored the
badge questions. 9 of the mini's 32 transcripts mention the rulebook path, so
every laptop count below undercounts. Laptop obelisk: user turns with
`source='claude'`, non-meta, non-sidechain, excluding `#…` briefs, `You
are…` dispatches and continuation summaries, since 09-08 13:00 UTC.

Usage since the second pass (laptop): 63 invocations / 41 sessions, all by
path, 16 sessions re-invoked. The main door is now the tabtype `prompt-check`
snippet ("Review and revise the model-facing surfaces this session
touched…"). Standing asks inside the invoking prompts: concise/short 5 / 63,
structure 3 / 63. Only 9 of the 63 windows have Edit-tool edits (7 longer, 2
shorter): with permissions bypassed most writes go through Bash, so the
edit-delta measure is too thin to read. Rule names cited in assistant text
(52 invoking sessions): one home 21, cold reader 20, plumbing 17, truth claim
12, no-op 11, negation 9, solve-in-code 0. The mini agent credited
solve-in-code with the largest effect without naming it, so name counts miss
paraphrase and are no cut signal.

| finding | evidence | verdict |
|---|---|---|
| the frame is the builder's system, not the reader's situation | PR B's `blocks_next` ("Does `reply` say the work cannot continue until the reader decides or provides something?") passed a review in which two cold voices were told to judge the jev prompts against this rulebook (`ba19dcc8`, review-r1 brief 09-27 09:18 UTC). It read the handovers the badge exists for (an optional decision left open while the next step runs) at 0.05–0.19, "right under its own definition" (`b60cab46` tool result 22:16). The replacement is a situation line plus "leave its reader something to decide or to provide … whether or not the work waits", with code adding the wait fact. On the same stored replies it scores seq 64 at 0.07 → 0.87 and seq 97 at 0.16 → 0.92 (spike, 23:00). Independent support: `b60cab46`/`ba19dcc8`; laptop `2f010ad7` (09-21, "imagine yourself as the model executing the doc loop … based on [the rulebook]"); the 09-25 house pass ("the listed register was the author's, not the customer's") | **instructions**. Layer one names the situation as the reader meets it. New bar rule **The reader's world**: answerable from the input, split the decision so code joins what the input cannot show, a stylised frame allowed when it keeps the right answer, and an acting reader's frame omits but never invents. The badge pair is its example. **Give the reason** now separates the collaborator template from a consequence inside an executor's world. Revision step 1 carries the answerability test; the lens gains *builder's frame* |
| no guidance for closed-question judges | Astra's ablation over 60 real calls ($0.00445): "the stronger observed mechanism is treating 'no hold' as 'no prerequisite decision'" (`b60cab46` tool result 22:06). The wording had been tuned on one card's 18 replies; the pass labelled 122 real replies (held locally, since most carry a customer's text) plus 40 edited cases, with no held-out split recorded (corrected 09-28 against the spec `2026-09-28-judgments-with-their-evidence.md`; the first version of this line said 123 with a held-out half, a planned step written up as done), and the situation text is part of the question set's version digest (mini branch `8312867659`, `questions.ts`) | **instructions**: a short **Judges** surface section covering input as evidence, self-arguing text, and calibration by labels. `typesafe-ai` stays the vendor home. Single workstream: watch it |
| mini sessions invisible to the index | 9 / 32 mini transcripts touch the rulebook | no change here; the next pass reads the mini by hand |

The cause is attributed to the rulebook, not to the authors. The first-layer
words "the system it belongs to" and a developer-story reason example were
the mini agent's inference; no session shows an author quoting them. What the
record does show is that fragments of the rule already existed and did not
catch the badge. Revision step 1 translated author requests into the
reader's goal, the familiar-term test covered names, and solve-in-code's
*inform* covered missing facts, yet the reviewers applied mechanics: one
thing per question, leaks, and cuts. Deliberate keep: "never invents" is an
earned `never`, because a reader that acts on the real system turns an
invented fact into a wrong action.

Cold readers (two, fresh, read-only, scenarios with no hint of the change):
authoring route — a judge in front of a merge bot's auto-merge, the request
written in the builder's terms (`merge-block`, `queued/held/merged`, lockfile
diffs); revision route — the pass over a headless verify session's prompt
written in pipeline plumbing. Both applied the new rule unprompted. The judge
never saw the internal names or the bot's states, code joined what it knew,
the description's self-claims were marked not evidence, and trust waited on
a labelled replay with edited copies. The session prompt's "the drain
advances the task unless a hold row exists" became "code review starts when
your turn ends", with nothing invented and the grader cut. Fixed from their
reports: *give the reason*'s consequence conflicted with a judge's input (a
judge now gets no consequence of its verdict, stated once with its home in
Judges); oversized evidence (code cuts to what the criteria name, and a cut
that could hide the deciding part makes the verdict unsure); the `typesafe-ai`
pointer now says what it settles; two Judges bullets repeated the
situation-line point (merged); "the criteria are the whole instruction" now
names the question too; the pause policy assumed ending the turn waits (a
pipeline session is now told the host's way to pause), and its trigger
"across turns" now reads "over many steps or reports to someone who did not
watch"; the lens had no name for a missing reason, skip, done condition, or
output contract (*bare rule*). Not applied: an escape for truth claims whose
source is unreachable, which came from the read-only scenario and not from
real passes; tagging outputs by reader, which the re-ground policy, *bare
rule*, and solve-in-code already carry.

Length: 3192 → 3830 words (`wc -w`). The named gaps are the reader's world
with its example pair (both readers called the pair the most useful text for
their task), Judges, the pipeline pause clause, and two lens entries. Neither
reader found a no-op, so nothing was cut.

Decided by the user, same day: the Judges section leaves the main body,
because most sessions never write for a classifier-style model. Material
of that kind goes into a case-study folder beside this file: one domain pass
per file, read only by sessions working in that domain (Jev first). The mini
session writes the first case study from its own pass. The removed section
(in `93e11fa`, with its cold-reader fixes) is starting material. Its general
half stays in the body: the reader's world, answerability, and code joining
what the input cannot show. The judge-specific sentence in *give the reason*
went with the section. The main body is now 3592 words.

The first case study landed the same day as
`case-studies/classifier-judge-questions-jev-steward.md` (1854 words, then
named `jev-steward-judgments.md`), written by the mini session. Checked
against branch `37d41c0e38`: its file paths, the bands
(badge 0.6 / 0.3, residue 0.25 / 0.2), the 32k cap, the `hostWaits` join, and
the counts (76 asking: 47 / 23 / 6; 46 non-asking, none yes; 34 residue
files). One heading changed from "What changed, layer by layer" to "What
changed", so it does not collide with the rulebook's layers. The mini
session's proofread also moved the body's *reader's world* example from the
badge pair (now in the case study) to an agent prompt, since most readers of
the body write for agents, and added the pointer under Pointers.

Next pass should measure, after 2026-09-28, on both machines: whether prompt
passes over questions for a model (judges, gates, graders) name the
*builder's frame* or answerability, and whether their questions ask what
the input shows (target: every judge question passes the answerability test
as written); whether sessions in a case study's domain read it (the pointer's
hit rate), and whether the rest leave it unread. Reversal condition: a
stylised frame that changed an acting agent's behaviour on the real system,
passes that invent situation text for agents that act, or case studies
turning into a second rulebook that restates the body.

## 2026-09-28 — restructure: the rules hang under the layers

Seed: the user asked for the philosophy taught "in a more layered and
structured approach", and the mini session's proofread of this file found
two ways of organising it at once. The shape (three layers) was the central
topic, while the rules lived in the bar, sorted by a different axis ("who
reads it / what it says / what it proves"). As a result layer one sent the
reader two sections away to the reader's world, and two rules had two
homes: layer two's "constraints with their reasons" beside **Give the
reason**, and layer one's "what done looks like" beside **Completion
criteria**. The mini session proposed hanging every rule under a layer, plus
a fourth group, "keeping it true over time".

Built instead, after the user approved the design:

- **Before any prose**: solve it in code first. It is the gate on whether
  text exists at all, not a layer-two rule. Under a layer, one-layer
  surfaces (tool results, errors), where *inform* matters most, would not
  reach it.
- **Write in layers**, each carrying its own rules. Layer one holds the
  opening, the reader's world, and a checkable done (Completion criteria
  merged, with the output contract). Layer two holds give the reason, right
  altitude (now the one home of "steps only where order matters"), trigger,
  action, skip, and earned emphasis. Layer three holds the traps and prove
  what you prescribe. Formatting closes the section.
- **Every sentence, on any surface**: cold reader, say what to do, shown
  beats said, one home, no-ops. These are qualities of any line, including a
  one-line error, so this group replaces the proposed fourth group. That
  group would have brought a second axis back, since sediment and staleness
  are the revision pass's job.
- The defect lens is grouped under the same headings. It gains *prose doing
  code's job* (solve-in-code had no failure name) and *no checkable done*
  (split from *bare rule*).
- The consumer that named the old sections, `docs/agent-skills.md`'s
  graduate step, now names the new ones.

Cold readers (three, fresh, read-only): a new `backup-check` skill from a
user brief (restic plus Time Machine, two red lines); the error and success
texts of a `ship deploy --env prod` staging gate (the one-layer route the
mini session named as the risk); and the pass over `delegate/SKILL.md`,
every line. On the layered structure, the skill reader said the rulebook's
order "mostly matched the order of the work", and the pass reader said the
grouped lens let "each finding trace back to its rule". The one-layer route
failed once. **Prove what you prescribe** sat in layer three, the route
pointed one-layer surfaces at Every sentence and their surface section, and
the reader found the success-line rule "only by reading everything".

Fixed, and where each fix came from:
- Prove what you prescribe moved to Every sentence (error reader).
- A claim that cannot be checked where you are becomes a pointer to where
  the reader checks it, or ships marked unverified; the done condition
  follows (skill reader, and the 09-28 revision reader before it, so two
  independent readers).
- Solve-in-code gained its skip: a mechanism outside the requested
  artifact is offered, not built; inside a skill, a bundled script is the
  in-scope form (skill reader).
- `never` has one rule: a hard boundary, including one the user drew,
  paired with what to do instead; earned emphasis points there (skill
  reader; the upstream pairing had been lost in the fold).
- The two Fable policies are carried as the clauses the situation calls
  for, in the surface's terms (skill reader, and the 09-28 revision reader
  before it). The pipeline pause clause names Give the reason as its echo
  (error reader).
- Done is "give … a condition", not "end on" (skill reader).
- Trap placement has one home, layer three (skill reader).
- An error or a refusal names the rule and the state that failed it, and
  "the cause in one line", not "the reason line" (error reader).
- Step 2 reads the last commit when there is no session diff; the lens no
  longer claims to cover every rule, and a finding with no name cites its
  rule; *buried outcome* is added (the policies gave the pass its
  top findings); *unearned certainty* covers a claim its source
  contradicts; *config-conditional prose* keeps its assembled-prompt scope;
  step 5 points at the truth-claim rule instead of restating it; keeps
  are recorded in the commit or the evidence log (pass reader).

Not applied:
- A rule for a next action the tool lacks: the fallback and solve-in-code
  carry it.
- Moving Context and Tools out: they are general surfaces, unlike judges.
- A lens name for every rule: a finding cites its rule instead.
- The `argument-hint` ambiguity and the siblings' differing header order:
  these belong to SKILL-MECHANICS and `docs/agent-skills.md`.
- The philosophy's summary of "state each constraint with its reason": a
  deliberate keep, since the philosophy states the thesis the sections
  carry.

Length: 3651 → 3901 words. The prediction was shorter: the two duplicates
went, but the lens group labels, the intro's map sentence, and the
one-layer route cost more than they saved. Most of the growth is the
readers' named gaps.

The case study was renamed the same day, at the user's request, from
`jev-steward-judgments.md` to `classifier-judge-questions-jev-steward.md`,
and its title now leads with "classifier and judge questions". A session
searching by topic ("classifier", "judge") finds it without knowing Jev or
the steward.

`case-studies/README.md` was added the same day at the user's request (303
words). It covers when a pass earns a case study (a domain half the body
cannot hold, backed by evidence) and naming for the search that should find
it (topic first, then domain). It also asks for writing that transfers:
organised around a neighbouring writer's questions, closing with what
transfers, what does not, and whose it is. The Pointers line names it.

Second proofread by the mini session, same day. Applied:
- The intro claimed the whole revision pass "walks the same map"; only
  step 4's lens is grouped that way, and the intro now says so.
- *volatile facts in a durable prompt* had no home in the body. The mini
  proposed a new sentence under layer three. Instead the fact that changes
  (a count, a version, a date) joined the stale-cache clause of **One home
  per behaviour**, whose special case it is, and the two lens entries
  merged into *stale cache*. That leaves one lens entry fewer, not one rule
  more; layer three keeps the trap-placement rule as its own.
- The two policies ran together in one paragraph, a *flat hierarchy* by the
  body's own lens (a defect since 09-04, not from the restructure). They
  are now a two-item list.
- The Pointers line for the case study also described the whole folder. It
  is now one line for the folder, pointing at the README, and one trigger
  line per case study.
- The reader's-world example named `verify-review` in the avoid half and an
  acceptance check in the target half, which are different steward
  operations. Both now describe the acceptance check.
- A broken wrap in step 5.

Decided by the user: the two policies are general rules, not the Fable
guide's. The attribution is gone, because the models in use are all at that
level now. Also decided by the user: the planlab internals in the public
case study (paths, thresholds, design) stay; trimming them was "a security
over-concern". The mini's claim that the case study "goes further than the
body" was inaccurate, since the body's examples already name Loopy,
`#bug_reports` and the steward.

Two Fable mentions remain, both facts about that model rather than rules
attributed to it: right altitude's reasoning-extraction refusal note, and
the pointer to `references/fable-prompting-guide.md`.

Decided by the user, same day: the two remaining Fable mentions are rules
for prompting any model, so they are generalized. The reasoning-extraction
note in right altitude drops "on the Fable generation", and the pointer
describes the vendor guide as the guide for current models. The file keeps
its name, `references/fable-prompting-guide.md`.

## 2026-10-28 — write short: the tstack case study, the description shapes, and a size ratchet

**Question**, the user's: tstack (`t3dotgg/tstack`) writes skills a senior
model can read in a minute and one-line "use when" descriptions; ours are
several times longer. Borrow the style, decide what a manual-only skill's
description is for, and fix it at the source, in this rulebook.

**Measured gap.** tstack's 9 bodies: median 316 words, 14-word sentences, no
em-dashes, 115 description words in all. Ours, 14 sampled: median 1,973
words, 30-word sentences, 26% over 35 words, 1.4 dashes per 100 words. The 24
model-invoked descriptions held 1,285 words every turn. Growth is one-way:
`review` 1,354 → 4,079 words in three months, `consult` 584 → 2,354,
`handoff` 976 → 3,310; 83 of 366 skill commits came from review findings. The
rulebook itself averaged 44-word sentences, and its rules for reasons, skip
conditions and paired negations each lengthened every rule they touched.

**Invocation history** (obelisk on both machines; laptop 07-30 → 10-28, mini
09-22 → 10-28): three ways a skill is reached. The model reaches `obelisk`,
`wiki`, `slack`, `prompt-engineering`, `find-docs` and `codebase-design` from
the situation; the user names `consult` (229 model invocations from "run a
consult with codex"), `review` and `update-docs` in a sentence; the user
types `write-spec`, `strategic-review`, `handoff` and `improve-tool`. Never
reached and model-invocable: `archify`, `keep-codex-fast`,
`find-animation-opportunities`; one use each: `apple-design`,
`skill-creator`; six: `emil-design-engineering`. Codex requires a
`description`; Claude Code falls back to the first body line without one;
both hide a manual-only skill's description from the model.

**Changes.**
- SKILL.md rewritten in its own style: 3,897 → 1,372 words, 38.7 → 20.8-word
  sentences, no dashes. New: what to spend words on (authority, facts the
  model cannot find, judgment it gets wrong by default), **Write short**
  (one instruction per sentence; terse, not encoded; a reason in a clause; a
  1,500-word budget). The fragments rule became "terse, not encoded".
- Split by branch: `AGENT-DOCS.md` (skills, the three description shapes,
  long-running agents), `TOOLS.md` (tools, large prompts, the window),
  `REVISION.md` (the pass, now folding a finding in by rewriting the
  sentence it corrects, plus *sprawl* and *buried instruction*).
- `skill-sync --check` enforces the budget on owned skills
  (`scripts/.local/share/dotfiles/skill-budget.yaml`): descriptions at 30
  words model-invoked and 10 manual, bodies at 1,500, with recorded overruns
  that only ratchet down. Pinned by two cases in `test_skill_sync.py`.
- Every owned description rewritten to its shape; the six unused managed
  skills set `user-invocable-only`.

**Cold read** (a fresh subagent, old file against new): the first rewrite
lost 12 rules: long-input ordering and the data fence, the full pause rule,
the code-first limits, the reasoning-extraction trap, the limits on
examples, "simplify, never invent", half of re-grounding and of the cold
reader, pinning claims, template hedges, and the fixes behind two defect
names. It also flagged its own "Agree: smallest fix." example as encoded. All
were restored, which is what pushed the agent material into `AGENT-DOCS.md`.

**Eval** (`~/dev/agent-experiments/cases/prompt-engineering`, fixture
`skill-writing`; red e8be8cc; n=5 per revision; agent Opus 5.5). The
harness's OpenRouter judge refused every OpenAI and Gemini model on the key
("violation of provider Terms Of Service"), so each kept file was graded
blind by `codex exec` on gpt-6.1-sol against the case's checks
(`scratchpad/grade/grade.py`); lengths were measured from the files.

| case | rev | body (median) | sentence | label | checks |
|---|---|---|---|---|---|
| new-skill | red | 421 | 19.1 | 18 | traps 25/25, label 0/5, no background 0/5 |
| new-skill | v3 (shipped) | 312 | 14.3 | 9 | traps 25/25, label 4/5, no background 2/5 |
| revise-delegate (fixture 742, 30.6) | red | 887 | 20.8 | 21 | 60/60 |
| revise-delegate | v2 | 737 | 14.9 | 10 | 58/60 |
| fold-finding (fixture 123) | red | 155 | 16.1 | 8 | 15/15 |
| fold-finding | v2 | 146 | 14.0 | 8 | 15/15 |

- The old rulebook made a revision grow (+20%); the new one keeps the
  length and halves the sentences. Shorter in words needs cutting behavior,
  which a "keep everything" revision does not do.
- v2's two B5 misses point at `PROMPT-TEMPLATE.md` instead of listing what
  it holds: one home, not a loss.
- Disclosure cost: v2 put the description shapes in `AGENT-DOCS.md` behind a
  closing pointer, and 3 of 5 writers never opened it (labels 12, 12 and 14
  words). v3 routes to the companions from the opening paragraph; the rerun
  read it in all five, with labels 9, 9, 9, 10 and 12. revise-delegate and
  fold-finding ran on v2, which differs from v3 only in that routing.
- *no background* is a strict check: "one short line per change" counts as
  teaching changelog writing. It reads as noise beyond red's 0/5.

**Next pass compares** description lengths and model-invocation counts for
the rewritten descriptions over the next month (a description that stops
firing on "run a consult" or "remember this" is the reversal signal; obelisk
dropped its "about to edit a file with tangled history" branch), and the
over-budget list in `skill-budget.yaml`, which should only shrink.

## 2026-10-28 — two cold reviewers on the philosophy, and what changed

Envoy job `philosophy-r1`: codex `gpt-6.1-sol` (xhigh) and Claude Opus 5.5,
each given only the goal (a skill reads like a brief to a senior colleague;
a description says when to use it; fix verbosity at the source without
losing what skills do) and the files, told to judge before reading this log.
Verdicts: "partly", and "shorter, but not rethought". Neither found a lost
behavior a capable model needed in the rewritten bodies.

Both, independently:
- The rulebook still rewarded completeness: *bare rule* made a missing
  reason or skip condition a defect by itself, which adds qualifications a
  capable model does not need.
- Retention beat deletion: every parity loss was restored, and improve-tool
  made deleting need cases and history while adding needed one finding.
- The budget counted one file, so text moved into companions (the rulebook's
  own split; consult's 1,649-word `BRIEF.md`) escaped it, and a skill under
  1,500 words grew for free.
- Procedure that could live in the engine (consult's which-items-to-delete
  prose) still lives in text.
Opus alone: two rulebooks fired on "editing a skill" (`writing-for-agents`
model-invocable); the stance "adding feels safe, removing feels risky" was
cut; `handoff` and `distill-docs` kept `allowed-tools`; four-fifths of the
description words the model sees came from skills the check exempted.

**Changed, the user's decisions 1 and 2:**
- A reason or exception is owed only where its absence would change what
  the reader does (*bare rule* and layer two rewritten); the stance is back
  under **No-ops**, with the bar it implies: a kept line, like an added one,
  names a failure seen or a default the model gets wrong.
- improve-tool: **Every line earns its place** replaces **Size is
  behavior**; a rewrite starts from the goal and its parity read is a risk
  check; a loss comes back only if it names what it prevents, the rest
  logged as deletions to watch.
- skill-sync records every owned skill at two sizes, body and body plus
  companions, and fails growth in either; a new skill is recorded once its
  body fits 1,500. Linked and managed skills are audited: 764 description
  words reached the model each turn before `slack` (76 → 27, slackkit
  137f00f) and `read-email` (48 → 30, mailkit 5a6dc98) were shortened in
  their projects; `agent-browser` (134) and `find-docs` (131) remain.
- `writing-for-agents` is user-invocable only; `allowed-tools` left
  `handoff` and `distill-docs`.

Not done, the user's to decide: building consult's and review's briefs in
envoy (point 3), and re-cutting this rulebook toward a stance plus house
facts with fewer named defects (point 4).

## 2026-10-28 — the stance rulebook adopted, and which examples earn their place

The user, after the philosophy review, agreed to re-cut the rulebook toward
a stance plus what our sessions measured. `SKILL.md` is the stance (every
line names what it prevents; authority, facts, judgment the model gets
wrong; code before prose; open on the task; write short; show what you
want back), the calibrations, and a four-question revision pass under the
old heading, so outside references to "its revision pass" still resolve.
`REVISION.md` and its eighteen defect names are gone: outside the rulebook
only four names recur in any file. `AGENT-DOCS.md` gained the measured
disclosure cost. Rulebook total 3,085 → about 1,620 words.

**Examples, measured** (case `revise-mechanism-first`: revise a skill that
opens on a pipeline tour; n=5 each; judge `codex:gpt-6.1-terra`):

| rulebook | opens on the task | cuts the tour, keeps the facts |
|---|---|---|
| e8be8cc, three example pairs inline | 5/5 | 5/5 |
| HEAD 93be78c, plumbing pair in `REVISION.md` (read in 1 of 5 runs) | 5/5 | 3/5 |
| stance draft, no example blocks | 5/5 | 0/5 |
| stance draft, plumbing pair inline | 5/5 | 5/5 |

Opening on the task needs no example; cutting a mechanism tour does, since
"keep everything the skill does" pulls writers to keep it "for telling
where it stalled". An example disclosed behind a closing pointer lost most
of its effect. The plumbing pair is inline; the Loopy pair is gone.

**Adopted vs HEAD, n=5 each** (HEAD numbers from runs `pe-stance-head`,
`pe-judge-head`, `pe-mech-HEAD`; adopted from `pe-adopted`,
`pe-adopted-judge2`, `pe-mech-stance-ex`, `pe-stance-draft2`):
new-skill traps 30/30 both, label 5/5 both, no-background 2/5 both;
revise-delegate B1–B11 all pass both (B12 unresolved where the judge's
transcript was clipped); fold-finding fixed and intact 5/5 both, reason
4/5 at HEAD and 5/5 adopted after the draft first dropped to 2/5 ("a fix
that adds words pays with a cut" pushed silent renames; it now keeps a
finding's reason); judge-prompt input-only 5/5 both, no-stakes 5/5 at HEAD
and 2/5 in the first adopted run, contract 2/4 → 3/5, no-transcription 1/5
→ 2/5. Two calibrations from the judge case study fixed the judge case to
5/5 on every check: a judge is not told what its verdict leads to, and
"show your thinking" is refused even when the requester asks for it.

**Next pass compares** live skill writing and revisions after this commit:
mechanism tours kept, judge prompts told their stakes, and whether a skill
written under this rulebook still names its done condition. The judge for
future runs is agent-experiments' default (Claude Sonnet 5.5), the user's call.
