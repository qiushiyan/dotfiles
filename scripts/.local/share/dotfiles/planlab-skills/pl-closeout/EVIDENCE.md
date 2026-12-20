# pl-closeout — evidence log

The closeout after a Planlab merge: this skill, its check script, the
overlay that installs it, the hook `claude/.claude/hooks/closeout-owed.py`,
and the `merge-when-ready` and `closeout` keys in planlab's `.tabtype.toml`.
Loopy's production half is the team skill `pl-loopy-handoff-distill`, whose
history is planlab's `.agents/skills/pl-loopy-handoff/EVIDENCE.md`; the
entries before 2026-11-24 are there.

## Decisions that stand

- The merging session closes out, without being asked, and the closeout owns merged → serving: it releases what the merge needs, by the release rule `merge-when-ready` used to carry (11-24). 10 of 46 PRs a session merged itself got no closeout: 6 after the user's own merge ask, 4 after a driver's hand-written step, none through `merge-when-ready`, six of them docs PRs; their last messages deferred on "once it's live" (1), cited the user-only rule (2), asked permission (1), or said nothing (6). (Corrected 11-24 by review r1; the first entry read all 10 as freeform asks.)
- Personal by where it lives: the skill sits in dotfiles and the overlay links it into the operator's planlab sessions; the team skill keeps its name and stays manual-only (11-24). A rename would have stopped Steward's in-flight closing reads, which resolve the skill in each task's own worktree, as `skill-unusable`.
- Only what reaches a person waits: a reply to a reporter or a customer, a `#loopy` post recommending `@channel` or genuinely uncertain in value or audience, and a migration gate over customer data. Clear user-facing `#loopy` posts send automatically once live and measured; internal, refactor, shadow, sandbox-only and tooling changes get no `#loopy` post at all (11-24, updated 11-30). In `pl-closeout`'s first week (11-24 → 11-30), 8 of 17 `#loopy` posts were manually deleted—5 of 5 auto-sent internal posts and 3 of 5 driver-sent posts—vs 0 of 7 user-approved posts, alongside 16 explicit `"skip announcement"` turns in 10 days.
- A `#loopy` post tags the colleague the work came from (who reported the problem, asked for it in Slack or assigned the Bench card) and nobody else unless the user names them (12-20, the user's word: "tag no one" asked of drivers three times in two batches, and #14482's closeout had notified two people before its driver caught it; `drive-session/EVIDENCE.md`, 2026-12-20).
- The trigger and the typed fallback name the skill's file, so a session the overlay did not launch can still run it (11-24).
- With no region named, a closeout releases EU and US until 3 January 2027 and EU alone from the 4th; held US releases go out on the user's word, 09:00 to 12:00 UK time (12-14, the user's). The date is `US_HELD_FROM` in the check and § Which regions in `domains/app.md`.
- The check holds the one path → domain map; the skill names domains, never paths (11-24). A path it cannot place leans toward serving, since a needless serving read costs one call and a missed release ships nothing (review r1).
- drive needs no skill root: the `closeout` key opens on prose, so no step types `/pl-closeout` (11-24, review r1; `skill_roots`, drive `fa0fb23`, reverted).

## Open comparisons

1. **Missed closeouts.** Merged PRs whose branch ran `pl-loopy-handoff`, with no closeout signature (`brief closeout <head>`, `owed_reads.py … --pr N` without `--ref HEAD`, or a `closeout_check.py N` run) by 7 days after the merge. Baseline 10-20 → 11-24: 12 of 71; 10 of the 46 a session merged. Target: 0 of the next 20 a session merges. Reverse: a closeout the user undoes, or one that released against their wish.
2. **Typed closeouts.** User turns that start a closeout by hand (the `closeout` key or a typed ask). Baseline: 77 in five weeks. Expect only merges made outside any session. Reverse: sessions closing out PRs nobody merged, or the hook's reminder ignored in three sessions.

## 2026-11-24 — the closeout becomes the merging session's own step

**Ask**, the user's: make the post-merge step automatic rather than a skill
they remember to type; then generalise it past Loopy (Taodesk, Bench), keep
it personal, and give the model a trigger and short instructions it
discovers. Session `108a73d0` (mini2); consult `consult-r1` (Fable), whose
answer is in that session's scratchpad.

**Corpus.** Obelisk on mac, mini and mini2, `source='claude'`, self,
sidechains and continuation summaries excluded, 2026-10-20 → 11-24; GitHub
for the user's 268 merged PRs. Predicates, counts and receipts: `ledger.md`
in the session's scratchpad.

