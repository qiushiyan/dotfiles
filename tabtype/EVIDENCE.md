# TabType snippets — evidence log

One entry per mining pass over how the snippets are used; counts are written
so the next pass can re-run them.

## Standing decision and next comparison

Keep stop points in the snippets. Name an operation the receiving skill
already teaches and spell out the observable result when a harness may
miss that skill. On the next no-spec builds, compare review requests for
a missing regression test against the previous build prompt. Restore its
explicit explanation if builders skip the test because the cue was unclear.

## 2026-12-31 — seven keys and three skills retired

**The user meant** fewer names to remember: a key earns its place by being
sent, and one nobody sends goes unless a driver needs it.

**Counts.** By hand, TabType's own record (`~/.config/tabtype/history.json`
on mini2 and the laptop, entries back to 09-28). By a driver, `key` in
`~/.local/state/drive/batches/*/events.jsonl`, where each send is written
twice. A driver's step reaches a session as `@…/sends/<step>.md`, so Obelisk
`turns` misses it.

| Key | By hand | By a driver | Instead |
|---|---|---|---|
| `implement-spec` | 14, last 11-08 | about 40, last 12-22 | the build message in `drive-session/SKILL.md`; specs are opt-in |
| `blind-pair` | 3, last 12-18 | none | `blind-pair-retro` (16); `/start-session` for a fresh pair |
| `help-me-reply` | 0 | none | the slack skill drafts |
| `revisit` | 1, the day it was added | none | the question in plain words |
| `roadmap`, `postal`, `address` | 1, 0, 0 | none | nothing |

**Kept on the user's word:**

- `recap`, as the driver's own key: 0 by hand, about 240 by drivers. The
  decision brief (`drive brief`) lists only open questions. Of 117 December
  recaps on mini2, 55 followed `strategic-review-brief`, and one (12-28,
  `day-three-quick`) named four things its brief had left out.
- `steering`: 14 by hand, last 12-09. Both consults load `codebase-design`,
  but the user wants the path at hand.
- `spike-check`: 1 by hand, 10-06, none by drivers. It is the only key that
  spikes and then stops, and that one use changed six details of a design
  before the build (`mac:38499815`). Drivers now also ask in plain words.
- `what-changed-for-me`, unused, until its trial's month is up (01-17).
- Planlab's four batch-planning keys, last sent 11-25.

Skills `vitest`, `refactoring` and `teach` went: the sessions that opened
them were maintaining or discussing skills. `tailwind-best-practices` and
the grilling and architecture skills stay on the user's word.

**Next pass** drops `what-changed-for-me` if it is still at zero, and checks
that the first specs built without `implement-spec` were reread.

## 2026-12-30 — `finish-batch` saves what it stops

**What the user meant** (12-14, `mini2:fd666cbf`, before the key existed): no
more sessions in this batch, "whether its suggested by a session after
next-milestone or findings along them way, acknowledge them in docs and
handoffs". The first draft (`codex:01a284dd`, 12-17) kept that; the shipped
text shortened it to "skip next-milestone asks".

**Corpus.** Obelisk `turns` with `role = 'user'` holding the snippet's text,
12-17 to 12-30, three machines: 8 sends in 6 Planlab batches, 5 with
`go-to-bed` in the same message. `drive log` for each batch after the send.

- **The limit held.** No new work item was opened without the user's word.
  This counts sessions opened, not work growing inside one.
- **The next milestone was lost.** On 12-19 two finished sessions named a
  `next-milestone` review as their next step and the driver closed both with
  "No next-milestone (G5)", the limit's grant.
- **The user's own edit was not enough.** Their first send (12-17) said to
  keep what next-milestone asks produce. Nobody was sent the key, and the user
  had to ask on 12-18; two briefs followed, and one became #14605.
- `next-milestone` was sent 8 times from 12-07 to 12-16 and never from 12-17
  on. Two of those later batches had no `finish-batch`, so it is one cause.

**Changed.** The snippet names what to save and still sends `next-milestone`,
saved as not picked. `drive-session` SKILL.md, PLANLAB.md and the pipeline doc
carried the same skip rule and changed with it. An older fault is saved
without an ask, even one the batch made more common (the user's yes, 12-30).
"Record the limit" left the snippet: SKILL.md owns it. To pay for the words,
SKILL.md's design and spec bullets became a pointer to the pipeline doc's
§ Choosing the path, keeping the rule that only a yes sends `/write-spec`.

**Checked** on the two real 12-19 closeouts, by fresh Opus readers planning
the driver's commands with nothing executed. Old text: `next-milestone` sent
at 0 of 4 moments. Candidate: 4 of 4. Final wording: 2 of 2. None started new
work. One probe of the shortened spec route kept its stop. A cold reader's
five gaps are folded in: a report line, a save before `recap`, a session that
still owes work stays open, the test for an older fault, design-only sessions.

**Next pass compares** the next batches that carry the key: is a brief marked
"not picked yet" left for each landed milestone with more to come, and does
the next `route-recap` read it? If desks pass over them, save one line instead
of a full `next-milestone` turn. If the user keeps adding saved faults back,
let the driver ask about ones the batch made worse.

## 2026-12-22 — both consult snippets ask Opus and Astra

`consult-design` named Fable and Astra, `consult-then-build` Fable alone. The
comparison and its limits are in the consult skill's `EVIDENCE.md`, same day.
The owner approved the pair for both. Planlab's copy of `consult-then-build`
is PR #14807, iTELL's private copy changed in place, and the personal Burns
desk key now says Opus and Astra. The batch-notes consult followed the same
day, though judging notes was not compared: it checks notes for claims that
mislead, and Fable made the most false claims. iTELL's two review keys now
ask Astra, as the global ones do, and drop the retired "full review".
`retired-snippets.toml` holds the old openings so earlier sessions still
show their step.

## 2026-12-22 — the brief's builder stops its own wait

`strategic-review-brief` asks the builder to stop any local wait or poll on
the PR before it replies. On 2026-12-21 two drivers had told builders to keep
their wait running; one wait ended 90 s after the brief, resumed the builder
and buried the line under a turn that waited two hours. The stop belongs in
the snippet because it is the builder's act and the owner sends the key by
hand too, so `PLANLAB.md` tells the driver to add nothing about waits. In 6
of 6 real builders told to stop a wait before writing the brief, the stopped
job's notification landed inside that same turn. "Reads the PR from here"
became "as it stands": a kept builder could read the first as the reviewer
taking the PR over. Pacing the brief's wake is drive's (`EVIDENCE.md`,
2026-12-22 there).

## 2026-12-17 — attended pairs and finishes

Screened December 3–17 across three machines with Obelisk and checked
11 driven batches. Seven of nine paired investigations had matching
normalized openings. One side shipped before the discussion and reverted
(669aec2c). The user wanted identical first inputs and a stop. Keep two
fresh panes separate from the later peer discussion. Three consecutive
batches had limits on further work. A later explicit addition did not
remove the limit. The user wanted a lightweight personal finish and
separate scope and overnight controls.

Treat the explanation, revisit and drafting keys as trials. At the next
month's review, compare actual expansions with equivalent handwritten
requests and check whether the answer served its purpose. Retire a key
with repeated opportunities and no use or no benefit. Sparse opportunities
leave it undecided. Keep `spike-check` for the deliberate stop and project
driver paths. Old personal review openings remain readable by claude-steps.

## 2026-10-04 — what is expanded, and what is typed by hand instead

Session `77644487`. Its scratchpad is temporary; the query scripts survive in
that session's transcript as the heredocs `fp.py`, `gen.py`, `q5.mjs` and
`q6.mjs`.

**Corpus.** Laptop obelisk index: Claude user turns 2026-06 → 10-04 (12.7k),
Codex 2026-05 → 10-04 (4.7k). The mini's index over ssh: 09-25 → 10-04 (700
Claude turns; sessions moved with `claude-tomini` appear in both).
`~/.config/tabtype/history.json`: 09-27T21:55Z → 10-04 only; a test run reset
it (`test:item-*` rows), fixed in tabtype `cd8ff20`.

**Predicates.** A use is a user turn (`role='user'`, `content_type='text'`,
not meta, not sidechain, not a continuation summary) containing the first
line, to 80 characters and with a leading `/command` stripped, of any
committed version of the snippet's `expand`; the longest match wins. A
slash-led snippet is stored twice (the paste and the `<command-name>` row), so
sessions are the unit, not turns. Hand-typed patterns: Claude turns since
08-05 (8,045 turns, 950 sessions), text cut at the first snippet fingerprint,
turns over 5k characters dropped, matched case-insensitively against:

```text
end to end      implement .{0,40}end[- ]to[- ]end|build .{0,30}end[- ]to[- ]end
no poll         no poll|handle (review )?once
closeout        pl-loopy-handoff-distill\s+(branch )?merged
consult         (consult|consultation)( round)? with codex|codex to settle
spikes          (run|do|build|write|try) (some |a few |a |local |quick |throwaway )*spikes?|spike (it|this|first)
plain terms     plain (terms|english|language)|simple terms|layman|explain .{0,30}(simply|plainly)
defer docs      (defer|skip|no) doc(s|umentation)? updates?
```

**Validation.** For 09-27 → 10-04 the fingerprint counts against TabType's
own counter: `implement-spec` 10 vs 10, `review-verify` 2 vs 2, `prompt-check`
7 vs 8, `loopy-review-verify` 15 vs 13, `loopy-prompt-check` 9 vs 8. Mid-body
phrases of the stopped snippets show no later use than the first-line count.

**Limits.** Expansions into non-agent apps are invisible before 09-27.
Planlab's `.tabtype.local.toml` is gitignored, so earlier wordings of the
`loopy-*` keys are undercounted. "Never" means never since May/June.

| finding | evidence | verdict |
|---|---|---|
| 13 keys never expanded | 0 hits, first line and mid-body | removed |
| the hand-carried plan/review loop is dead | 10 keys, last uses 06-22 → 07-31; `/consult` 148 and `/review` 151 sessions in September | removed |
| 8 one-offs | at most 4 uses each, none after 08-07 | removed |
| `write-spec` | 47 uses / 43 sessions, last 08-30; `/write-spec` skill 63 sessions in September | removed on the user's word |
| `compact-for-impl`, `compact-for-review` | 51 / 23 (last 09-16) and 38 / 28 (last 08-21); about 40 laptop sessions ran a bare `/compact` since 09-21. Why the staged form stopped is unknown. | removed on the user's word |
| `handle-review` | 48 / 43, last 08-01; `/pl-handle-code-review` 108 sessions in September, 26 laptop + 14 mini of them typed as "handle (review) once, no poll" | global key removed; planlab-local `loopy-handle-review` added (wording: the revision pass below) |
| `think-holistic` | 101 / 83, last 08-30; no replacement identified | kept on the user's word |
| `loopy-closeout` | last 09-23; "/pl-loopy-handoff-distill merged (and deployed)" typed in 18 + 8 sessions since | shrunk to the typed form |
| "implement end to end" with no spec | 90 sessions in 60 days, 23 + 5 since `implement-spec` came into use on 09-21 | `implement-now` added; "defer doc updates" (64 sessions) left to `rules/docs.md` |
| `consult-codex` | 0 uses since it was added 09-21, against 19 + 8 sessions phrasing the same ask by hand; the user had not known it existed | reshaped: slash-led, cursor at the end |
| standalone spikes | "run some spikes" in 30 sessions / 36 turns over 21 days; 30 turns ask to prove an approach, 6 a diagnosis, 6 name a consult | `spike-check` added; `consult-verify` (2 uses, 09-01) removed |
| consult, then build unless a decision is the user's | 8 laptop + 2 mini sessions, 09-27 → 10-04, voices codex and opus | `consult-then-build` added beside `consult-codex`: the two differ in where they stop |
| "plain terms" | 58 sessions in 60 days, 6 since 09-21 | no snippet; watch |

**Revision pass** over every kept snippet against the prompt-engineering
rulebook, with one cold reader on five scenarios.

- `think-holistic`: opens on the task and the write-up's order in place of a
  bolded "don't"; the preparatory-refactoring caveat moved from the tail into
  step 4; step 5 asks for approaches that differ in kind, per the usage lesson
  "the alternative you ask for is the alternative you get" (measured on the
  pickup gate, not on this snippet); "Interview me" became "Ask me" in one
  write-up, where the cold reader could not tell one turn from two.
