# documentation standards — evidence log

Usage evidence for `docs/documentation-standards.md`, the shared standard
this skill and `distill-docs` apply. The standard is broadcast verbatim and
kept under ~14 KB, so its receipts live here.

## 2026-09-28 — first mining pass (improve-tool)

**Corpus.** Obelisk index, Claude sessions 2026-06-26 → 2026-09-28. Readers of
any copy (non-edit tool calls naming `documentation-standards`): 683 sessions,
194 since the shared copy began on 2026-09-11. `/update-docs` + `/distill-docs`
invocations: 106, 23 since 2026-09-05, each read to its next two user turns.
Check-block runs since 09-11 (`git diff --cached` plus the grep's pattern):
changelog 82 sessions, cardinal 79, PR/date 75, table 69, status-page loop 41,
post-merge 36. User-voice sweep: user text in doc-touching sessions since
08-20 on history/philosophy/depth terms, 24 hits read in context.

**Findings and dispositions.**

- **The status-page rule contradicted its only user.** planlab #7973
  (`origin/develop` 6894503677b) retired its status pages after session
  4fc50d59 (09-27) measured 14 sessions / 30 conflict hunks, 17 in per-PR
  owed items; that session's standards proposal was never integrated.
  dotfiles, itell and tabtype each bound the rule only to skip it.
  → Replaced with owed-read markers in the change's record, the
  "no region that every change writes" rule, per-milestone delivery state,
  and a marker grep. Verdict semantics follow the as-merged planlab rule
  (only a confirming comment closes), not the earlier proposal.
- **Docs accrete history and incident notes; the user asks for present
  design and its reasons** (024a9e0e 08-26, abd24d95 09-04, 4ce07439 09-19,
  a0710781 09-24, 4fc50d59 09-27). The Present-state rule already existed.
  → The user's purpose paragraph folded into the opening; lessons entries
  whose hazard is gone are deleted; a predecessor a reader might propose
  again is kept as the alternative the design beats.
- **Docs deeper than the reader acts on** (024a9e0e 08-26, 2eeff918 09-25,
  16b71a86 09-25). → "Mechanism below the reader's action" under what does
  not earn documentation.
- **PR-number rule conflict** (read, no stall observed): § What this change
  can know said docs cite the PR; the check block flags PR numbers in design
  docs. → The change's record cites it.
- **No change:** the other check-block greps (no false-positive complaint
  found in the sample).

**Verification.** The marker grep passes all 55 planlab marker lines on
`origin/develop` except legacy unnumbered ones, and flags a synthetic
unnumbered marker. Two cold readers (a production-read `/update-docs` in a
bindings-light repo; distilling history, incident and mechanism excerpts):
both took the purpose from the opening; their shared-cause findings (where
doubt lives after merge, what closes a read, decision vs history, lessons
retention, bindings location) were repaired. Not repaired: update-docs'
"after a change lands" wording and the `docs/*.md` pathspec default.

**Next pass compares.** Owed-read wording in sessions after the broadcast:
markers in records vs dated items on shared pages; user corrections about
history or mechanism depth after `/update-docs` and `/distill-docs`, against
the five sessions above. Revise if agents drop owed reads entirely (no
marker where production had to answer) or keep narrating predecessors under
the "might propose again" clause. External bindings still name the removed
status-page loop: planlab `pl-loopy-handoff` ("`<status pages>` is empty"),
itell `update-docs`, tabtype `CLAUDE.md`/`AGENTS.md`.

## 2026-10-28 — a brief instead of a gated procedure; doc-check

**Mined** (obelisk, both machines, 2026-08-29 → 10-28, 226 runs in 194
sessions; scripts were scratch): median 2.0 minutes and 11 tool calls per
run; 109 of 128 doc commits grew the docs (median +14.5 lines); 25 of 174
requests front-loaded "concise / high level / lean"; five sessions asked
for trims afterwards (2eeff918, 13bbb6dc, 2a777f87, bda3d27a, 4af0682b).
The gate held an item in about 31 runs: about 18 approved in a word, none
rejected, about 11 dropped when the user moved on, one annoyed
(1c9c81f0: "if something you can verify yourself, just do it"). The plan
template appeared in 25 of 215 runs. The check block ran in 49% of editing
runs; its real catches were broken `§` references and changelog phrasing;
in at least 3 sessions zsh left the live-doc list unsplit and the greps
passed against a path that did not exist. 20 runs were reshape requests the
diff-first steps did not fit.

**Changed:** the body is a brief (goal and done, scope including reshape
requests, writing against growth with the user's own words, authority in
place of the gate, report), 898 → 456 words. `scripts/doc-check` runs the
standard's check block on the staged docs, resolves each `§` reference
against the cited doc's headings, and prints each doc's growth in words;
live-doc pathspecs are separate arguments. `tests/test-doc-check.sh` pins
it (10 checks). The shared standard was rewritten in the same pass
(2,451 → 1,948 words, its section headings unchanged because other repos
cite them).

**Eval** (`~/dev/agent-experiments/cases/update-docs/sync-a-feature`, fixture
`docs-jobq`, hand-built: jobq's retries/idempotency/cancel branch with its
docs left stale; red 93be78c; n=5; graded first by `codex:gpt-6.1-terra`,
then, after the covers check stopped failing runs that documented the
fixture's real resend defect, by the default Claude Sonnet 5.5):
docs words 438 → median 862 at red (+424) and 649 with the rewrite (+211);
covers 5/5 and 4/5 (the miss: the three-attempt limit), stale, present
tense and committed 5/5 both; report 5/5 both under Sonnet (2/5 and 5/5
under Terra). The two judges disagree on details; the growth figure is
measured from the kept repositories.

**Next pass compares** live runs after this commit: doc growth per pass
against the 109-of-128 baseline, user trims after a pass, reshapes made
without asking that the user then reverts, and whether `doc-check` runs.

## 2026-11-16 — a change earns a doc edit only for what a later change owes

From planlab's Loopy pass (session `8b256d49`, mini2; the planlab entry in
`.agents/skills/pl-loopy-handoff/EVIDENCE.md` carries the corpus). The
standard already said inventories and mechanism do not earn documentation,
and the per-change sync produced them anyway: 36 of 50 sampled hunks added to
planlab's infra docs were names, lists, status or mechanism; live docs grew
0.49 → 5.08 MB in 3.5 months; a deleted route stayed described on the
always-read page for 3.5 months. The rule existed and was broken, so this pass
changed the trigger and added checks rather than restating it.

**Changed in the standard:** § When docs need updating (tiers indexed by code
change: "a new function, flow, or option") became § When a change touches the
docs: an edit only for a moved boundary or owner, an invariant, a decision or
a route, found in what the work learned (review findings, guards, the user's
decisions, the first wrong attempt); a sentence a behaviour-preserving
refactor could falsify is cut, never brought up to date. "Code read aloud"
joined what does not earn documentation; a binding may no longer ask for
content the standard gives to code; a doc/code disagreement over a
description resolves by cutting the description.

**Changed in update-docs:** the same trigger and default ("no doc change,
because …" is complete; owed records are still written). `doc-check` now fails
(exit 1) on: a live doc that grew without `--grew '<doc>=<kind>: <why>'`
(printing a `Doc-Change:` trailer), a dead backticked repo path or code
identifier, a broken `§` reference (wrapped lines, heading leads and numbered
entries resolve), and a heading removed while code, a skill or a live doc
still cites it. `--stale` lists doc lines naming what the branch removed;
`--since REF` measures growth from the merge-base. Identifier lookup reads the
tracked sources once (a 180-file diff checks in about 50 s). Suite: 25 cases.

**Verified:** in planlab, six cold sessions planned the same merged-PR tasks
on the trimmed tree with the same constraint score (30/32) and 22.7% fewer doc
bytes read. A fresh reader's pass on these texts found the no-change path
skipping the cut step and doc-check missing Markdown citers and PascalCase
names; all three fixed with cases.

**Then shortened** (same day, at the owner's ask): the standard went from
2,177 to 956 words — what to document, what good docs look like (one worked
avoid/prefer pair), when a change touches the docs, and each anti-pattern
beside what replaces it; the grep block is doc-check's. update-docs is three
steps (record, cut, check). Checked by a cold reader on a real `brief` commit
(it drafted the right invariant and decision and stopped to ask a decision's
reason; four gaps fixed) and a parity read against the long text (six
accidental losses restored: --stale on uncommitted work, the gap sweep, never
silently matching code, stable numbering, routing a new doc, a stated reason
for each kept candidate). Deliberately dropped: the default 100 KB hot-path
budget (each project's bindings set ceilings), the spine/satellite and
live-initiative shapes (planlab's bindings), and the rules for editing the
standard itself. Bring one back if a project without that binding regrows it.

**Next pass compares:** across the projects that take this standard, the share
of update-docs runs ending "no doc change"; `Doc-Change:` trailers read by
kind; and doc-check false positives the user had to `--allow` (more than one
per run means the identifier rule is too eager).

## 2026-12-10 — doc forms and the doc process, by controlled experiment (assessment, no text changed)

Session `8bd20bdb` (mini2), at the owner's ask: test leaner doc regimes, a
slimmer sync and comment policies on planlab's Loopy tree. One Neon consult
reshaped the design. Ledger, scripts, cards and distilled docs:
`~/dev/agent-experiments/runs/doc-experiments-2026-12-10/`; runs `doc-forms-e1`
(+`-neon`, `-medium`) and `doc-process-e2` beside it; cases
`cases/doc-forms/`, `cases/doc-process/`.

**The November promises, measured.** Live-doc bytes (bindings pathspecs):
8.14 MB (11-15) → 7.16 (11-17, the trim) → 8.40 (12-10), about 54 KB/day,
faster than before. Since 11-17, top-level design docs grew only +2.8k net
lines; non-live specs/records/issues +58k and initiative folders +25k. The
growth gate passed every time: 180 commits carried `Doc-Change:` trailers.
60 hunks added since 11-17, judged by Opus and Neon: 37–39% of words
mechanism, inventory or history (November: 72%), 30–34/60 refactor-fragile.
Reads, 515 planlab sessions on mini2 since 11-17: non-live files 8,897,
top-level 5,500, subfolder live docs 6,508, `documentation-standards.md`
484. 50 random live-doc paragraphs checked against code at the freeze
commit: 25 true, 14 uncheckable, 11 wrong (6 stale, 5 partly), most of
the wrong ones in dated specs and records; 21 recoverable from code in
minutes. The owner retyped "simplify / untangle / concise / short and
clear" in 6+ of ~30 sync requests since 11-25.

**E1, readers.** Planlab at `1b621a5f92` (11-25), orphan single-commit
fixtures (no history leak). 7 tasks from Loopy PRs merged in the next
fortnight (5 plans, 2 implementations; real opening goals where found,
one real brief), checks written from what each PR shipped and review
corrected. Arms: `asis` (docs/loopy 30 MB), `pruned` (non-live deleted,
3 MB), `decisions` (pruned + each live doc distilled by Opus into a decision
record, 1.2 MB), `map` (one 44-line code map, onboarding routes pointing at
it, 16 KB). Opus 5.5 high, 18–19 runs per arm, judged by Opus (Neon agreed on
18 of 20 sampled verdicts). Check-pass share, paired by task, vs `asis`
(0.66): `decisions` +0.02 [−0.10, +0.11], `map` +0.05 [−0.03, +0.13],
`pruned` −0.00 [−0.09, +0.06]. `decisions` 0.8 min faster
[−1.4, −0.3]; doc files read 12.7 → 7.7 → 4.2 (map). Neon high (7 per arm):
0.72 / 0.72 / 0.70. Opus medium (7 per arm, asis vs map): 0.60 vs 0.62. A
doc stating the design that caused #12942's bug did not lower `asis`. One
task (#12641, follow an existing pattern) was bimodal in every arm.

**E2, writers.** Five merged PRs at their finished state, code applied and
doc edits held back, the building session's turns and reports as
`~/notes.md`: a small feature, two retirements, a package move with its
spec, a fix. Arms: `/pl-loopy-handoff sync the docs` as it stood; `slim` (a
173-word brief: decisions and invariants only, cut what the branch made
false, no mechanism or history); `slimlint` (slim + a lint failing
identifiers, history words, PR/date refs, entries over 90 words). Opus
high, 2 runs each. Judge pass 3/10, 8/10, 5/8; "nothing added is false"
8/10, 10/10, 8/8; minutes 6.9, 4.1, 5.1; agent $ 2.18, 1.40, 1.76. On the
narrator retirement (#13113) `current` left the narrator described (13 and
1 mentions, a banner narrating its removal); both slim arms left none. Blind
ranking of the doc diffs with the real merged diff among them (Opus, Neon,
two orders each; 1 best): slimlint 0.61/0.59, slim 0.54/0.49, current
0.47/0.43, real 0.32/0.53. The lint's scope was too wide: on #12548 it made
the agent rewrite the branch's own spec (349 → ~40 lines), and on #13082 one
agent left a stale line rather than re-add its identifiers. Every arm
recorded "the switch was retired" as a decision on #13082, which the
owner's "as if there was never a flag" forbids.

**E3, comments.** 60 comment blocks (≥3 lines) in Loopy source, two judges:
why 33–35, contract 14–18, what 7–9; stale 2/60. History patterns over
96,624 comments in Loopy-owned code, 12 sampled per pattern, judges
agreeing: "used to" 12/12 history (178 hits), PR refs 12/12 (177),
"formerly/previously" 10/12 (45), "is now" 8/12, dates 5–6/12, "was
removed" 4–5/12, "no longer" 2/12. 569 comments cite `specs/`, `records/`,
`issues/` or `research/` paths.

**Reading.** On real Loopy tasks the doc tree's size did not move the
outcome in either direction at high or medium effort, so its cost (writing
time, rot, reads) buys little; the November trim did not hold because the
sync adds by design and the gate accepts any reason. A slim brief wrote
truer, leaner docs for less, and cut retirements the current sync left.
Comments are the low-rot layer and carry the why; only history wording in
them earns a lint. Limits: planning-heavy tasks, one checkout date, judge
graded; long-horizon effects (re-proposing a rejected design over months)
not measured.

**Open comparisons** (run after any change this pass leads to): live-doc
bytes per day against 54 KB/day; share of syncs ending "no doc change";
the E2 cases replayed against the adopted brief (expect ≥ slim's 8/10 and
no retirement residue); an E1 rerun on a later freeze if docs are cut to
decision records.

### 2026-12-10, later — the revised sync replayed

Drafted from E2 (copies in the ledger's `rev/`): `pl-loopy-handoff` § Sync
rewritten around decisions and invariants with their guards, cutting what a
branch made false and leaving no trace of a retired feature; the standard
and BINDINGS stop asking for symbols; `doc-check` loses the growth gate and
fails history wording, PR/date references and newly introduced code names on
live docs, with `--ledger` exempting the ledgers whose entries cite their
records. A fresh reader's ten findings were folded into draft 2 (the guard
back in an invariant, a reason asked never inferred, the Close's
`Doc-Change:` clause gone, the ledgers exempted). Replayed as
`/pl-loopy-handoff sync the docs` on the five E2 PRs, 3 runs each:

| arm | pass | nothing false | live words added (median) | min | $ |
|---|---|---|---|---|---|
| current | 3/10 | 8/10 | 304 | 6.9 | 2.18 |
| revised (draft 1) | 7/15 | 13/15 | 258 | 5.5 | 1.87 |
| revised (draft 2) | 6/15 | 15/15 | 266 | 5.8 | 1.78 |
| slim brief alone | 8/10 | 10/10 | 229 | 4.1 | 1.40 |

Blind ranking of every arm's diff with the real merged diffs (Opus / Neon,
1 best): draft 2 0.61/0.61, draft 1 0.61/0.55, slimlint 0.51/0.54, real
0.41/0.47, current 0.39/0.38, slim 0.32/0.38. The slim brief passes the
narrow checks by writing little and ranks last where a branch settled
decisions (the retirements, the package move); the revised skill ranks first
there and left no narrator mention in any run. Where it still loses (#12695,
0/3): a small fix gets a dated issue record carrying its owed read, which
the judges read as history and mechanism.

**Shipped** (owner's go, same day): the standard's three edits, update-docs
step 3 without `--grew`, and `doc-check` as drafted (growth printed only;
`history` and `code-name` fail on live docs; `--ledger`; `--since` now also
sets the lines checked), its suite rewritten to 14 checks, all passing. The
copies in tabtype, brief and envoy were committed there; planlab's goes with
its `pl-loopy-handoff` PR. Next pass compares the open comparisons above
against syncs run after this commit, and counts `code-name` failures a
writer could only clear by dropping a term the README must define (more than
one a week means the rule needs an escape).

### 2026-12-11 — the shipped sync replayed

The text #13795 merged (fold, spent-spec deletion, open-item marking, the
narrowed doc-check) on the same five PRs, n=2, Opus judge: 7/10 pass, against
3/10 for the sync before it and 6/15 for draft 2. Both 12695 runs fail as
every arm before them did: the writer adds an issue record that retells the
bug and the fix instead of one rule a later change could break. One 13113
run fails on a decisions entry that narrates the retirement and claims more
was removed than the branch removed (an `@ignore`d column stays) — the only
false claim in the replay. Ledger: `agent-experiments/runs/doc-process-e2/v*`.

Planlab followed the same day: the search docs cut to decision records
(#13796), the comment rule `loopy/no-history-comment` with about 530
comments rewritten and 35 spent specs deleted (#13800, merged over a
develop-owned red test by the owner's waiver). The rewrites erred at 5/41 and
7/44 in two Astra rounds; a pass that made the verifier name the code behind
each quantifier brought a fresh sample to 0/40.