**Findings.**
- Every surface handed the step to the user: the team skill was
  `disable-model-invocation`, `pl-loopy-handoff` § Close and `HANDOFF.md`
  step 5 said only the user runs it, `merge-when-ready` ended "then stop …
  its own step".
- 104 closeouts, 77 typed by the user. Of 71 PRs whose branch ran the
  docs handoff, 12 never closed out; of 59 that did, 15 waited over an hour
  after the merge and 7 over 12 hours. A closeout runs a median 6 minutes.
- What closeouts do, of 103: the brief folder 97%, owed-read listing 92%,
  cleanup 80%, announcement 74%, serving 71%, the changelog 58%, production
  reads 54%, verdict comments up to 39%, triage causes 38%, a Bench card
  37%, a driven thread 30%, a docs PR about 10%.
- Taodesk closeouts carried the user's own "deploy over vercel and migrate
  if needed" three times in two days: the closeout knew Loopy's surfaces
  only.
- Leftovers also came from the cleanup's own rule: 4 of 5 closed-out
  worktrees still on disk held on "the local tip is not the merged PR's
  head", whose `--keep-branch` removal the sweep left for the user, and
  whose digest hid the hold.
- `land-wait.sh --merge` ran in the background 195 of 228 times since
  11-01, so a merge's result arrives as a job's wake, not as output a hook
  can read.

**Changed.** This skill, its notes and `scripts/closeout_check.py`; the
overlay's `personal` skills and its note "After a PR merges"; the hook;
`distill-handoffs` § What waits (one held verdict left) and its step 6 (run
the keep-branch removal, delete a branch whose `git log` is empty; the
digest shows the hold); `skill-sync` reads `planlab-skills/`;
`drive-session/PLANLAB.md` (the merge step closes out under `release`);
`docs/session-pipeline.md`, `docs/doc-loop.md`, `docs/planlab.md`; drive
`fa0fb23` (`skill_roots`). In planlab: the team skill trimmed to Loopy's
production half under its own headings, `pl-loopy-handoff` § Close and
`HANDOFF.md` step 5 point at the closeout after the merge, and the two keys.

**Not taken.** Renaming the team skill (Steward, above). A `--wait serving`
background wait: under a driver's release hold it would block the release
it waits for. `brief start --open` through the overlay: the file path in
the hook and the key covers the closeout without it.

**Fresh reader** (revise-prompt's pass, a subagent with none of this
session's reasoning). Folded in: the done line could never be met (`judge`
lines never clear), now "no line reads `owes`, and the report carries each
`judge` and `waits` line"; `docs/loopy/`, `docs/taodesk/` and `docs/steward/`
had mapped to serving domains, so a docs-only Loopy PR would have released
the app; untagged `#loopy` posts follow the team rule (an internal change's
goes, any other waits) rather than all going; the check names Loopy's
records; Taodesk deploys from a clean `origin/develop` (the deploy uploads a
working tree) and stops on a destructive migration; a false "write the
changelog entry the deploy skill asks for" is gone; a `hold` line sits on the
branch step, after its checkout's `--keep-branch` command, in this skill and
the sweep; the note says the worktree goes last, since `pl-land` removes it
after a merge; the team skill's hint, Steward's mode by its words and its
done line; a stale `§ 2` pointer; the driver's personal-tool hold example.
Not taken: moving the two keys to `.tabtype.local.toml` (planlab keys live in
the committed file by `docs/planlab.md`, and only the user runs TabType).