- `review-verify`, `spike-check`: name the spike skill's moment and leave the
  discipline, the count and the report shape to the skill, which the snippet
  had restated. `spike-check` overrides the skill's "take the costliest one"
  in so many words, because the typed asks were plural.
- `consult-then-build`: one round; stops only on what a default cannot
  settle. The first wording stopped on any "product or direction fork", which
  the cold reader read as the unanswered questions it was meant to default,
  and asked for "open questions with defaults", which the consult brief's
  "prose, not a questionnaire" forbids.
- `loopy-handle-review`: says the skill's own single-round trigger ("owns the
  loop and will re-invoke"). "Once, no poll" was followed by a wait call in 5
  of 31 turns since 09-10 (upper bound: any `sleep` counted), against 217 of
  272 for the bare command.
- `loopy-prompt-check`: the rulebook path is home-relative, so the laptop's
  and the mini's copies can be the same text.

Keeps, with reasons. `implement-spec` reads awkwardly ("mental model on") but
its first 80 characters are the session board's match key, and the change
would be cosmetic. `prompt-check` repeats the rulebook's "short, with an
example" because the user asks for it beside the pointer every time, and its
"no literal tests" is a line the user drew. `elaborate-questions` echoes
`think-holistic`'s question lanes on purpose: it fires in sessions that never
saw that snippet. `loopy-closeout` and `consult-codex` are the user's own
words to a skill that owns the rest. The numbered steps in `think-holistic`
stay because the reading genuinely comes first.

**Not done.** `tabtype/CLAUDE.md` § Invariants still governs the removed
families.

**Next pass compares**, from `history.json`, four weeks of counts per key:

- `implement-now`, `loopy-handle-review`, `loopy-closeout`, `consult-codex`,
  `consult-then-build` and `spike-check` each expanded in at least three
  sessions, and the hand-typed counts for the patterns above lower than this
  entry's. A key still at zero while its phrase is still typed has the wrong
  wording or the wrong home; revise or remove it.
- Any removed key retyped from memory or pasted from Git history is a removal
  to reverse.

## 2026-10-05 — closing a tool's branch out is typed onto `/update-docs`

Session `dec38617`; the queries are the `obq-dec38617-*.mjs` heredocs in its
transcript.

**Corpus.** Laptop obelisk index, Claude user turns 2026-08-05 → 10-05
outside planlab and itell (`project NOT LIKE '%planlab%'`, `'%itell%'`,
`'%worktrees-main-%'`), not meta, not sidechain, not a continuation summary.
The mini's index was not read.

**Predicates.** An `/update-docs` session holds a turn with
`<command-name>/update-docs`. A closeout tail is that turn also matching
`merge`, `install` or `push`, case-insensitively: an upper bound, since "I
will merge afterwards" matches too. A typed merge is a turn under 400
characters with no command, matching `merge%main` or `merge back`. A typed
cleanup is a turn under 400 characters matching `clean%branch`,
`clean%worktree` or `delete%branch`.

| finding | evidence | verdict |
|---|---|---|
| the closeout rides on the docs pass | 13 of 60 `/update-docs` sessions carry a closeout tail, all 09-21 → 10-05, across claude-steps, headroom, envoy, tabtype, twin, slackkit, cout, brief and dotfiles: "update docs and merge back into main", "sync and merge into main and install" | `closeout` added, led by `/update-docs` |
| the merge is also typed bare | 7 sessions | covered by `closeout` |
| branch and worktree removal is a second, later ask | 6 sessions / 7 turns, e.g. "cleanup merged branchs and worktrees for this repo" | folded into `closeout` as its last step |
| review, then the closeout, as one ask | 0 sessions typed it; one (headroom, 10-01) asked for the merge and install first and the review after | `review-then-closeout` added on the user's word |
| `twin sync` in a closeout | 0 typed; the command is days old | named in both snippets, where it replaces "install" |

**Wording.** Both snippets carry the order and the stops as four numbered
steps, and leave the docs pass, the review round, a conflict, the install and
the removal to `update-docs`, `review`, `resolving-merge-conflicts`,
`twin sync` and `gwt remove`. One cold reader played five scenarios (a linked
worktree, work on main, a conflicting merge, a review with and without a
design objection); what it changed:

- The removal runs from the main checkout: `gwt remove` refuses the worktree
  it is run from, and the first wording's "a refusal means keep it" would
  have kept every branch a session stood in. It stays last because the
  session's own directory goes with it, so the sync's status block carries a
  local-only line for the branch, which the step names.
- A conflict is resolved, not a stop: `resolving-merge-conflicts` says
  "always resolve", and the first wording contradicted it. A failing check
  stops with the merge unpushed.
- The review variant keys its stop to the review skill's report opening on
  "nothing needs you". A design objection the session rebutted also stops
  it, which the skill alone would not; minors are fixed and round 2 runs
  first when the skill calls for it.
- The docs plan's gated items are approved in advance, on the user's word,
  where the project's bindings allow them (claude-steps keeps shipped specs
  as build records), except a doc/code disagreement settled by changing the
  described design.
- `twin sync` is told its target: bare, it syncs every repository.
- Work committed on main gives `update-docs` an empty diff, so the snippet
  names the range: this session's commits.

Keeps. "One of my own tools … no PR" changed nothing for the cold reader in a
tool's repository; it is there for a paste in planlab, which was not played.
The end state in each opening sentence is what the reader reported against
when the mini was unreachable.

TabType's checkout holds both keys again in `~/dev/tabtype/.tabtype.local.toml`,
replacing the global ones there: step 3 is the per-release procedure in its
`docs/releasing.md`, since `twin sync` does not cut a release. The file is
gitignored and exists on the laptop only.

Not tested: a paste in a live session, and whether a session survives the
removal of the worktree it was started in.

**Next pass compares**, from `history.json`, four weeks of counts: `closeout`
expanded in at least three sessions and the closeout tails on `/update-docs`
lower than 13; `review-then-closeout` expanded at all. A key still at zero
while its phrase is typed has the wrong wording or the wrong home.

## 2026-10-15 — the build session writes the strategic review's opening prompt

Session `mac:9f01709a`; the evidence is the strategic-review skill's
evidence log, 2026-10-14 entry
(`claude/.claude/skills/strategic-review/EVIDENCE.md`).

**Why the key exists.** The user ends a large build by asking the session,
in their own words, what the coming strategic review should look at. A
replay of four Planlab PRs measured the answer itself:
- The build session was forked at the moment each review opened, and its
  paragraph was handed to the reviewer.
- The paragraph found 3.9 of the 18 checked defects the real reviews had
  missed, against 1.9 for the bare `/strategic-review <PR>`.
- It was the cheapest arm, with no consult round.

**Wording.**
- The snippet asks for the prompt itself: one fenced block, opening with the
  slash command, so it pastes as is.
- It carries the four kinds of doubt the replay's briefs held: the
  behaviours that cost most if wrong, the parts the builder is least sure
  of, what is unmeasured, and lessons to absorb before merge.
- It asks for no reassurances, under the Independent judgment invariant.
- No cold reader or live paste has tested it.

**Next pass compares**, from `history.json` and the strategic-review
sessions:
- `strategic-review-brief` expanded in at least three sessions;
- briefed reviews against bare ones, by findings and by what later rounds
  still find.

A key at zero while the request is still typed by hand has the wrong wording.

## 2026-10-17 — the light path's build stops at its report

Session `mini:e0ebda78`, an `/improve-tool` pass over the agent workflow set
against Felix Rieseberg's "How to be more ambitious" (2026-10-13), whose Depth
section asks for an outside judge instead of the model judging itself. The
ledger stayed in that session's scratchpad.

**Corpus.** Obelisk on the mini only; the laptop was unreachable. A use of
`consult-then-build` is a user turn containing `run a consult with astra, one
round`: 7 sessions, 2026-10-14 → 10-15, 6 planlab and 1 claude-steps. The
window runs from the snippet to the next real user turn.

**Observed.**
- **No review before "done".** None of the 7 builds ran a review round before
  reporting. 6 drove an instrument: the running stack in 5, a test against the
  old code in 1.
- **The review came next anyway.** The user's next turn asked for one in 5 of
  7, and 6 of 7 had one eventually.
- **It found something every time.** All 6 planlab builds drew review findings
  after being reported done, criticals in two:
  - #9036 (`fcf8ab0b/9bc23b1b`): an answer split across a transaction boundary.
  - #9081 (`8513072d/6fe53425`): joins that never finished looked finished.
- **One build went past its stage.** #9033 (`ad5f78fc/8da71859`) opened a PR,
  ran the code-review loop and reported "🟢 PR #9033 has finished its automated
  review and is ready for you to merge … nothing needed fixing", while noting
  that Codex and cursor-bugbot never reviewed it. The cold review the user
  asked for next found tokens opened to grading and stored images, patches and
  prompts.
- **The personal-tool build** (claude-steps, `a232c685`) closed out with no
  review.

**Not the cause.** The code-review loop's report of 10-04, "the merge is your
call" on a red CI (#8447, `d4cdf757/df5e2bca`), was fixed in planlab #8931
(10-12), which reads CI on the PR head. #9033's report followed that loop's
contract; the gap is the stage the build skipped.