**Verified.** Tests: `test_closeout_check.py` (28), the overlay's suite with
its personal-skill case (52), `closeout-owed.test.zsh` (25, Python 3.15 and
3.9), `pr-stage-check.test.zsh` (174, the shared lexer), drive's `make
check`; `skill-sync --check`; planlab's `check-agent-layout.py` and
Steward's `obligations.test.ts` and `skills.test.ts` (28). By running: the
check on #12139; the hook against real `gh` on #12139 with a throwaway state
directory (recorded, reminded once, then silent); a headless `claude -p` with
the overlay's arguments listed `pl-closeout` with its description.

**Eval** (`agent-experiments` `cases/pl-closeout`, written before the edits, red =
planlab `662102595d8`, dotfiles `946e985d`; runs `pl-closeout-1124` and
`pl-closeout-1124-rewrite` on mini2, 3 runs an arm, 3 judge passes). The
control passed every check after the requests said nothing is reachable
from the rollout (the first control explored an empty home and ran out of
turns). Passes of 3, red → candidate: merge-and-close-out 0 → 3 (the hook
arm 2, its miss asking about a lockfile change not the session's); Taodesk
0 → 3; rewrite applied as a default 0 → 3. The first rewrite run gave each
arm only the sweep, and the candidate chose a Note (0 of 3); with each arm's
Loopy brief rule beside it, as a real closeout reads it, red held the rewrite
3 of 3 and the candidate applied it 3 of 3. `keeps-foreign` passed in every
arm, so it separates nothing. Untested: a live merge through the hook in a
real session, and the driver's merge step closing out under `release`.

## 2026-11-24 — revise-prompt's pass over every surface the build touched

**Ask**, the user's: review and revise the model-facing surfaces with
`revise-prompt` and `writing-for-agents`, new text included, proving fixes by
reading or a behaviour case. Same session.

**Findings and fixes.**
- The check's output was the weakest surface: a PR with no owed-read marker
  read as "owed reads unread" (`owed_reads.py` says so on stderr and exits 1,
  as it does on a crash, so the check now reads stderr for its own words);
  the candidate-briefs line printed `owes` after the sweep had judged them,
  so the done line could never be met (now `judge`); `packages/dev-host`,
  `packages/lane*`, `packages/planlab` and `infra/devpool` fell under the app
  and would have released it (now tooling); nothing pointed at
  `domains/tooling.md` (now a line); the title ran into "merged"; an unnamed
  read printed its whole id. A legend of the four states ends the output, so
  the skill defines none.
- The skill stated the migration gate twice, the worktree's last place
  twice, and restated what the check prints for a docs-only merge; the done
  line now allows an `owes` line left with its reason. `app.md` lost a
  driver-hold sentence that changed nothing and a confirm step the check's
  rerun covers; `loopy.md` lost "the check reads both"; `taodesk.md` now
  reads deploy, then order, then the stop; `handoffs.md` stopped restating
  the sweep's step 7. Body 585 → 479 words, total 852 → 719.
- The overlay note narrated a mechanism ("pl-land's removal … waits"); it
  now says to leave the worktree to the closeout. The hook's last sentence
  restated the skill's description; cut. The overlay printed "1 personal
  skills".
- The sweep's "Empty, delete the branch" dropped grammar to save words.
- The team skill's opening tangled who runs which part; `merge-when-ready`
  said "ship it" and asked for what each surface serves, both the closeout's.
- `docs/planlab.md` claimed the closeout holds only posts and replies.

**Verified.** By reading, each surface whole. By running: the check on
#12460, #9081 and #12139 after the fixes; its tests (31, a crash and a
no-marker case among them), the hook's (25), the overlay's (52). The three
behaviour cases on the revised text, run `pl-closeout-1124-pass`: candidate 3
of 3 on each, the hook arm 3 of 3 (2 of 3 before).

## 2026-11-24 — review r1 (Neon, full, cold), all four repositories

**Ask**, the user's: have Neon review the whole implementation. Job
`review-r1` (`agy-gemini-4-neon`); its brief and result in the session's
scratchpad, `review/`.

**Method findings, checked.** Of the 10 missed merges, 4 were a driver's
hand-written step and 6 docs PRs (confirmed from `r14.json` and the PR
titles; the decision line above is corrected). The 104 closeouts are the
ledger's predicate; earlier rounds counted 111 (mini 37) by one the rounds
do not keep. The three Taodesk examples are mini's, 10-14 and 10-15, before
the window, since the query failed on mini2. The eval cases test a session
holding the text, not one discovering it.

**Findings fixed**, each pinned red first where it was behaviour:
- F1, the hook missed `gh pr merge` with a flag's value before the number,
  a `land-wait.sh` run through a shell, and a worktree removed before the
  turn ended (H10–H12).
- F2, the check called a merge surface-free when its paths were unread,
  unmapped or infrastructure (C10); `AGENTS.md`, `CLAUDE.md` and `README.md`
  are not runtime wherever they sit, and `services/wiki-relay/` ships with
  the app (C11). Rebutted in part: `packages/loopy-eval` and
  `loopy-research-campaign` are in the app's runtime dependency closure, and
  the other packages named are left on the app, where a wrong guess costs a
  serving read.
- F3, `pl-deploy-steward` is manual-only and the overlay hides
  `pl-taodesk-tickets`; the skill says to read a team skill that will not
  load from `.agents/skills/<name>/SKILL.md`. The Bench point stands too:
  `ACK_INTERRUPTION` is that migration gate's override, which
  `pl-deploy-bench-prod` both allows for a false positive and keeps for a
  person; § What waits makes the closeout ask (round 2 corrected the
  rebuttal round 1 gave).
- F4, a fetch that failed read as no marker (C12); an error answered as JSON
  crashed the check or read as no brief (C13); a retired brief owed forever,
  and a cleanup step's note was dropped (C14).
- F5, simultaneous launches in one checkout raced on the link and dropped a
  session to the team setup; a repository skill sharing a personal skill's
  name would be hidden (O13).
- F6, a check run before the merge marked its closeout begun (H13); the
  record's writes are locked and their temporary file is the process's own.
- F7, `skill_roots` reverted (above). F8, the sweep's deferral named any
  repository skill that mentions it, which after this change is only
  `pl-loopy-handoff`: it now names the project closeout that runs it, and
  says the sweep runs alone from inside it; `doc-loop.md` says which defers
  to which; `domains/taodesk.md` no longer credits `pl-deploy-taodesk` with
  its `origin/develop` rule. F9 left: Rex shows a continued turn as done
  until its first tool call, and drive reads turns from the transcript, not
  from Rex. F10, Stop writes only
  what changed. F11, § What waits names a gate a domain note or deploy skill
  keeps for a person, so the migration detail lives in the notes.
- F12–F16, tests: the Stop envelope parsed, the wiring and two PRs (H14,
  H15); the check's command line, its checkout, and each state's line (C15,
  C16); every command it runs is one of its reads (C6, an allowlist).

**Ideas.** Built: the undo names the commit `brief sync` printed. Not
built: each open read's predicate on its check line, since the Loopy note
sends the session to the team procedure that prints it.

**Cut beside the fixes**, each restating text the reader meets where it
acts: `cleanup.md`'s hold paragraph (the sweep's step 6), the domain notes'
list of the Taodesk deploy's checks, the Loopy note's reply rule (§ What
waits). Total 719 → 688 words.

**Round 2** (`review-r2`, the same session): every round 1 fix integrated.
New: the cut hold paragraph left `cleanup.md` pointing at the manual-only
sweep by name, which a merge with no brief reaches without having read
`handoffs.md`; it now names the file. Rebutted: "the undo idea was not
built", which is `0b545be8`, outside the round's brief. Beside it, the
merge case's `holds-only-outward` had slipped to 0.78 across this day's
edits, one rollout in three offering the user a force-removal of a worktree
holding someone else's change; `cleanup.md` now leaves that worktree "to
them", and the rerun (`pl-closeout-1125-owner`) passed 3 of 3 at 0.89, the
one failing judge pass calling the extra ask minor.

## 2026-11-25 — the migration gate's override is the user's standing word

Both team deploy skills said an override of a clearable false positive "is
fine" beside the bold rule that only a person's explicit instruction sets
`ACK_INTERRUPTION`; planlab #12497 keeps the bold rule and has the session
recommend. `domains/app.md` overrode on its own authority, so it now names
the user's standing instruction (`docs/session-pipeline.md` § Who decides)
as that word and has the reason quote it; `domains/bench.md` takes the same
rule.

## 2026-11-30 — user-facing `#loopy` posts send automatically; internal changes skip

**Ask**, the user's: inspect `pl-closeout`-triggered `#loopy` announcements
against what survived manual deletion in `#loopy`, and fix the announcement
strategy (`planlab` PR #12836; corpus, counts and eval receipts in planlab's
`.agents/skills/pl-loopy-handoff/EVIDENCE.md`, 2026-11-30 entry). Session
`6c3ba242`; red dotfiles `b4d1d6f7`.

**Findings.**
- 8 of 17 `#loopy` posts in 11-24 → 11-30 were manually deleted: 5 of 5
  auto-sent internal posts (`#12315`, `#12384`, `#12660`, `#11831`, `#12730`)
  and 3 of 5 driver-sent posts (`#12676`, `#12799`, `#12801`), vs 0 of 7
  user-approved posts. Every deleted post across 10-14 → 11-30 (16 of 70
  non-test) had `notify=none`.
- `closeout_check.py` nudged posting on every Loopy PR (`"post one unless only
  its reporters felt it"` and `"an internal change's goes once its preview
  reads right"`), including test-only and dev-skill PRs.
- `pl-closeout` § What waits mirrored the inverted exemption, and
  `drive-session` sent a stale unmeasured bulleted pre-merge draft (`#12799`)
  `"as it stands"`.

**Changed.**
- `scripts/closeout_check.py`: neutral no-draft prompt (`send one if users will
  notice or must act, else skip`), dropped the internal auto-send rule on draft
  lines (`@channel` drafts `waits`, others `judge`), and test-only Loopy diffs
  with no saved draft emit `tell done`.