**Changed** (the user's decision). Both keys, global and planlab, end:
"Stop at the report: the review comes next, so don't open a PR or call the
branch ready." The global key is `b12b0f2`; planlab's gitignored
`.tabtype.local.toml` carries the same line and was live from 10-17.
Rejected: folding `loopy-review-verify` into the snippet. It would save the
turn the user sends after 5 of 7 builds, but it changes the stage structure
the pipeline and drive-session follow.

**Not tested.** No replay: replaying this snippet means a whole build on the
live stack. No cold reader.

**Next pass compares** light-path sessions after the line went live (planlab
from 10-17; the global key once this branch reaches main):
- a PR opened or "ready" claimed before any review round (1 of 7 before);
- the user's next turn after the report (a review in 5 of 7 before).

Revise if sessions now stop short of work the user expected done, so that the
next turn is more often "continue" or "open the PR" than the review itself.

## 2026-11-05 — the maintenance pass gets a key, and the review closeout names fable

Session `mini2:f6f07667`, an `/improve-tool` pass; ledger
`maintenance-pass-frictions.md` in its scratchpad (temporary).

**Corpus.** Obelisk on all three machines. A maintenance pass is a first
user turn in a `~/dev` tool that asks for a whole-project quality scan by
naming `thermo-nuclear-code-quality-review`, `codebase-design` or
`test-audit`, or that opens "Run open-ended explorations". Waves: 09-29
(1), 10-01/02 (5), 10-04/05 (3), 10-24 (6), 11-04/05 (8). The deep cohort
is the 11-04 wave on mini2: headroom `72385529`, brief `abf219e8`, clikit
`aa0c4bce`, mailkit `46790b85`, gopen `777137d9`, slackkit `84b07ebe`,
twin `a1e7643d`. Its window runs from the snippet to the next real user turn.

**Observed in the cohort.**
- **The prompt is hand-assembled:** 5 texts in 7 sessions. The test-audit
  line came as a second turn after an interrupt (headroom), the whole text
  was pasted twice (brief), and the line was left out of two (mailkit, gopen).
- **Skills read:** thermo-nuclear 7/7, test-audit 6/7, go-cli 0/7,
  codebase-design 0/7. go-cli holds the performance traps and module design
  a Go pass needs. thermo-nuclear is written for a branch's diff, which the
  user hedges each time ("one reference but not all").
- **"Existing history" was read two ways:** Obelisk sessions in 4/7, git
  alone in 3/7. Usage-derived defects led 4/7 reports.
- **Tooling:** every session wrote its own mutation runner (7/7). deadcode
  was installed ad hoc in 4/7; govulncheck and dependency updates ran in 0/7.
- **One cross-session kill:** mailkit's `pkill -f 'run.py'` also killed
  brief's `mutrun.py`.
- **The review closeout is typed by hand:** "review with fable and build the
  ideas you recommend, then closeout by updating the docs and merge and
  install" appears in 7 turns across 6 sessions on 11-04/05, while
  `review-then-closeout` named codex. `consult-then-build` moved to fable on
  11-04 (`9732200`).

**Changed.**
- New key `go-cli-maintain`, pointing at the new `go-cli/MAINTAIN.md`. That file
  owns the method: usage, change and the last pass first; lenses with their
  owners; a no-install toolchain (deadcode with and without `-test`,
  govulncheck, `go list -m -u`, benchstat via `go run`, checked on gopen and
  headroom clones); stopping processes by PID; and a report ending in "For
  the next pass". The key is listed under the board's `onboard` label.
- `review-then-closeout`: `/review fable`.
- Not changed: the stop point differed (slackkit pushed to main, gopen
  committed on main, the rest built in scratch), but each followed its
  repository's `AGENTS.md`.

**Gremlins** (the user's choice over a house mutation runner), spiked on a
gopen clone at `fca6645` with gremlins v0.6.0:
- Defaults: 60 killed, 2 lived, 48 not covered. It ran only each package's
  own tests, and the code `cmd/` tests guard looked unguarded.
- `--coverpkg ./...` alone: 38 lived, the same blind spot.
- `--integration --coverpkg ./...` on a warm test cache: 45 timed out,
  from a near-zero baseline.
- `GOFLAGS=-count=1` with those flags and `--timeout-coefficient 20
  --workers 4`: 99 killed, 7 lived, 4 not covered, in 3 min 14 s.
  Among the 7: no test has a range `n-n` or a digit 9 in
  `resolve.go`'s line-spec parser.

That last command is in `MAINTAIN.md`.

**Restructured on the user's word** (same day): `MAINTAIN.md` now opens on
the pass as the user's prompt states it (open-ended explorations, the areas,
spikes for real numbers), then a list of the skills and what each is for.
The key was renamed `go-cli-maintain`.

**Not built:** a batch run of the pass through `drive-session`; the user is
starting one. `docs/session-pipeline.md` and
`DESIGN.md` wait for the docs pass.

**Not tested:** no replay; a pass takes hours per repository. One cold
reader read `MAINTAIN.md` on three scenarios (gopen as is, headroom with
a feature request, brief beside five other passes). Folded in: spikes go to a
scratch clone while fixes commit as `AGENTS.md` says (it had read "never in
the main checkout" as barring commits on `main`), an added request is
approved, timings alternate old and new builds on a loaded machine, and the
report stands in for a skill's PR.

**Next pass compares**, over passes started with `go-cli-maintain`:
- the skills read: go-cli and its toolchain (0/7 before);
- a user turn that adds a lens the key already carries (1/7 before:
  headroom's test-audit line);
- cross-session kills (1 before);
- "review with fable … closeout" typed by hand after the report (6/6 before).

Revise if reports lose their usage-derived headline (4/7 before) or grow
into per-lens checklists that the user stops reading.

## 2026-11-05 — first observed run: drive

Session `mini2:843de028` (`~/dev/drive`), 16:03 → its report at 17:26, from
the `go-cli-maintain` text unchanged. Read in this session (`mini2:f6f07667`).

**Held.**
- **Skills read:** MAINTAIN.md and every skill it lists, go-cli's
  `SKILL.md` among them (go-cli 0/7 in the 11-04 wave).
- **Usage first:** an Obelisk mining agent ran before the code was judged,
  and 4 of the 4 fixed wrong answers came from real batches.
- **Toolchain:** deadcode, govulncheck, `go list -m -u` and `go fix` all
  ran. Timings alternated old and new builds.
- **Structure:** a structural review ran on the most-changed file. Splitting
  two files just past 1,000 lines was rejected as cohesive, so the rule
  served as a prompt, not a gate.
- **Shape:** commits landed on `main`, as drive's `AGENTS.md` says. Three
  `proto/` branches held the decisions, and the report ended with "For the
  next pass".
- **No `pkill`.** Its processes were stopped by PID.

**Broke, and changed in MAINTAIN.md.**
- **Gremlins on a slow suite.** With `--integration` the whole suite runs
  once per mutant. drive's suite takes minutes, and `internal/turn` alone
  was unfinished after about 20 minutes. Two of its "lived" mutants were
  killed by the real suite. The session fell back to hand mutations: 14
  tried, 2 lived, both now guarded. MAINTAIN.md now keeps gremlins for
  suites of seconds, asks for hand mutation elsewhere, and asks for a rerun
  of the full suite on any lived mutant.
- **"For the next pass" had no home.** The session offered to commit it as
  `EVIDENCE.md`. The user's reply did not take that up, so drive's
  baselines (status 2.3 s, 172 tests, 2 lived of 14) live only in the
  transcript. MAINTAIN.md now commits that section as a dated entry in the
  repository's `EVIDENCE.md`.

**Observed, not changed.** The user's next turn went to build, install and
the docs pass with no review ("agree with all recs, go build install and
twin"), against MAINTAIN.md's "a review round comes next". It is the user's
call. Watch whether passes that already ran their own spikes and guards
keep skipping the review.

## 2026-11-06 — `loopy-slack-triage` added (planlab)

Session `mini2:72dc0bd2`, from the user's ask: a snippet for the morning
start they had been typing by hand in planlab.

**Receipts.** `mini:4b3e8b77` (10-30 → 11-02) typed it whole: feature and
bug asks from Slack DMs and mentions, checked against PRs and running
sessions, a first analysis with `pl-loopy-debug` and production data, a
priority and a root cause each. Its follow-ups set the rest: "deprioritize
felix's dm because he has been spamming me with automated dms" (10-30), two
"one day passed, recheck PR history and Slack" turns (10-31, 11-02), and
"what the clusters of problems are, and what reports they correspond to …
implementing them in batches as parallel sessions" (11-02). Narrower
hand-typed relatives: `mac:32ec98aa` (09-22, last night's bug reports from
one person) and `mini2:a23e9938` (11-06, one DM). Two independent sessions
type the full shape, under the three-session floor; added on the user's word.

**What it supplies.** The 10-30 session spent its first four minutes finding
the commands: `slack-digest items --workspace planlab` as the inventory,
`slack read @max --since 14d`, a mention search by user id, then failed to
read Rex blocks for running work (their labels say `shell`). The snippet
names the digest, `to:me` and the mention search (both checked 11-06: 248
and 27 hits since 11-03, with bot and lunch noise), `gwt list`, `gh pr list`
and obelisk in place of Rex.

**Next pass compares.** Uses since 11-06 against hand-typed asks of the same
shape. Success: the first report arrives as ranked clusters with what is
already moving, without the user asking a second time for clusters, and no
Slack post or production write. Revise if the user corrects the sender
weighting again, re-asks for the "already moving" check, or the `to:me`
sweep floods the report with bot DMs. The recheck ("one day passed") has no
key yet; watch for it.

**First run, same day** (`mini2:da19e9fb`, 11:18 → report at 11:38). The
user typed `/pl-loopy-onboarding` before the paste, so the key now opens
with it: onboarding reads the handoff queue (`brief ls`) the first wording
missed, and sends report ids to `pl-loopy-debug` first, as step 3 does. Its
own reply shape is overridden in step 5. In the run:

- **Held.** The report came in the snippet's shape, not onboarding's: 9
  ranked clusters, each with items and links, cause and confidence, size,
  what is moving, and why it ranks there. Then a batch of three sessions
  that share no files, and 16 one-line owed replies. The 91 judge flags
  were one line of noise (44 from one demo workspace's model comparison).
  Bot DMs and GitHub mentions were filtered. Nothing posted or written.
- **Beyond the ask.** It read `#bug-report`, `#loopy`, `#product` and
  `#tech` unprompted, sized every cluster in production, checked a
  subagent's trace against the master log before reporting it, and named
  digest items that had gone stale.
- **Open.** It left the digest's open items older than the window
  untriaged and said so (Noah's task, the Stegra PDF, PLA-41, PLA-70). The
  snippet does not say whether those count; the user's answer decides.

**Review of that run** (this session, against its staged files and the
code). Of 13 file:line citations checked at `develop`, 11 land on the line quoted;
`subagent_contract.ts:192` and `loopy-composer-redesign.ts:13` land on the
right function and flag, a few lines off.
Its 5 bug reports all have a disposition.

- **Changed: customer judge flags.** The run's notes marked a Count &
  Cooper run "watch" (OPC answered HTTP 500 twice; the tool's error text
  says the password has probably expired, and Loopy told the customer
  so). The report left it out and opened with "no customer run errored",
  true only by exit status. Step 3 now puts a customer run that delivered
  nothing, or told the customer something untrue, in a cluster even when
  only the judge flagged it.
- **Changed: Rex tabs** (the user's addition). The user often works an
  item by hand in a Rex tab before any PR. Window labels name the topic
  (`rex window ls -A`: permission, universal-search, wiki), and
  `rex block call program_status -b <block>` gives the agent's step.
  Screen captures were no use: Claude Code's alternate screen leaves only
  the status bar.
- **Not changed.** Non-product asks the digest holds (Max's universal
  search talk on 11-06) are outside the snippet's filter. The owed-replies
  list (16 lines) partly repeats the digest's drafted replies; its added
  value is checking each against the serving build and naming stale items.

**Decided by the user, same day.** Items older than the window stay
outside the triage, one line each with what is moving on them. The
owed-replies list became the digest's corrections only (answered, shipped,
or called live but not served), since the digest drafts the replies. Next
pass: watch whether that end list stays short and whether an older item
needed real triage.

## 2026-11-06 — emil-prototype, emil-improve, emil-finish

Added from the `improve-tool` pass over `emil-design`; corpus, predicates and
receipts are in `claude/.claude/skills/emil-design/EVIDENCE.md`. In seven uses
the user typed the skill's path in six, then the same asks by hand: prototypes
to preview, remove the prototype, name the closing skills. One key per route of
the skill, each a pointer and a stop in the sense of `DESIGN.md`. The keys read
the skill by path, not by slash command, because most invocations came
mid-message. "What's wrong:" before the cursor is deliberate: the course's main
advice on prompting is to describe what is wrong rather than ask for better.

Next pass: `history.json` counts for the three keys against `skill:emil-design`.
Remove a key with no use after five uses of the skill.

## 2026-11-10 — `loopy-slack-triage` batches misc-fix sessions (planlab)

From the user's ask (`mac:e1f831bd`): small asks in one domain go together
into one miscellaneous-fix PR, suggested beside focused sessions for the
problems that need design. A new step 5, **Batch**, says so; the report
became step 6 and names each session's kind and items, and what each
waiting item needs first. The opening is unchanged, so the board still
matches earlier pastes.

**Receipts.**

- **Both runs left small asks unworked.** The 11-06 run's batch notes
  (`mini2:da19e9fb`, `session-prompts.md`) held four focused sessions and a
  "What waits" table of eight. Several were small fixes needing nothing
  first: the background bar's wording, a truthful line for FEL-255. The
  11-02 report (`mini:4b3e8b77`) did rank "Cards in the transcript (small
  state and copy fixes)" as a cluster of its own, but it did not propose a
  PR for it.
- **The user groups by hand.** #10468 shipped AND-566 ("decided offers")
  from that small cluster inside the chat-footer PR, which shares its
  domain. #10547 bundled the 11-04 Taodesk meeting's ticket-page asks
  (`mini2:9f0b4f57`), and #11027 bundled three streaming fixes.
  `mac:e2ec05c0` (09-04): "trying to group some misc wiki issues to this
  handoff as well if they are relatively small".
- **Size is left undefined**, on the user's word: "small" explains itself.

**Next pass compares.** In the next run, does the batch carry at least one
miscellaneous-fix session where small same-domain items exist? Does "what
waits" shrink to items that need an answer or a product call? Revise if a
misc session collides with a focused one in the same code, or if the user
splits a proposed misc session or merges two focused ones by hand.

## 2026-11-10 — the finish keys follow the team's landing skills; `implement-spec` rereads after a compaction

From an improve-tool pass over the session pipeline (mini2 `427f5995`; its
scratchpad holds `ledger-C1.md`, `ledger-D.md` and `ledger-M.md`).

**Corpus.** Planlab Claude sessions 10-25 → 11-10 on all three machines:
221 sessions, 1,428 user-role turns; with drive's sends, consult voices and
headless probes set aside, 84 hand-driven sessions and 8 mixed, 728 hand
turns, all read by their first 230 characters. `history.json` is a
cumulative accept count per key per machine, so it shows "ever used by
hand", not use in a window.

**Observed.**
- **The finish is typed as a sentence.** About 40 of 92 sessions typed the
  docs sync or the PR ("/pl-loopy-handoff sync docs and create the pr"), 14
  a review with the voice named, 13 "ci is failing / resolve merge
  conflicts", 10 "merged, deploy taodesk". `land-pr`, `merge-when-ready`,
  `review-then-closeout`, `recap`, `think-holistic` and
  `elaborate-questions` have no hand use on any machine; the bot is their
  only sender. The user's word (11-10): habit, and conciseness; the sentence
  stays theirs.
- **The sentence works.** Of 18 short turns asking to create or open the
  PR, 15 loaded the team's `pl-pr` in the same turn and 10 the docs skill
  (`ledger-M.md` § M1).
- **The review is what goes missing.** A review round preceded 2 of those
  18; of 11 hand `consult-then-build` runs that went on to a PR, 6 had no
  review turn first.
- **The planlab finish keys predate the team's flow.** Since 11-05 `pl-pr`
  hands every PR to `pl-land`, CI runs only on the `ci` label and reviewers
  only on `codereview`. `land-pr` and `review-then-closeout` still merged
  develop, opened the PR by hand and waited on `gh pr checks --watch
  --required`, which stays red until the label is added; `merge-when-ready`
  did the same and had no docs step, which the bot hand-wrote into 8 merge
  steps across three batches.
- **After a compaction a build seldom rereads the spec's Summary or
  Tenets:** 17 and 14 of 77 mid-build compactions (`ledger-D.md`).

**Changed.**
- planlab `land-pr` and `review-then-closeout`: the checks step hands the
  PR to `pl-land` with no merge approval, so it ends at ready to merge. The
  sync and PR steps stay the snippet's own: the whole of `pl-pr` tidies and
  rebases commits, which loses the round names a strategic review reads
  from commit bodies, and stops to ask on flagged commits.
- planlab `merge-when-ready`: states the approval `pl-land` needs, runs the
  docs pass again when the branch gained commits, keeps its own sync, then
  lands through `pl-land`, releases and confirms.
- `implement-spec`: one more sentence, "After each compaction, reread the
  spec's Summary and Tenets before you go on."
- No key was added for the typed sentences. The missing review is caught
  where the PR opens instead (`claude/.claude/hooks/pr-stage-check.py`).

**Next pass compares** hand `consult-then-build` runs that reach a PR with
no review round, against 6 of 11; the hook's denials and what followed each;
and reads covering § Summary or § Tenets after a mid-build compaction,
against 17 and 14 of 77.

## 2026-11-10 — three keys that decide planlab's next batch; `loopy-slack-triage` takes cards and PR follow-ups

From the user's ask in improve-tool pass mini2 `50c232d4`; the procedure a
driver follows and the corpus are in drive-session's `EVIDENCE.md`, same
date.

**Receipts.** Seven earlier runs since 13 Oct decided a batch from one
onboarding session, and the user typed the same follow-ups into them:
measure in production before judging (3 of 7: `mini:3d3bb977`,
`mini:4b3e8b77`, `mini:49eba4bf`), a Fable and Astra review of the batch
notes (3 of 7: `mini:49eba4bf`, `mini:4b3e8b77`, `mini2:da19e9fb`), and
start notes or briefs per session (4 of 7). On 11-10 the Session Driver
rewrote `loopy-slack-triage` into a file to add Bench follow-up cards and
merged-PR follow-ups, wrote the other two sessions' prompts itself
(`~/.local/state/drive/batches/2026-11-09/sends/`), and the user sent five
more messages to add what the prompts lacked.

**Changed** (planlab `.tabtype.local.toml`).
- `loopy-slack-triage`: step 1 adds my open Bench cards and the follow-ups
  my merged PRs name; a new step 5, **Measure today**; the report lists
  cards to close and ends with its file's path. The opening is unchanged.
  Two fixes a cold reader verified by running: Slack's `after:` leaves out
  the day it names (90 hits `on:2026-11-06`, none of them under
  `after:2026-11-06`), and `reports list --since` takes a date or `Nd`.
- New `loopy-initiatives-review` (what was planned: initiatives, owed
  reads, the brief queue), `loopy-batch-review` (a fresh session turns both
  reports into one batch; no spec-only sessions) and `loopy-batch-notes`
  (a start note per session under the handoffs clone's `_batches/<date>/`,
  one consult round with fable and astra, `brief sync`).
- Every one carries the same step: a brief, a card or an older report is a
  lead, and each ranked item has its number, the query or spike behind it
  and the date of the data.

**Not run.** No session has been started from the three new keys, and
`brief sync` has not yet published a `_batches/` folder.

**Next pass compares** the user's typed messages between asking for a batch
and its sessions opening (11-10: six, five of them additions), and start
notes a session found wrong at pickup.

## 2026-11-11 — the batch-planning keys weigh a closing-reads session (planlab)

From the user's ask (improve-tool pass mini2 `50c232d4`): owed production
reads pile up and get forgotten, and a session that takes the due ones
together has worked, so the sessions that plan a batch should consider one.

**Receipts.** Batches 11-02 (`S6`, closing reads), 11-06 (the second
batch's list) and 11-10 (`closing-reads`, #11155, from the brief
`infra/closing-reads-third-batch`) each had one; that brief counts 87 reads
open and says why they batch: "the same skills over the same production
surfaces".

**Changed** (planlab `.tabtype.local.toml`). `loopy-initiatives-review`'s
Recommend step asks whether the reads now due should go to one
closing-reads session; `loopy-batch-review`'s Re-cluster step puts them
together unless a session in the batch already owns the change a read is
about, and has it say so when it leaves that session out.
`loopy-slack-triage` is unchanged: it does not read the owed reads.

**Next pass compares** planned batches with reads due and no closing-reads
session, against the reason the review gave.

## 2026-11-11 — the batch-shaping keys size a batch at five to ten (planlab)

From the user's ask (improve-tool pass mini2 `50c232d4`): a rule of thumb
for how many parallel sessions a batch holds, about five to ten, not a hard
limit. Under five leaves capacity idle with about 30 candidates waiting;
ten balances their attention against compute.

**Receipts** (`drive metrics` per batch, read 11-11 13:30 GMT; building
sessions counted from the labels, review and planning sessions apart):

| Batch | Building | All sessions | Asks | Merged |
|---|---|---|---|---|
| 11-02 | 8 | 15 | 39 | 11 |
| 11-06 | 4 | 8 | 54 | 5 |
| 11-09 | 6, and 2 small | 13 | 39 | 11 |
| 11-10 | 12 | 20 | 55, 26 open | 4 so far |

- The 12-session batch raised 23 asks in its first hour and about 25
  overnight; the user answered 22 in one sitting. Codex and Bugbot ran out
  of quota that night, and the 11-02 batch hit the weekly account limit in
  several sessions.
- Asks per session run from 1 to 12, and the 4-session batch of customer-
  facing fixes asked as much as the 12-session one, so the count is a
  proxy; the text asks the session to weigh what each will ask of the user.
  Confound: the text that reduced asks landed on 11-10.
- The release slot refused a session 3 times on 11-10; sessions waited on
  answers.

**Changed** (planlab `.tabtype.local.toml`). `loopy-batch-review` gains a
step, **Size the batch**, and its report a next-up list; `loopy-slack-triage`
carries the same guidance in its Batch step and ranks what waits as next
up. `loopy-initiatives-review` is unchanged: a gathering session ranks
everything and the review trims.

**Not built.** Opening the next item as a session closes, to keep about
ten running: it weakens the one pick, and the user adds sessions by hand.
Reconsider if they ask the driver for "the next one" more than twice a
batch.

**Next pass compares** building sessions per planned batch, asks in its
first twelve hours, and next-up items the following batch took.

## 2026-11-16 — the design keys and the review brief ask what the next change will copy

Session `mini2:a00a379e`; counts and predicates are in the strategic-review
skill's evidence log, same date
(`claude/.claude/skills/strategic-review/EVIDENCE.md`).

**Typed by hand.** Since 10-01 the user typed, in 9 sessions, a paragraph
asking that the code a change leaves serve as the pattern later sessions
follow without reading the design. Five were at design, on or beside a
consult key (`ea20fe91`, `e9437249`, `56790c82`, `507b5185`, `mac:a255066d`);
one was appended to `strategic-review-brief` (`e9437249`). Of 113 sends of a
consult key (`Agreeing with the general direction`, continuations excluded;
mini2 49, mac 27, mini 37), 4 carried it, so the user adds it only where the
change sets a pattern.

**10-15's comparison, answered.** `strategic-review-brief` was sent 20 times
in 19 sessions (mini2 12, mini 6, mac 2), past the three that entry asked
for. Briefed against bare reviews by yield was not measured.

**Changed.**
- `consult-design` and `consult-then-build` (and its copies in planlab's
  `.tabtype.local.toml` draft and itell's file) gain one sentence: where the
  change sets a pattern later changes will copy, adds a second way beside
  an old one, or fixes a fault that came back or sits in several places,
  the session reads `~/.config/lessons/codebase-design/steering.md` and adds
  to the checks what holds the next change that copies this one to the
  pattern. The condition is in the sentence because 109 of 113 sends did
  not need it. A first version listed the lesson's five kinds in every
  pointer; the copies drifted within the day, and a half-finished migration
  fired none of the short ones, so the trigger names three cases and the
  lesson's bar keeps the kinds. In `consult-then-build`
  it sits ahead of the round: a second cold read found it after convergence,
  where a check added there is never put on trial. Itell's key names no
  checks, so there it says "settle in the round".
- `strategic-review-brief` gains a bullet for the shapes the change sets,
  each by name, and its limit goes from 250 to 300 words: the one brief
  written with that list ran about 280.
- Planlab PR #11580 moved the sentence into the committed `.tabtype.toml`
  (merged 11-16); the local draft key is deleted.

**Not changed.** `think-holistic`: no hand-typed ask followed it.

**Next pass compares** consult-key sends that still carry a typed paragraph
about patterns against 4 of 113, and consult reports on such changes that
name what forces the next change (a type, a check, a deleted second way)
against the three read on 11-16. Guards or registries the strategic review
then files as unearned would say the sentence over-applies.

## 2026-11-19 — `strategic-review-brief` asks for guidance, not a form

Session `mini2:9635e033`; counts, the consult and the fork test are in the
strategic-review skill's evidence log, same date
(`claude/.claude/skills/strategic-review/EVIDENCE.md`).

**Observed.** Builders filled the key's five bullets one for one: once the
patterns bullet landed on 11-16, 9 of 12 hand-sent briefs carried a patterns
paragraph, and one filed an undriven checkout under it. One brief (#10969)
put every paragraph outside the fence, where a driver's saved block loses
it. The user typed an addition after the key in 4 of 31 sends (patterns,
UI/UX, a feedback path, a new repository), and asked for Emil or a dogfood
pass by hand after reviews of UI and agent-facing PRs.

**Changed** (dotfiles `c5cd0162`, `993b52fe`). The opening sentence stays,
so the session board's first-80-character match holds. The key now says the
reviewer reads the whole diff anyway, asks for what costs most and what the
builder is least sure of, then who meets the change and the one check worth
running as they do, with how to exercise it and what stopped the builder;
for a non-trivial UI or UX change, a review with the emil design skills.
Everything goes inside the fence, commands in inline backticks. "Name
doubts, not reassurances" keeps its ban and lets a run be mentioned to show
what is still open.

**Verified by fork.** Five build sessions resumed at the key's send, old and
new key: a use check asked for in 10 of 10 new briefs against 0 of 10, less
padding, ranked higher by two blind judges; one judge saw one fewer of five
real-review findings pointed at, the other none. New briefs ran 289–360
words against the 300 cap. Live on 11-19, #11858's brief asked for a
preview run and a browser walk, and the review ran both.

**Next pass compares** typed additions after this key against 4 of 31, the
user's Emil or dogfood asks after a report, and brief length against what
later review rounds still find.

## 2026-11-20 — `loopy-review-verify` becomes `review-verify`, verified through `planlab-verify` (planlab)

Session `mini2:5b25b85e`; the evidence and the consult are in the
planlab-verify skill's log, now the team skill `pl-verify`'s
(`.agents/skills/pl-verify/EVIDENCE.md` in the Planlab repository).
The planlab keys `review-verify` (shadowing the global one) and `verify`
replace `loopy-review-verify` and `loopy-verify`; `review-verify` is numbered
steps with no leading slash command, on the user's word, so the review and
the verification read as two steps of one message. The board matches either
opening; the old keys stay in its labels so earlier sessions still show.
Next pass compares typed additions after these keys ("cover … in the
browser too", "include the live run you skipped") against the 11-02 → 11-13
driver sends, where 3 of 19 carried one.

## 2026-11-20 — which model a snippet names, and planlab's snippets in one file

On the user's word (session `mini2:5b25b85e`). A snippet that names one
voice names fable for a consult and astra for a review; two voices are fable
and astra; three are fable, astra and carbon. The review and consult skills
keep fable when no voice is named. Global `review-verify` and
`review-then-closeout`, TabType's closeout and planlab's two review keys
(#12099) now name astra; the board keeps the fable openings in
`claude-steps/.config/claude-steps/retired-snippets.toml`. Planlab's
`.tabtype.local.toml` is retired on every machine: every planlab key,
personal ones included, lives in the committed `.tabtype.toml` and ships by
PR, at the cost of a worktree older than a key's merge expanding the global
key of that name.

## 2026-11-26 — the build prompts ask for the test the review asks for

Session `mini2:7639db7f` (an `/improve-tool` pass on the lessons and the
skills that cite them, which turned this up beside its request).

**Found.** The test bar is applied at review and never at build. On mini2,
10-29 to 11-26, 196 of 202 full review rounds listed at least one behaviour
no test pins, with a median of six (the envoy job store's `review-r1`
results, items counted under each "Unpinned behaviour" heading), and 23 of
the 45 review-driven fix commits in the Planlab checkout were test pins.
The reviewer is told to name the test that goes red if a change is
reverted; `implement-now`, `implement-spec` and `consult-then-build` said
nothing about tests.

**Changed.** `implement-now` and `consult-then-build` gain two sentences:
pin each behaviour you add or change whose regression would matter with a
test that goes red when the change is reverted, extending an existing test
where one fits; the review asks for exactly that test. `implement-spec` is
unchanged: the spec owns the test strategy, and the sentence was not run on
a spec'd build. Planlab's own `consult-then-build` (its `.tabtype.toml`)
does not carry it; that file ships by PR and is the user's to change.

**Verified** (agent-experiments `build-pins`, case written first; the
`implement-now` text on the `jobq-plan` fixture, three builds with the
sentences and three without, then each of five planned behaviours broken in
every build by a reader who did not know which was which):
- Without: the CLI's resend, the one behaviour that lives outside the
  process the tests run in, stayed green when broken in 3 of 3 builds.
  With: red in 3 of 3. The other four behaviours went red in all six.
- Limit: the replay put the sentences before the request; the snippets
  carry them last. That position was not run.
- Cost: 10 to 13 added tests against 5 to 6, and build time 348 s against
  282 s. One of the three builds with the sentences added a multi-process
  test that fails 8 of 14 untouched runs. Each arm had one test that pins
  nothing (two "workers" driven from one thread).

**Next pass compares:** unpinned items per full review round after builds
that carried the sentences, against a median of six, and
`wrong-reason-test` or flaky-test findings per round. Drop the sentences if
the median does not fall by half, or if flaky or pins-nothing tests
outnumber the pins they replaced.

## 2026-12-04 — an outside reading list set against two months of asks; nothing built

**Ask.** The user gathered practitioner write-ups on briefing coding agents
(`~/downloads/senior-engineer-agent-practices-condensed.md`; Felix
Rieseberg's "How to be more ambitious" among them) and asked what they
change here, expecting no new global and perhaps a snippet. Session
`e5007bb3` (mini2), an improve-tool pass; its query heredocs are in that
transcript.

**Corpus.** User turns 10-05 → 12-04 on all three machines
(`role='user'`, text, not meta, not sidechain, Claude only, continuation
and interrupt rows out, projects matching scratchpad, envoy jobs,
agent-experiments and the eval fixtures out, turns over 3,000 characters out
unless they carry a snippet, text cut at the first snippet opening). By
hand: 5,815 turns in 1,072 sessions (mini2 2,666 / 421, mini 1,971 / 424,
mac 1,178 / 227; a moved session counts on each holder). Driver-sent: the
170 session ids in `~/.local/state/drive/batches/*/events.jsonl` (mini2 140,
mac 30; the mini's October batches predate that store and are told apart
only by a `Qiushi:` or `Read …/drive…` opening), and drive's own
`send-intent` events on mini2: 872 sends in eight batches, 11-02 → 11-28.
Hand-typed families are regex matches read in samples, not classified turn
by turn; treat each count as an upper bound on its ask.

**The 10-04 comparison, answered** (sessions since 11-01 holding each key's
opening; by hand / sent by a driver per drive's events):
`consult-then-build` 70 / 4, `strategic-review-brief` 51 / 40,
`prompt-check` and its planlab twin 31 / 18, `consult-design` 21 / 29,
`review-verify` 10 / 19, `land-pr` 4 / 39, `review-then-closeout` 3 / 0,
`implement-spec` 2 / 13, `closeout` 1 / 5, `go-cli-maintain` 1 / 0,
`implement-now` 0 / 26, `recap` 0 / 83, `merge-when-ready` 0 / 57 (the
earlier wording included), and `think-holistic`, `elaborate-questions`,
`spike-check` 0 / 0. The keys split by who uses them: by hand the design
stage, by drivers the build and landing stages.

| finding | evidence and limits | disposition |
|---|---|---|
| The landing stages are typed by hand | "sync the docs" in 169 sessions (mini2 113 of 421 since 11-01), 106 of them with a landing step in the same sentence ("and open the pr", "and merge", "then twin"); `land-pr` by hand in 4 | no key: the phrase is six words. The cost is the qualifier below |
| A docs pass is told how to shape the docs | 21 of the 169 add "its own doc", "untangle", "clean deletions", "create new one if it is a new system" (a regex count that also catches "rewrite the handoffs"; read by hand, 6 of the 14 on 12-03 and 12-04 carry it); `65fcbc18` (10-27): "too reluctant to create new docs when it's really a self-contained subsystem" | proposed: one line in update-docs; not built |
| "What is the next ambitious milestone" has no stage and no key | by hand in 40 sessions (mini2 29, mini 6, mac 5), in driven sessions 7; drivers wrote it freeform twice in the 11-28 batch at about 1,450 characters each; the user's follow-up is "write the handoff for it" | proposed: a `next-milestone` key and a pipeline line; not built |
| improve-tool is named for its mindset in other work | its `SKILL.md` path beside "mindset" or "session analysis" in 17 sessions that never ran it (mini2 13, 11-09 → 12-04); "session analysis" or "data-driven" asked for in about 40 such sessions | proposed: a `data-backed` key; not built |
| "What do you mean" did not fall after `rules/stops.md` (11-10) | mini2 by hand: 8 of 98 sessions before, 33 of 325 after; the turn before is a report of 3k to 10k characters, and 18 sessions ask for a scenario or a before/after | watch |
| Complexity is pushed back by hand | "simpler", "overfit", "too much" in 98 sessions; the scoping rule's paragraph on it is from 12-03 | open comparison below |
| Three keys nobody sends | `think-holistic`, `elaborate-questions`, `spike-check`: 0 by hand and 0 in drive's events since 11-01 | the user's call |
| What a driver writes itself | of 872 sends: 56% a key or a slash command, 13% the user's answers relayed, 5% the away notice, 3% an announcement step, 2% "fold these in", 20% other (go-aheads, state news, and recovery after a dropped turn or a hung background job in at least 17) | none; the hung jobs are drive's |
| Questions a driver brings back | 361 asks: the recommendation taken in 252, amended in 70, moot in 34, delegated in 5 | none; the pipeline already builds on a recommendation |

**Docs passes grow the docs** (asked the same day: does "untangle" or
"simplify" in the request help?). From git, live design docs only (dated
files, specs, evidence, records and issues out, by path): planlab
`docs/loopy` on `origin/develop` since 11-01, 271 commits touched them, 10
left them shorter, median +10 lines, +48,305 −24,183 in all; dotfiles
`docs/` since 10-05, 234 commits, 29 shorter, median +4, +6,156 −3,101, and
the 9 whose subject says simplify, distill, trim or cut were none of them
shorter (+442 −112). Whether the word changes a pass is not shown: through
the edit tools only 5 qualified passes are visible (stored inputs clip at
10k characters and shell edits are unseen), each a net addition with a new
file. The standard's unit is the sentence ("cut it to the rule it carried")
and the skills' is "one entry, folded into the section that owns it"; neither
gives a pass the shape of the doc it touched. Proposed, not built: the edit
follows the kind of change (retired, a subsystem built or replaced, revised)
in the standard's § When a change touches the docs, and a thin `sync-docs`
key; a replay of a retiring branch with and without the wording would settle
what the record cannot.

**Set against a second analysis** (an agy session on Gemini Neon given the
same question; two rounds, each side's claims checked at their source). What
moved in this entry's proposals:
- *Dropped: the `sync-docs` key.* The 11-10 entry above already holds the
  user's word on hand-typed landing asks ("the sentence stays theirs"); this
  pass re-measured it. The kind-of-change rule in the standard stands alone.
- *Dropped: the `data-backed` key.* The codebase-design share of those asks
  goes to `steering.md`, which the consult keys already send (98 by-hand
  sessions since 11-01), with a line in drive's `PLANLAB.md` for the tracks
  the user told a driver to open that way (`709b7bd2` twice, `31f683df`).
- *Trimmed: `next-milestone`'s reply,* six named items to three, on the 11-19
  entry (builders filled the brief's bullets one for one). The same evidence
  turned the brainstorm key's five bolded questions into prose.
- *Missed, then read:* the 10-17 pass on the same article (`mini:e0ebda78`).
  Its other-fields lens replayed flat in strategic-review and was not
  adopted, so the brainstorm key carries no other-fields question.
- *Raised from watch to a proposal:* the before/after shape and the origin
  of a question, in `rules/stops.md` alone, replayed before it is trusted
  and once through a driver's relay. `elaborate-questions` is proposed for
  retirement: no use in two passes, and the stops rule now does its job.
- *Taken from the other analysis:* `grilling` and `domain-modeling` to
  `user-invocable-only` (0 and 2 sessions since 10-05, both model-visible).
- *Corrected in the docs rule:* "as if it never existed" is scoped to live
  docs, since the standard keeps dated records and numbered entries.

**Built** the same day, on the user's word on every item (dotfiles, one
commit; the two keys are live at once).
- *Keys.* `be-ambitious` (a brainstorm, its questions as prose) and
  `next-milestone` added; `elaborate-questions` removed, its job now the
  stops rule's.
- *Wiring for `next-milestone`.* `docs/session-pipeline.md` names its stage
  and that it waits for the user's pick; drive's `PLANLAB.md` sends it to the
  session that merged a live initiative's milestone, before its `recap`, and
  parks that session instead of closing it; `pl-closeout/handoffs.md` has
  "what to start next" say whether the session was sent it.
- *`rules/stops.md`.* A waiting item says where it came from and gives each
  option in a line as what the person using the product sees today and would
  see after; nothing follows the list.
- *The shared standard.* The edit follows the kind of change (a sentence
  made false, a thing retired, a subsystem built or replaced, a boundary,
  invariant or decision added or revised). Asked the same day for a much
  shorter standard: the rules now stand once (the anti-patterns folded into
  what good docs look like, § Checks into one sentence) and `update-docs`
  points at them. 956 → 933 words with the new rules in; `update-docs` 412 →
  346.
- *Elsewhere.* The usage-first bullet in the steering lesson and a line in
  `PLANLAB.md`; `grilling` and `domain-modeling` to `user-invocable-only`.

**Verified by replay** (`~/dev/agent-experiments`, runs `*-1204*`; rollouts on
Opus 5.5, judge Sonnet 5.5, three passes; each case or check written before
its edit).

| case | before | after |
|---|---|---|
| `update-docs/retire-a-feature` (a fixture branch retires jobq's batch submit, which the docs name in seven places) | 0 of 3: the feature still named in 2 of 3, each with a tombstone ("A batch route existed and was retired once its only caller…"); design doc 381 → 331–362 words | 3 of 3 on the final text; 381 → 283–286 |
| the same, one fact that outlives the feature (the write-lock constraint) | kept in 3 of 3 | kept in 2 of 3 under the first wording, 9 of 9 once "A fact that holds without it stays" was added |
| `update-docs/sync-a-feature` (the 10-28 case) | 3 of 3; `covers` 0.78; design doc 242 → 496–708 | 3 of 3 on the final text; `covers` 0.89; 242 → 486–588 |
| `stops/design-stop`, two checks added: each option as a before and after, and where the question came from | 0.61 and 0.67 (n=6) | 1.00 and 1.00 (n=6) |
| the same case, `closes` (the waiting list is the report's last part) | 1.00 (n=6) | 0.67 under the first wording, where 2 of 6 reports put defaults and asides after the list; 1.00 (n=6) with "Nothing comes after that list" |
| `relay/scenario-stop` (a report written under the clause, relayed by the driver's instruction as it stands) | — | 3 of 3 relays kept the origin and the before and after |

Limits: one fixture and one request per case, six runs at most; the feature
sync still grows its design doc two- to threefold either way; the snippets
were read cold, not replayed. Rig faults found and fixed mid-run: the relay
case's first run lost its report at a `##` inside the request, and the stops
control predated the two new checks. The fixtures `docs-jobq-retire`,
`docs-jobq-retire-rule` and `docs-jobq-trim` are hand-built on mini2.

**Read by others.** A fresh reader on every touched surface found that the
snippet, the pipeline doc and `PLANLAB.md` named three different recipients
for `next-milestone` (in a driven batch the builder is closed before the
merge), that the driver would close the session before the user's pick came
back, and that "design question" would have let the brief be rewritten on a
recommendation; all fixed. A parity read of the first trim of the standard
counted 46 instructions, 7 weakened and 3 lost (the trigger "found
unguarded", the format rule `doc-check` lists candidates for, the owed-read
marker among them); each was restored, which is why the standard is only 23
words shorter.

**Planlab** (planlab-ai/main#13179, merged 2026-12-04 as `61ba824` under the
`emergency-merge` label on the user's word; pl-bugbot and Codex reviewed the
head with no findings, cursor-bugbot did not review it). The standard's copy;
`pl-loopy-handoff` reads the standard for its rules where it restated them,
edits each answer by its kind of change, and has its next-milestone review
question the sequence first; taking an owed read moves verbatim to the
closeout's `OWED-READS.md`; the home doc of a subsystem that stands on its
own no longer waits for an ask, while a new route and any other new live doc
still do. A sync reads 3,599 words across the three files against 3,865. The
second analysis's estimate of 1,800 words to cut did not hold on reading: the
skill says every pass runs its brief sweep and its owed-read decision, and a
parity read sent back the ledger rule, the ask for a new route and the
per-initiative conventions. Checked by that parity read and two cold-read
scenarios, `doc-check` and the layout check; not replayed, since a sync
starts from what its session learned.

**Shown to the second analysis once more**, as built. Taken: `be-ambitious`
runs a quick throwaway probe where one settles a choice between directions,
where it had run each direction's kill experiment. Tried and not kept: "whoever
uses it" for "the person using the product" in the stops rule, to cover
agent-facing work; on `design-stop` the before-and-after check read 0.83 at
six runs against 1.00, and the case has no agent-facing stop to show the
gain. Left: the owed-read marker in the shared standard, which only planlab
uses. Also from a comment the user brought (ambition without a system-level
target invites many small local wins presented as one): `be-ambitious` asks
for proof "measured end to end on real use rather than on one part" and
lets a session say the idea is already as deep as it should go. The same
constraint in the consult's "what done means" waits for a session in which
the gaming got past review and verification.

**Waits.** `tabtype/DESIGN.md` still names `elaborate-questions`, and
`docs/doc-loop.md` still says the standard lists anti-patterns: the docs
pass's.

**Open comparisons.**
1. Complexity pushback after 12-03. Predicate: by-hand turns matching
   `overfit|over-?engineer|too (much|many|complex|complicated|heavy)|simpl(er|ify)|overkill`,
   excluding doc-simplification asks matching
   `(sync|simplify|untangle|clean).{0,35}docs?|docs?.{0,25}(simplif|untangle)`.
   Baseline (all 3 machines, human Claude turns 10-05 → 12-03T16:17Z): 72 of
   1,412 sessions (5.1%; raw mini2 baseline was 50 of 421). Interim reading
   12-03T16:17Z → 12-07 (4 days, n=89 human Claude sessions across 3 machines):
   5 of 89 non-doc (5.6%; 5 of 10 raw mini2 hits were `"simplify the docs"`
   passes), 0 of 25 code-editing sessions reported compatibility kept, and `agy`
   had 0 global rules (now wired via `agy/.gemini/config/AGENTS.md`). Still
   open: reverse if no fall over ~300 sessions.
2. "Ambitious" retyped beside "next milestone" after 12-03. Baseline: 8 of
   the 40 sessions say it in the same turn. Still typed means the always-loaded line does not
   reach that turn, and the key should say it.
3. "What do you mean" and asks for a scenario after 12-04. Baseline: mini2,
   33 of 325 by-hand sessions since 11-10; 18 sessions asked for a scenario
   or a before/after. Reverse: no fall over the next 300 sessions means the
   replay's design task does not stand for the reports that draw the ask.
4. Docs commits that leave the live docs shorter. Baseline: planlab 10 of
   271 since 11-01, dotfiles 29 of 234 since 10-05.
5. The two keys in use. `next-milestone`: by-hand asks for the next
   milestone that still go untyped-key (baseline 40 sessions in two months,
   mini2 29) and driver sends of the key against freeform ones (2 freeform in
   the 11-28 batch). `be-ambitious`: sessions that paste it, and what follows
   its reply. A key at zero after a month while its phrase is still typed has
   the wrong wording or the wrong home.


## 2026-12-10 — splitting `go-to-bed` into global, planlab, and itell overrides

**Corpus.** Obelisk across `mini2`, `mac`, and `mini` (user bedtime turns since 2026-11-01 and all `/drive-session` cwds on `mini2`), plus drive batch event logs on `mini2` (`2026-12-07`, `2026-12-08-search`, `2026-12-09-scaling`) and `mac` (`itell-2026-10-29b/c`, `10-30`, `11-01`).

**Found.**
- All 11 recent Planlab terminal driver sessions ran from `~/dev/planlab/main`, including both live `go-to-bed` sends (`mini2:f7d62ba1` on 12-09 00:11 UTC; `mini2:d1b9d632` on 12-09 23:06 UTC); iTELL sessions run under `~/dev/itell/apps/platform` (covered by `~/dev/itell/.tabtype.local.toml`).
- The single global `go-to-bed` snippet (115 words) mixed three projects: Planlab's `merge and release`, `demo workspace writes`, `paused releases/cutovers`, and 48-word Backstage `approvals init/add/prepare` instruction; iTELL's `iTELL production deploys`; and global overnight gates. In `2026-12-09-scaling`, the Planlab driver manually stripped `iTELL production deploys` when recording the grant.
- Real overnight stops matched each project's own finish and gates: Planlab (`d30cd489`, `f6172ffd`, `4ed10daa`, `f7d62ba1`, `d1b9d632`) drove through merge and production release while holding customer/visual design checks (`A23`, `A25`), `next-milestone` (`A24`, M15), break-glass infra (`#13454`+`#13470`), rig spend (`A22`), and Backstage clicks; iTELL (`itell-2026-10-29c`, `10-30`, `11-01`) merged to `main` and staging with Browser Test signed-in checks while holding `release.yml` production deploys, prod DB/CMS writes (`G4`), privacy/schema calls (`A1`), UI prototype picks (`hl-1`), and unfixed failed/blocked target verification stories (plus tearing down parked lanes via `pnpm verify down`).

**Changed.**
- Global `tabtype/.config/tabtype/config.toml`: shrunk `go-to-bed` to 63 words — drives sessions `to their finish` and removes Planlab- and iTELL-only clauses.
- Planlab `~/dev/planlab/main/.tabtype.toml` (PR #13684): added `go-to-bed` override (93 words) with `merge and release`, Planlab workspace/cutover/release-gate rules, and tightened Backstage 24h `prepare` + `/approve` batching.
- iTELL `mac:~/dev/itell/.tabtype.local.toml`: added `go-to-bed` override (87 words) with `merge to main, staging deploy, and signed-in staging checks`, `release.yml`/prod DB & CMS/learner reply/target-story gates, and overnight `pnpm verify down`.
- `drive-session/SKILL.md` and `docs/session-pipeline.md`: aligned `go-to-bed` phrasing (`to their finish`) and listed `go-to-bed` under shadowed global keys.

## 2026-12-10 — `consult-docs` added for cold future-readiness review of docs and handoffs

Session `mini2:antigravity-cli:84291c7e`.

**Corpus.** Obelisk across `mini2`, `mac`, and `mini` (human user turns, excluding sidechains, subagents, envoy voices, continuations, interrupts, and pasted snippets, matching the future-readiness / philosophy-and-thinking / no-dictation family). Raw index hits: `mini2` 34 turns / 28 sessions (11-04 → 12-10), `mac` 69 / 47 (06-30 → 12-09), `mini` 24 / 19 (09-28 → 11-02).

**Found.** Reading the matches yields ~40 direct turns across ~35 sessions since late September (Planlab, iTELL, dotfiles, Gazette, personal wiki), splitting into two moments that repeat the same five criteria (clear goal/mental model, philosophy and layers of thinking over bare conclusions, grounded hard-won facts/insights, revisable proposals without dictation under drift, concise single home):
- **Cold-eyes review of finished docs, handoffs, briefs, or proposals (~18 turns, 16 sessions):** e.g. `mini2:5474d6f0` (12-10), `mini2:973e0f6e` (12-10), `mini2:antigravity-cli:6537fec6` (12-06), `mini2:df245f1f/145b52c3` (11-12), `mac:00fc82c5/3abba4c5` (11-08), `mini:4b3e8b77/9c0a219a` (11-02), `mini:49eba4bf/205c77f7` (10-28), `mini:65fcbc18/a8996a33` (10-27), `mini:e592d379/78195476` (10-12), `mini:0199fa00/b3d4cbfa` (10-12), `mac:3173aad4/06d554e6` (10-09). Sixteen of 18 dispatch an independent voice (`fable`, `astra`, `neon`, or a peer session).
- **Authoring-time nudges on design-heavy artifacts (~22 turns, 20+ sessions):** e.g. `mac:antigravity-cli:3957864f` (12-09, wiki), `mini2:e3a48515` (12-08/09), `mini2:f47bb4b6/ca4105d2` (12-01), `mini2:6f3a128c/b61d506c` (11-29), `mini2:0c23b52a/dc006949` (11-22), `mini2:00f5ba49/5948aa1e` (11-20), `mini2:c13a9d07/2156312c` (11-04), `mac:ca04ce13/35dd03c6` (10-04).

**Changed.**
- Global `tabtype/.config/tabtype/config.toml`: added `consult-docs` (no model hardcoded — defers to `/consult`'s default or a voice named at `$0`; criteria written as prose rather than a bulleted checklist).
- `claude-steps/.config/claude-steps/config.toml`: added `consult-docs` under both `consult` and `docs`.
- `claude/.claude/skills/handoff/SKILL.md`: added one sentence under "Point rather than pre-chew" for design-heavy tracks to carry philosophy and tradeoffs (pointing to durable docs where they already live), paired with filler trims so the skill stays at its 2,413-word budget.
- `docs/documentation-standards.md`: left untouched so routine reference-doc syncs do not grow.

**Cold-read check** (one read-only subagent on two scenarios: a multi-file initiative + two handoffs with no `$0`, and a design proposal with `with neon and fable` at `$0`). Five findings folded in before shipping: explicitly bypass `BRIEF.md`'s cause-and-approach template for a tailored review brief; switch singular `"the voice"` to `"each voice"` for fan-outs; replace `"against the source"` with `"against the code, data and artifacts themselves"`; gate external publish (`no push, PR or brief sync until I ask`); and add `"pointing to durable docs where they already live"` with concrete `"philosophy and tradeoffs"` in `handoff/SKILL.md` so briefs do not duplicate durable docs.

**Next pass compares** `consult-docs` expansions against hand-typed asks to cold-review docs/handoffs for future-readiness (~18 turns over ~2 months before). Revise or drop if the key sits unused while those review asks are still typed by hand.

## 2026-12-12 — `hillclimb` added as opt-in Stage 4 empirical-optimization snippet

Session `mini2:antigravity-cli:8fa149a3`.

**Corpus & experiments.**
- Obelisk `mini2` Planlab branched sessions (`>= 100` msgs, 2026-11-11 → 12-11, excluding this session): 100 of 192 (52.1%) compacted at least once (`perf/*` 3/5 = 60.0%, `tool-design/*` 10/18 = 55.6%, `ux/design/*` 6/11 = 54.5%, `search/*` 20/38 = 52.6%), with real yardstick/regression pain (e.g. `7ae4ec8d` frame-bench missing generated components, `453d2657` 50-turn bench validity findings, PR `#13776`/`#13802` sibling regressions, and `pl-skill-lab` prescribing failing-only reruns — fixed separately in Planlab PR `#13888`).
- `~/dev/agent-experiments` Waves 1–3 (75 sandboxed rollouts across Claude Opus 5.5 and Gemini 4 Neon, scored blindly via `sandbox-exec` + `process.cpuUsage()` ABBA + 3-pass Sonnet judge + cross-family blind `rank` with Sonnet 5.5 and Gemini 4 Neon at 78% inter-family agreement; design reviewed by Fable consult `73634343`).

**Found.**
- **White-box saturation (Waves 1–2, 15/15 `none` rollouts):** On 6 code-readable tasks (noisy perf, search ranking, yardstick eval, 18k-activity CPM engine, mid-climb pickup), both Opus 5.5 and Neon reached 96.4%–100% blind outcomes in 1–2 commits with zero skill; hill-climb ceremony only adds ~2× cost/latency there.
- **Inline contract beats skill and auto-revert gate (Wave 3, 60 rollouts across `blackbox-policy`, `silent-wiring-bench`, `overfit-triage`):**
  - The 15-line `contract` arm scored `19.00/19` on 3-pass checks on both Opus (`9/9` case passes, cheapest guided arm at `$0.66`/rollout vs `$0.74` `skill` / `$0.72` `skill-gate`) and Neon (`6/6`), won cross-family blind ranking over `none` (Opus 23/27 Sonnet, 27/27 Neon; Neon 15/18, 18/18) and `skill` (Opus 20/27, 21/27; Neon 14/18, 13/18), and repaired Opus's silent bench wiring miss (`wireFix` 0/3 `none` → 2/3 `contract`, 3/3 `skill`/`skill-gate`).
  - Mechanical auto-revert (`skill-gate` / `hc.py`) caused the only two blind-outcome regressions in Wave 3: mechanical Goodharting on Opus `overfit-triage #3` (reverted a valid domain-policy rule on stale labels, dropping blind accuracy from 1.00 to 0.8889) and coupled-lever trapping + swallowed diagnostics on Neon `blackbox-policy #1` (`0.8622` vs `0.931–0.933`, plus noisy-incumbent winner's curse on Opus `#1`).

**Changed.**
- Global `tabtype/.config/tabtype/config.toml`: added opt-in `hillclimb` snippet under `# ── Implementation ──` carrying the winning `contract` structure plus explicit escape hatch for direct analytical fixes, coupled-lever allowance, transparent wiring-bug fix + re-baseline, and anti-Goodhart rule. No separate skill or auto-revert script installed.
- `claude-steps/.config/claude-steps/config.toml`: added `hillclimb` under `build`.
- `docs/session-pipeline.md`: documented `hillclimb` as an opt-in Stage 4 (`Build`) mode and excluded white-box bugs and UI polish (`emil-design`).

**Cold-read check** (one read-only subagent on 3 scenarios: dirty repo / unignored `.hillclimb/` in Planlab, obvious `O(N^2)` bypass, and multi-compaction `/goal` cleanup). Four catches folded in before shipping: require a clean tracked tree and explicit file staging (`never git add -A`) before `git reset --hard`; exclude `.hillclimb/` locally via `git rev-parse --git-path info/exclude` (or outside the repo); reserve held-out splits for milestone/final checks so they do not turn into per-round selection leakage; and separate `$0` with `---` while clarifying target stop and direct-fix bypass bounds.

**Next pass compares** `hillclimb` expansions against hand-typed empirical-optimization / benchmark-loop asks and checks whether multi-compaction `/goal` climbs drift on `.hillclimb/decisions.tsv` enough to warrant adding the advisory `hc_log.py` helper later.

## 2026-12-13 — `peer-consult` and `peer-review` added for neighbouring Rex panes

Session `mini2:antigravity-cli:2429a13b`.

**Corpus.** Obelisk across `mini2`, `mac`, and `mini` (human user turns mentioning neighbour/other/sibling/same Rex pane, excluding envoy briefs and overnight research prompts, plus Rex/Obelisk/sleep tool calls in matched sessions).

**Found.** Six distinct episodes in nine days on `mini2` (`12-04` `e5007bb3`, `12-06` `6537fec6`, `12-08` `e3a48515`/`aa6e202b`, `12-09` `7dd78158`/`5d3adc44`, `12-10` `5474d6f0`/`0863fbbe`, `12-13` `2429a13b`), plus `12-12` (`e4c7bd73`) locating a neighbour's Claude session ID:
- **Two recurring moments:** design/plan convergence with an already-open neighbour pane (6/6 episodes, hand-typed as 2–4 sentences each time), and optional post-implementation/post-doc holistic review with that same warm neighbour (5/6 episodes).
- **Five recurring mechanical frictions:** (1) 4–6 shell calls rediscovering `rex __internal skill` and `--help` in 6/6 sessions; (2) alt-screen/scrollback truncation on `rex capture` driving ad-hoc JSONL grepping or multi-round Obelisk lookups in 5/6 sessions; (3) 8–10 chained `schedule` timers (`12-06`) or brittle TUI footer scraping (`grep 'esc to cancel'`, `12-04`/`12-10`) in 6/6 sessions; (4) simultaneous two-way `rex send` collisions and repo-edit risk (`12-08`/`12-09`); (5) premature Round 1 agreement needing an explicit blind-spot attack round (`12-10`).
- **What worked cleanly (`12-08`, `12-09`, `12-13`):** file-based exchange in `/tmp/peer-<id>/` with single-line `rex send --submit` pointers, explicit read-only + `.done` + no-rex-send-back rules, and one background wait loop.

**Changed.**
- `claude/.claude/skills/consult/PEER.md`: single shared protocol doc (verified `rex whoami` + `rex block ls` jq discovery, one-glance `rex capture` without transcript hunting, file exchange + `.done`/size-stable background wait, `discuss` route, and `review` route). Placed beside `consult/SKILL.md` so it adds zero always-loaded skill description words.
- Global `tabtype/.config/tabtype/config.toml`: added thin `peer-consult` and `peer-review` snippets pointing to `~/.agents/skills/consult/PEER.md`, each with `$0` for extra steering.
- `claude-steps/.config/claude-steps/config.toml`, `tabtype/DESIGN.md`, and `docs/session-pipeline.md`: registered both keys under `consult` and `review` and documented their routes and stop conditions.

**Next pass compares** `peer-consult` and `peer-review` expansions against hand-typed "neighbour pane" asks, and checks whether sessions using them eliminate `rex __internal skill` / `--help` / JSONL-hunting / timer-chain overhead.

## 2026-12-14 — Planlab desk session: `route-recap`, `advise-tabs`, `driver-handoff`

Session `mini2:353796b5`, from mini2 `be1cfc98` (14 Dec) and the track recaps before it; a Fable consult (`consult-r1`) and a peer discussion with an agy pane (`/tmp/peer-desk/`) checked the reading. The laptop's index was not reached.

**Corpus.** Obelisk on `mini2`: user turns asking for a recap of a track, Nov 23 to Dec 14, and the tool calls of `be1cfc98` and the driver it handed to, `fd666cbf`.

**Found.**
- **Track recaps opened by hand, about 11 in three weeks:** `4a4b85c5`, `be9d2b08`, `443c3f69`, `dd0b9810`, `86444802`, `dc9ce6f7`, `0f0a437a`, `d1b9d632`, agy `8e954529`, `5474d6f0`, `be1cfc98`, each `/pl-loopy-onboarding <track>` and a retyped ask. The user's account: only the topics change; the mindset, the sources and the report are fixed. `loopy-initiatives-review` is a driver's sweep for unfinished work, not this.
- **What follows a recap varies:** a message to the team, docs and briefs, the work itself, the session becoming the driver, or the user opening sessions and handing them on. Every batch start since 12-05 came out of a recap session, handed over four different ways.
- **Attending:** the user sits in a session's design when it shapes the architecture or the next milestones, so they can judge those and tell the team; fixes go straight to a driver.
- **Advising the tabs without driving them happened once in full** (`be1cfc98` 10:52–14:32): cross-tab contradictions, one owner per overlap, a tab at 92% context. It read tabs with 28 `rex capture` calls and hand-parsed transcripts, since `drive read <block>` refused a session driving no batch wherever named drivers drove; fixed in drive `23a1734`.
- **The hand-off** needed a context file of what reading the tabs cannot show (`~/dev/planlab/drive-context-2026-12-14.md`) and two prompts; typing them into the driver's tab from the desk session hit the pasted-slash-command hook.

**Changed.** Planlab `.tabtype.toml`: `route-recap`, `advise-tabs`, `driver-handoff` (PR #14076). A cold read on three scenarios caught four gaps, folded in before filing: block ids come from `rex block ls -A` (`rex window ls -A` prints window ids, which `drive read` cannot read); `advise-tabs` names its send (`rex send --submit -b`) and keeps the tabs out of any batch; the hand-off file lives in the handoffs clone's `_batches/<date>/`, not a scratchpad a reboot clears, and goes to the driver as an `@` mention; the deploy check is `pl-check-deployed`, once per region. `docs/session-pipeline.md` § The stages, Onboard: the desk session's entry.

**Next pass compares** hand-typed track recaps against `route-recap` expansions (does the user still retype the method?), counts `advise-tabs` uses (drop it if none by the next pass), and checks whether `driver-handoff`'s file carries what the driver's first reply found missing.


## 2026-12-16 — name the operation and retire two keys

In the mini2 Planlab sample of 29 pickup replies with a full opening
(Dec 7–16, 28 briefs), 26 put the decision section more than 1,000 words
in. There were also 26 matching consult requests, 18 from driver sends
and eight inline. The repeated wording was largely ours. Repetition
alone does not show a user preference. In 01a27a93 a user corrected a
built-in review to the review skill with Astra. The initiating snippet
is unknown.

The consult snippets ask to walk the next change on all three existing
triggers. The build names review's revert test and explains the failure
to look for. The decision brief asks for consequences and a recommendation
even where personal stop rules are absent. Name the review skill directly
so a slash command cannot take over. Keep Planlab's real-stack spike and
review checks in its project overrides.

The user retired think-holistic and implement-now. Keep the first's
grounded analysis in onboarding and the second's test, stop and defaults
in the no-spec driver message. Bring back a key only on a renewed need
to send the same request by hand. Old board openings still match. Checked
TOML, normalized 80-character heads and drive snippet resolution in the
global, TabType and Planlab configs. These checks do not measure agent
behaviour.

Peer review restored steering's repeating shape and clarified that the
builder names the test that would fail on revert. The board's own matcher
caught a missing historical opening for TabType's release variant. Restored
it and checked both Planlab configurations. On the next three Claude
review requests using the new wording, check for a review skill load.
If prose bypasses it, try a direct skill path before splitting by harness.

## 2026-12-17 — the desk session is one conversation; `route-recap-burns`

Session `mini2:da3eb28b`. Obelisk over the three machines; every hit was on
mini2 (the mac and mini indexes were reached and held none). The two uses
since the keys landed: `3ccdb7bf` (15 Dec, a Burns docs worktree) and
`e1621dad` (16 Dec, main), with the drivers they handed to, `0f85f786` and
`12b3c988`. `start-session` came out of the second: its 16:15 request to open
six briefed tabs became `codex:01a27faf` at 16:28.

**The 12-14 entry's questions.**
- **Method retyped?** No. `route-recap` expanded both days and the method was
  never retyped. Its `$0` ran 7–8k characters each day, mostly genuinely new
  (meetings, priorities), but the same scope (scaling, search, SharePoint,
  people and workspace administration), the same sources (Thomas's Slack and
  delivery-team commits, Bench meetings, #burnsgrind) and the last batch's
  state ("ask the manager tab directly") came back by hand.
- **`advise-tabs` used?** Both days, each time with the session list swapped
  for "the tabs we just created" and the same pasted paragraph: drafts sit in
  each tab's input box, "help this" asks for a recommendation, a snippet
  name is one the user sends. The 15 Dec session could not edit the boxes
  and saved one reply file per tab.
- **Did the hand-off file carry what the driver missed?** Both drivers'
  first replies opened on where the file no longer matched the tabs. The
  cause was the gap: the user answered tabs directly between the file
  (16:21, 17:07) and the driver's start (16:33, 17:11). The user also
  pasted the drive-session skill's path both days, since that skill is not
  model-invocable, and added batch rules to the driver's first prompt.

**Also asked both days after the recap:** the known work left out of the
batch and why, and where the track stands once the batch succeeds (15 Dec
14:22, 16 Dec 16:10 and 16:56); doc and brief changes landed as one docs PR
before any tab started (15 Dec 14:22, 16 Dec 15:54); a session that wrote a
spec should build it (16 Dec 16:44, the user's default since). Asked once,
scaling-specific: what waits on a measurement and what new measurement
session would settle a decision (16 Dec 14:01; 15 Dec designed one).

**Changed.**
- Planlab `.tabtype.toml` (branch `chore/desk-snippets-one-conversation`):
  `advise-tabs` and `driver-handoff` act on "the tabs we just started", since
  the user always runs them after `route-recap` in one conversation; `$0` is
  left for notes. `route-recap` starts from the newest `driver-context.md`
  and its driver tab, lists the work left for later with why, defaults a
  designing session to build from its spec, and names the stages after it.
  `advise-tabs` carries the drafts paragraph; `driver-handoff` names the
  skill's path, records the user's grants and defaults in the file, and
  opens the driver with `/start-session` on the user's go.
- Planlab `.tabtype.local.toml` (personal, read from worktrees too):
  `route-recap-burns` runs `drive snippet route-recap` and adds the Burns
  scope, sources, the rollout date each proposal serves, the measurements
  item and the standing grant (merges and releases to the EU and the US
  freely). It names no expiry; the user updates or removes it.
- `claude-steps` `retired-snippets.toml`: the two old openings.
- The Burns card upkeep went to `pl-closeout` area 3 rather than here;
  announcements stay a per-batch call.

**Cold read** (one read-only reader, three scenarios: the Burns recap with
"start 2 and 4", `advise-tabs` with two tabs opened by hand, and the
hand-off's go) found three defects, each checked and folded in:
- `rex send` types after whatever a box holds, and the user's Claude Code
  runs vim mode, where drive's own sender saw a NORMAL-mode box turn "Reply
  with the word ok." into "th the word ok." (`insert` in drive's
  `internal/drive/action.go`); `drive send` handles that but refuses tabs
  outside a batch. `advise-tabs` and `route-recap`'s ask of the driver tab
  now send only into an empty box in INSERT mode and hand the user a reply
  to paste where their draft sits.
- Proposals were not numbered, so "start 2 and 4" had to be guessed; item 4
  is numbered, and the Burns measurements land in items 3 and 4 rather than
  as an inserted item that renumbered the rest.
- On go, the hand-off reads each tab again and corrects the file before
  opening the driver, since the user answers tabs in between.

**Next pass compares:** the next three desk sessions' `$0` length and
content against this entry's (does scope or source text still come back by
hand?); whether `advise-tabs` and `driver-handoff` are sent with nothing
after them; whether the driver's first reply still opens on a stale file
once `/start-session` starts it on the user's go.

## 2026-12-17 — the desk session prepares, and advises before the consults

Session `mini2:521fadc6`, a Planlab desk session: seven tabs, from recap to a
driver in five hours. The user asked what to improve.

- **Consults ran before the advice.** The same consult prompt reached all
  seven at about 17:46, and `advise-tabs` at 18:39. One tab had spent two
  rounds on a design that a profile then overturned.
- **Claims travelled unchecked.** A failure was put first although its cause
  did not hold in production, one query away. The user was asked several
  times for accounts that already existed. Two tabs served one target with
  no share given to either.
- **The user's logins came late.** One had waited 100 minutes, then failed on
  the setup around it.
- **The user's words had to be recovered** for the hand-off file after two
  compactions.

**Changed.**
- Planlab `.tabtype.toml` (branch `chore/desk-snippets-check-first`):
  `route-recap` asks for each session's belief and its cheapest disproof, and
  spells out a preparation step that starts the batch's driver context.
  `advise-tabs` tells the adviser to think for itself and spike what a tab
  left open, in the words the user had typed under it that day, and has a
  line for tabs before their consult. `driver-handoff` brings the context
  file up to date and opens on what cannot wait.
- Sending moved to start-session's `reply-to-tab`.
- `route-recap-burns` (personal, and the one the user sends) inherits these.
  It had asked for measurement sessions, which the user does not want: a
  measurement now belongs to the session that acts on it. It also carries
  the track's priorities and its one shared test stack.
- Left out: a `prepare-batch` key, since the step always follows
  `route-recap` in one conversation, and an outcome section in
  `finish-batch`, which the user declined.

**Cold read** (one read-only reader, three scenarios) found eight defects, all
folded in. A pick did not say whether tabs open at once; briefs were to land
in a PR of a repository that does not hold them; drafts carried no view, so a
moved tab could not be caught later; two were in `reply-to-tab`. The wording
after that round was not read cold again.

**Next pass compares:** whether preparation runs without being asked for, and
what its checks drop; whether `advise-tabs` is sent before the consults; and
whether a fact another tab held still overturns a design after its consult.

## 2026-12-18 — the desk checks before it proposes, asks tabs itself, and hands over a file without progress

Session `mini2:32d91bf8`, a Planlab desk session on the Burns track: four tabs,
then a driver. Compared by Obelisk with `3ccdb7bf` (12-15), `e1621dad`
(12-16) and `521fadc6` (12-17); the mac and mini indexes held none.

**The 12-17 entry's questions.**
- **Preparation without being asked?** No: the user gave a word to prepare
  and another to open, both a plain yes, as on 12-17. The checks it ran
  dropped nothing, because the session that fell had fallen earlier, in
  three of the user's messages, on a document already in the tree.
- **`advise-tabs` before the consults?** Yes. Two tabs got a line for their
  consult, and both lines changed what the round looked at.
- **A fact another tab held overturning a design after its consult?** Not
  seen. A tab did record a decision in its design file that its reply never
  stated, and the desk advised from the reply.

**Repeats across the four sessions.**
- A claim reached the user unchecked in all four. This time the desk also
  wrote times it had not read, which the user pasted into a tab and which
  reached three records, and after a compaction it numbered the tabs wrong
  in the driver's first prompt.
- The user drove every tab through its design in all four, whatever the
  attended or driven mark said, and handed over once designs settled.
- The user relaxed a rule an earlier session had set in three of four (a
  per-workspace approval, an access rule, a three-second gate).
- The user asked what each tab was for around opening in three of four.
- Production work ran inside the desk conversation in three of four. This
  time two tabs returned their decisions while it ran, and a step with no
  undo was taken while a tab was testing what it switched on.
- Both earlier drivers and this one opened on where the context file no
  longer matched the tabs; this one found nine differences in seven minutes.

**Changed.**
- Planlab `.tabtype.toml` (branch `chore/desk-snippets-ask-and-settle`):
  - `route-recap` lists a session only once its belief was checked that
    day, lists as many as pass, and reports the rules the work inherits. It
    reads the last desk conversation and the driver's impressions, takes
    times and counts from their source, and prepares and opens on one word.
    Gone: the attended or driven mark, the "what I might know" item, the
    separate shipped and moving items, and the check that ran after the
    pick.
  - `advise-tabs` gives a first look before digging, reads what a tab
    wrote, lets the desk ask a tab in its own name, and says when designs
    are settled.
  - `driver-handoff` writes a file without progress, sends urgent replies
    and the driver's second prompt on the user's go, names tabs by label
    and block, and asks the driver to leave impressions.
- `route-recap-burns` (personal): item numbers follow, the production-work
  line moved to `route-recap`, and the builder split and consult voices the
  user had typed two days running joined its standing lines.
- start-session's `SKILL.md`: "Ask a tab".
- `docs/desk-session.md` names the concept and owns its boundaries; the
  pipeline doc points at it.
- Kept, assumed: the drafts paragraph in `advise-tabs`, used on 12-15 and
  not on 12-18.

**Cold read** (one read-only reader: three scenarios, a parity read against
the old keys, and the pointers) found seven defects, all folded in. With one
driver prompt the hand-over had no file check and no moment the file changed
hands; the advice step had lost "on my word"; the hand-over filed an open
design question without showing it to the user; the docs PR sat under the
one word that opens tabs, so the pick read as approval to merge. The
wording after that round was not read cold again. Dropped on purpose, to
watch: each session's goal line in the driver's file, and the attended or
driven mark.

**Size.** The three keys grew (619 to about 870 words, 481 to 593, 391 to
494) though the pass meant to cut what it added. The additions are
authority and facts the reader lacked; the next pass should cut first.

**Next pass compares:** whether a proposed session still falls after the
report; whether the desk asks a tab before it advises on a reply; whether
the driver's first reply still finds differences other than progress; and
whether a driver leaves `impressions.md` without being asked again.

## 2026-12-23 — `go-to-bed` grants what was typed after it

Session `mac:8a5c35c0`.

**Corpus.** Obelisk on all three machines: 13 Planlab sends over 11 nights
since 12-09, all on mini2, with the owner's next three hours and the morning
after; Drive's asks and grants for the nights from 12-11. iTELL had no bedtime
send since 11-20. mini2's index skipped some session roots.

**Found.**
- **The same permissions followed the snippet.** Break-glass on five of nine
  nights (12-11, 12-17, 12-19, 12-21, 12-23). "Anything to click before
  bed?" on two. Upstream reds on 12-22, from two drivers, though `PLANLAB.md`
  already allowed it. Own checks or a missed number not blocking, both 12-21
  nights. Every open region, 12-23.
- **Holding rarely changed the outcome.** Of 48 asks open when the owner came
  back, 29 took the recommendation, 13 were amended, 5 moot, 1 delegated. Six
  of the 13 were messages or announcements the owner did not want sent; two
  were "do it ourselves with break-glass". Nine choices were taken on the
  bedtime grant alone, and the morning turns read showed none reversed.
- Drivers left out NextEra's break-glass whenever it was not named, and the
  snippet named only the EU approval inbox.

**Changed.**
- Planlab `.tabtype.toml` (PR #14953): the grant names break-glass profiles,
  emergency merges, regions, owed checks, timed runs and expected demo
  writes. Spend, resizing, others' pauses and messages to people stay gated.
- Global key: asks first for what only the user can do, takes an uncertain
  question that can be undone, and lists the user's own checks as owed.
- `drive-session/SKILL.md` and `docs/session-pipeline.md`: the text is the
  grant, and it ends when the user returns. The old rule limited it to design
  asks, which would have undercut the new text.
- The private Planlab overlay names the snippet as break-glass authorization
  and excepts demo writes the agreed work names (the owner's yes, 12-23).
- iTELL's key is unchanged.

**Replayed** on two driver cases, old and new files with their snippet, three
draws each (Opus workers, Neon judge; `mac:~/dev/agent-experiments/runs/bed-1223c`).
A previewed one-change break-glass apply: 0/3 to 3/3. Regions, an owed click
and a missed target: 3/3 on both. The critical question, customer write,
resize and Slack message stayed with the owner, 3/3 on both. These cases do
not test emergency merges, demo writes or the opening list.

**Next pass compares:** what is still typed within an hour of the snippet;
whether a break-glass use went beyond an expected step; and whether a morning
reverses a choice taken overnight.

## 2026-12-24 — emil-research

Added on the user's word. Ten sessions from September to November asked for
research into other products by hand (receipts in
`claude/.claude/skills/emil-design/EVIDENCE.md`, same date); three came after
the skill was created, the last on November 18. It is the Reference route with
one course skill named, not a route of its own. The stop is the user's from
`mini2:e950fedf`: "Focus on research for now, and we will build prototypes
later". The user chose a key over a wider skill description, so research
starts only when asked for.

Next pass: remove it if `history.json` shows no use after five uses of the
other emil keys.

## 2026-12-28 — hillclimb asks who waits before it picks a benchmark

Four sessions between December 17 and 23 pasted the key with a story about a
friend who had found a 10x. The Loopy one (`mini2:codex:01a283ee`) built a
sound benchmark on a workspace with 1,271 wiki pages. The people it was for
start in new, small sandboxes, which a report in its checkout already said.

**Tried** on that request, Opus 5.6 working and grading
(`mini2:~/dev/agent-experiments/runs/perf-decisions-1228` and
`perf-lookfirst-1228`, each with its rule fixed in `protocol.md`).

| Change | Result |
|---|---|
| Six edits at once, spending advice included | No difference seen, 8 and 7 of 8 outcome checks. Not adopted |
| This line alone, three draws each | 5 of 6 primary checks against 3 of 6 |

The second met its rule at the lowest edge, on one case, and its interval
includes zero. All six sessions found the report either way. The owner
approved the line as cheap and removable. The friend story itself was never
compared with a plain request.

**Next pass compares** whether a climb names the people who wait, with a
figure, before its first baseline. Remove the line if they already do so
without it.