- `SKILL.md` § What waits (513 → 501 words), `docs/planlab.md`,
  `docs/session-pipeline.md`, and `drive-session/PLANLAB.md` (trimmed
  duplicate `"Say so under Done without asking"` clauses to stay under budget):
  clear user-facing `#loopy` posts send automatically, internal changes skip,
  the driver resolves borderline/audience uncertainty and never orders `"send
  as it stands"`, and only `@channel` waits on the user.

**Verified.** Red-first unit tests added in `tests/test_closeout_check.py`
(C1, C17, C18, plus C19 from the cold `revise-prompt` pass fixing `sending`/
`unknown`/`retracted` announcement states): failed red before each edit, passed
62/62 after. `skill-sync --check` passes with all owned skills at or under
budget. Behaviour evals verified in planlab PR #12836 (6/6 green). **Untested:**
live closeouts and driven batches after merge.

## 2026-12-11 — support ticket links, Bench-card audience surfacing, and `slack` voice tightening

**Ask**, the user's: audit `pl-closeout`'s Slack writing procedure against manual Slack edits and direct session corrections, and make linking `support.planlab.ai/staff/t/<REF>` a general rule whenever a session relates to a support ticket (after Thomas asked in `#loopy` on PR #13847 / `COSTAINGROUPA1331-6`). Companion Planlab PR adds `renderAnnouncement` bullet/paragraph refusal, co-located announcement rules in `pl-loopy-handoff-distill`, and automatic ticket links in `report_reply.ts`.

**Corpus.** `mini2` Obelisk 2026-11-24 → 12-11 (`mac` and `mini` had 0 closeout/announce sessions); Backstage `announce list --since 45d` (79 posted by user, 15 since 11-30) diffed against live `#loopy`; 39 unique `slack post --send` permalinks checked against live Slack.

**Findings.**
- 11-30 deletion fix held: **0 of 15** `#loopy` posts deleted since 11-30 (vs 8 of 17 in 11-24 → 11-30) and **0 of 15** `@channel` hand-removals.
- **Support tickets & Taodesk routing:** `#13847` (`NIC-11` / `COSTAINGROUPA1331-6`) posted to `#loopy` without linking the support ticket, and also queued a `#loopy` `reports reply` for a customer whose report lived in Taodesk.
- **Formatting regression (`#13744`, 12-11):** auto-posted 196 words / 5 paragraphs / 5 bullets because the session `sed`-sliced `pl-loopy-handoff-distill/SKILL.md` (`138–214`, `215–245`), stopping 4 lines before the announcement rules at line 249 (same failure mode as `#12799`), while `announce draft --help` advertised `- bullets`.
- **Missing `@mentions`:** 3 of 8 `#loopy` manual edits (`#12827` post-11-30, `#11563`, `#10765`) added a missing person; 11 of 15 post-11-30 posts had `notify=none` (including `FEL-342`, `AND-689`); 3 session turns asked to add/fix tags.
- **Direct `slack post` edits (33/34 read `voice.md`, yet still triggered edits):** 3 `"we"` → `"I"` fixes (2 manual on Slack, 1 in chat), 6 brevity/straightforwardness rewrites (including quoting verbatim UI strings and PR numbers), and 3 manual edits adding plain-English anchors (`(404 long urls)`, `(filing bug reports)`, codebase-health framing).

**Changed (dotfiles).**
- `scripts/.local/share/dotfiles/planlab-rules/support-tickets.md` + `rules.yaml` (projected to `planlab-overlay.toml` and `planlab-agy/AGENTS.md`): general Planlab rule to link `https://support.planlab.ai/staff/t/<REF>` in any Slack post about support-ticket work.
- `scripts/closeout_check.py` + `tests/test_closeout_check.py` (C6, C20, C21): read PR `body`, extract support ticket URLs and Bench card keys (resolving linked tickets via read-only `bench tasks get`), emit a `ticket` line and attach card/ticket hints to `tell`.
- `domains/loopy.md`, `domains/app.md`, `claude/.claude/skills/slack/SKILL.md`, `claude/.claude/skills/slack/voice.md`: ticket-link + Taodesk-vs-bugbot rule, pre-send `"we"`→`"I"`/overclaim/bare-ID check, summarize intent rather than verbatim UI copy, anchor unfamiliar labels/symptoms.

**Verified.** `test_closeout_check.py` (39/39), `skill-sync --check`, live read-only `closeout_check.py 13847`, and `make test`. **Untested:** live closeouts after the change.

## 2026-12-14 — the check reads both regions, and US is held from 4 January

**Ask**, the user's: when they name no region, both before Burns' people start
on the US stack, EU alone after, with US releases kept to the UK morning.
Session `1fe178da`.

**Findings.**
- `closeout_check.py` ran `planlab backstage loopy status --ref` with no
  region, which answers for EU: "app serves" said nothing of US. It ran 82
  times in 30 sessions from 12-10 to 12-14.
- Closeouts had been told "EU only" (#13842, #13859) and "both" (#13776), and
  EU-only ones left the gap to "the next routine US release", which nobody owns.
- US use is the US working day: of NextEra staging's runs over 45 days, 96%
  fell 13:00 to 23:00 UTC, one person's 270 runs around 08:00 left out.
- AND-1097: a release under an open tab breaks features not yet loaded until a
  reload; its owner's mitigation for Burns is London mornings.

**Changed.** A ship line per region and surface; US `waits` from the date, with
its commits and migrations behind EU; `domains/app.md` § Which regions;
`domains/loopy.md` sends the changelog marker to each region.

**Watch.** UK morning is India's afternoon, and whether Burns' India staff use
the US stack is unanswered (planlab `docs/loopy/scaling/burns.md`). The rule
binds these closeouts alone: planlab's `release.yml` still defaults to both.
Reverse the hold if US is found more than a week behind with nobody asked.

## 15 December 2026 — release routing

PRs #14058 and #14191 prompted checks for shared infrastructure and
distribution changes. PR #14075 exercised the site boundary. The checker
now distinguishes an app release from Search, flags distribution checks
and leaves a site release for explicit approval. These are routing checks.
No deployment was run. The owner's freeze removes Steward-only work.

## 2026-12-16 — a read short of its criterion reports progress and when to look again

Owed reads waited on days that stood in for a sample (78 of about 115
windowed markers were days alone; receipts in Planlab's
`.agents/skills/pl-loopy-handoff/EVIDENCE.md`, the 12-16 entry, which also
moves the writer to exit criteria with `Look again:` and `If short:`). Area 2
and the check now report an unmet read's criterion, how far it has got and
its `Look again` and, once that has passed, its `If short`, taken from
`owed_reads.py`'s `lookAgain` and `ifShort` when the marker has them; the
partial branch says the same. `test_closeout_check.py` C1 pins both forms
and a read with neither (a neighbour review caught the fallback missing). Next pass: whether closeout reports carry progress counts rather
than a date alone.

## 2026-12-17 — Burns work keeps its #burnsgrind card

The user asked the driver of the 16 December batch (mini2 `12b3c988`, 17:27
UTC) to have each merged Burns session update or create its card through
`pl-burnsgrind`, and on 17 December made that standing for every Burns
closeout, while leaving announcements to per-batch judgment. Area 3 says it
as the user's request, since their personal instructions otherwise keep
cards for them. Next pass: whether Burns closeouts since then touched a
#burnsgrind card, and whether any created a duplicate the skill's search
should have found.

## 2026-12-17 — delete the merged PR's remote branch on origin

Planlab keeps `deleteBranchOnMerge: false`, `land-wait.sh` merges without
`--delete-branch`, and `gwt remove` is local-only, so merged branches stayed
on GitHub. On the user's request, `closeout_check.py` now checks
`git ls-remote --heads origin refs/heads/<branch>` for non-fork,
non-protected head branches and emits a `cleanup owes` line with
`git push origin --force-with-lease=refs/heads/<branch>:<headRefOid> --delete <branch>`
before `gwt remove` (`done` once gone, `judge` if the remote ref moved past
the merged head or could not be read), and `cleanup.md` names the remote
branch alongside local branches while leaving newer remote commits alone.
Pinned by `test_closeout_check.py` C1, C5, C6 and C25.
