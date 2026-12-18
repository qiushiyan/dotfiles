# Session pipeline — the stages a branch goes through

A coding session takes one branch from its first prompt to a finish. Each
stage starts with a prompt the user sends — a TabType snippet, named here by
its key, or a slash command — and ends in something the next stage reads: an
analysis, a settled direction, a spec, commits, a review report, a PR. This
doc owns the order of the stages, the light and heavy paths, what finishes
each kind of project, and who decides what. The user follows it by
habit; `drive-session` (`claude/.claude/skills/drive-session/SKILL.md`)
follows it while the user is away.

To have a planning session open the work and leave the next turn to the
user, ask for [`/start-session`](../claude/.claude/skills/start-session/SKILL.md).
The planner can mix briefs and literal prompts in one request. See
[Starting attended coding sessions](start-session.md) for how Rex places
them and how to check which prompts arrived.

Other homes:

- **Prompt text:** the global `tabtype/.config/tabtype/config.toml` and a
  project's own snippets file (§ Project snippets); `tabtype/DESIGN.md`
  says why the snippets are shaped so.
- **What ran in a session:** `claude-steps show`, whose labels group each
  stage's skills and snippets (`claude-steps/.config/claude-steps/config.toml`).
- **How knowledge carries between sessions** — onboarding, docs passes,
  handoffs: `docs/doc-loop.md`.
- **Each stage's procedure:** its skill.

## The stages

In order; skip stages the branch does not need, and re-run review and docs
after a later fix. Where work builds on a branch (planlab and itell always,
and a `~/dev` tool when running these stages), start on the main checkout
and move to a worktree before installing or building (`gwt` places it and
the session follows with its context — `docs/claude-mods.md` § worktree),
since other sessions share the main checkout. Tool fixes outside this
pipeline commit where the tool's `CLAUDE.md` says (usually `main`);
`~/dotfiles` commits on `main` and its `closeout` skips the merge.

**CLI choice:** `x` (Claude Code) is the default for both build and
strategic-review sessions. Manual Codex builds use the same review brief.
The brief identifies the build conversation. Obelisk groups delegated
Codex work under its parent, so a child thread alone can look empty.
`neon` (Antigravity CLI) is an option for either stage
when the user asks (`drive open --cli neon` in driven batches). It has no
`claude-steps` stage tracking, so check its replies and git/PR state directly.

1. **Onboard.** `/onboarding <goal>` (itell, duet), `/pl-loopy-onboarding
   <goal>` (planlab's Loopy), or a handoff brief's pointer — ends in an
   analysis asking its product questions. Without an onboarding skill,
   ask for a direction grounded in the code and stop before edits.
   `be-ambitious` (sent by hand on the user's word) opens a direction
   brainstorm without changing code. Special entries:
   - Personal Go tool maintenance: `go-cli-maintain`
     (`claude/.claude/skills/go-cli/MAINTAIN.md`) — its report holds
     verified fixes, so go straight to `review-then-closeout` unless a
     design change earns `consult-then-build`.
   - Loopy incident (id, window, Bench card): `/pl-loopy-debug`; a
     recommended fix enters `/pl-loopy-onboarding <dossier route>`.
   - iTELL learner bug report: `/bug-report-triage <reportId>`; a
     recommended fix enters `/onboarding`.
   - Unplanned planlab batch: read-only planning sessions settle the batch
     before any build opens (`loopy-slack-triage`,
     `loopy-initiatives-review`, `loopy-batch-review`, `loopy-batch-notes`
     producing start notes with `opens:` lines); see `PLANLAB-NEXT-BATCH.md`.
   - Planlab desk session (the user catching up on one track and staying in
     its designs), one conversation from recap to hand-off: `route-recap
     <topics>` starts from the last batch's driver context, reports where the
     track stands and stops, marking each session it proposes attended (the
     user shapes the design) or driven, and names what follows: preparing the
     picks (each one's cheapest disproof, a docs PR with the user's answers,
     their clicks and logins, the batch's driver context started), then
     `/start-session` opening them as tabs of a Rex session `batch-<MMDD>`.
     `advise-tabs` helps the user answer those tabs, before their consults
     and after, reading their drafts from the input boxes and sending only
     on their word with start-session's `reply-to-tab`; `driver-handoff`
     writes what a fresh `drive-session` driver cannot read from the tabs,
     drafts its opener and on the user's go opens it with `/start-session`,
     after which the desk session sends the tabs nothing. Neither takes a
     list: both act on the tabs the conversation started. A track the user works for weeks gets a
     personal key in Planlab's `.tabtype.local.toml` that fixes its scope and
     sources over `route-recap` (`route-recap-burns` for the Burns rollout).
     It reads tabs with `drive read <block>`, which needs no batch.
2. **Design.** Chosen by path (§ Choosing the path):
   - **Light:** `consult-then-build` — one consult round with open questions
     on trial, a spike if an assumption cannot be settled by reading, then
     the build (stages 3 and 4 inside it), stopping only when a default
     cannot settle it.
   - **Heavy:** `consult-design` (or "consult with fable and astra") —
     settles the design, implementation tenets and acceptance criteria.
     Its decision brief shows what each option changes for whom and
     recommends one. Both consult snippets use the repeating shape rule in
     `~/.config/lessons/codebase-design/steering.md`. Walk the next change
     and identify what catches a missed edit.
   - **Blind first pass.** Use `blind-pair` to compare independent answers
     from two fresh sessions. After brainstorming, use `blind-pair-retro`
     to keep this session as one side and have it interview a fresh peer.
     See [consultation patterns](consultation.md)
     for choosing a peer, a design consultant or a fresh reviewer.
   - **Peer pane (lightweight):** `peer-consult` (`~/.agents/skills/consult/PEER.md`)
     when a second agent pane is already open in the same Rex tab — converges
     over files into one hybrid proposal without changing repo files.
   - **UI / UX look-and-feel:** `emil-prototype` builds variants (on
     planlab's `pl-prototype-bar`) and stops for the user's pick;
     `emil-finish` builds the pick. `emil-improve` is for a known UI change
     without prototyping. For advice or read-only review, use the Reference
     route in `claude/.claude/skills/emil-design/SKILL.md` and return to
     the calling task. For builds, compare a working example in the project
     and replay the same action after integration. The private
     `~/dev/aiforui-skills/README.md` opens with a symptom guide. Search
     its skill clusters and project notes as needed.
3. **Spec** (heavy). `/write-spec <answers to consult decisions>` — runs
   thin spikes on remaining unknowns, commits the spec, validates it cold
   via consult, and ends with any decisions of its own (written into the
   spec before building).
4. **Build.** Heavy: `/compact`, then `implement-spec` (rebuilds model from
   the committed spec). For a settled design without a spec, ask directly
   to build it, commit at milestones and stop if code disproves a decision.
   For each consequential behaviour, name the test that would fail on
   revert. Add or extend one if needed. When review flags unpinned
   behaviour, verify the finding in a scratch copy with the test in
   place and only the behaviour reverted.
   Empirical optimization (opt-in): `hillclimb` when tuning against a
   repeatable metric whose answer cannot be read directly from code (search
   ranking, noisy perf/latency tradeoffs, eval-driven prompt/skill tuning);
   skip it for white-box bugs, single-pass algorithmic rewrites, or subjective
   UI polish (`emil-design` owns UI). Commit at milestones.
5. **Review and verify.** `review-verify` (planlab overrides it with
   `pl-verify`; itell uses `itell-review-verify` on its `verify` lane):
   review round while proving intended behaviour where it runs. Fold
   confirmed findings ("fold it in"); substantive fixes get a second round.
   Planlab's `verify` runs verification alone; `peer-review` runs a holistic
   post-build review with an already-open neighbouring Rex pane.
6. **Prompt check** (when the diff touches prompts, skills, snippets, tool
   descriptions/results, or `CLAUDE.md`): `loopy-prompt-check` in planlab,
   `prompt-check` elsewhere.
7. **Land.** By project (§ Finishes): planlab `land-pr` (PR body per
   `pl-pr` step 6); itell `land-pr` against `main` with verdicts; personal
   tool `closeout`. `review-then-closeout` combines stages 5 and 7 for an
   unreviewed branch (never send after a review). In planlab, a session's
   first `gh pr create` is refused once when the branch diff adds ≥ 200
   non-test lines with no recorded review (mentioning `pl-verify` beside it if
   also missing) or touches model-facing files with no recorded prompt check;
   `docs:` titles and small/doc/test diffs pass silently
   (`claude/.claude/hooks/pr-stage-check.py`), and the session decides.
8. **Settle the PR** (planlab). `land-pr` hands off to `pl-land` (CI label,
   red CI, reviewer comments), ending at ready to merge or churn stop;
   merges only on approval (`merge-when-ready`). `handle-review` runs one
   manual review-handling pass.
9. **Strategic review** (planlab default; elsewhere when the user names a
   PR or on an itell driver's judgment). `strategic-review-brief` writes
   the reviewer's prompt; a fresh session runs `/strategic-review <PR>` and
   stops at its report. Told to fold, it builds every finding, minors
   included. When the fold implements a fix a consultant helped design,
   pair that consultant with a fresh reader for full review by default.
   The consultant can check follow-through but has a stake in the design.
   A design question with a recommendation is built and asked
   (§ Who decides); one without a recommendation stays unbuilt; an unrun
   check the verdict rests on holds the merge and is asked. The merge is a
   separate step. Skip only when the change is contained, isolated, touches
   no production path, and is a simple fix settled by its own review round
   (stated in the build report).
10. **Recap.** Once finished or stopped for the user, `recap` explains from
    the diff what changed, what was verified, and what waits; `/show-me`
    answers narrower follow-ups later.

For an attended follow-up, `what-changed-for-me` walks one task before
and after. Use `revisit` for why the design exists and whether it still
fits. For an unanswered thread, `help-me-reply` checks whether a reply
would help and leaves a draft.

After merge (§ Who decides; `PLANLAB.md` / `ITELL.md` § After the PR),
planlab runs `pl-closeout` (at the end of `merge-when-ready`;
`claude/.claude/hooks/closeout-owed.py` reminds any other merge; `closeout`
covers a PR merged outside a session). Elsewhere (including itell's
`closeout`), `/distill-handoffs` retires the spent brief.

Unless the user limited the batch to its agreed work (`finish-batch`),
on a multi-milestone track send `next-milestone` to the session holding
the last milestone's work (builder, or planlab review session) once merged
or ready to merge and before opening the next milestone. It reconsiders
what comes next from the work and usage; this question waits for the user's
pick (never rewrite a brief or open the next session on recommendation
alone). If the user diverges from the plan, that session updates the
sequence and next brief.

A brief written to start another session must list every stage by name from
entry to finish so none are silently dropped.

Every judging stage (consult, spike, review) buys judgment the author
cannot make about itself: an author is never its only judge, and outside
findings are checked against source before acting (peer = evidence, not
authority). Compact at artifact boundaries once a spec or commit range
carries the state.

## Choosing the path

The user's word decides. Without it, the onboarding analysis's account of
risk is the evidence:

- **Heavy:** infrastructure or runtime work with a large blast radius — the
  pool, the master, migrations, production data, a change across packages —
  or a problem complex or consequential enough that a written spec pays for
  itself. In planlab, `infra-runtime` worktrees usually take it.
- **Light:** a contained feature or fix; nearly every personal tool.

A batch that `drive-session` starts with unsettled designs decides later:
each session runs `consult-design` and takes `/write-spec` or the build
message in `drive-session/SKILL.md` § Sending. The driver keeps settled
answers and takes recommendations on open questions. The user sees all
designs together. A merge waits only for a design question still open
(`PLANLAB.md` § The design checkpoint, and its iTELL form in `ITELL.md`).

## Spikes

A spike is throwaway code that settles an assumption reading the code
cannot, before the build commits to it, and it may kill the approach
(`claude/.claude/skills/spike/SKILL.md`). `/write-spec` runs them on the
heavy path, `consult-then-build` after its consult round on the light one,
`go-cli-maintain` throughout its pass, and `spike-check` asks for them on
their own and ends at their verdicts: by hand the build waits for the user
to read them, and in a driven batch the next step sends it on. In planlab they run on the real stack,
on the rig `pl-verify`'s patterns give for the question (the lane, a
container, the `planlab-personal` AWS account's kits), cleaned up afterwards;
planlab's `consult-then-build` says so. In itell they run in the
worktree's verification lane (`pnpm verify`) where it holds the question, as
itell's `consult-then-build` says.

## Finishes

- **Planlab — a polished PR, merged and released.** The stages through
  review and verification have run, the PR is open against `develop` with
  the required checks green, and `pl-land` has settled it, its outcome
  (ready to merge, or stopped on churn) reported; the bots help but are
  not relied on. Then
  stage 9's review session merges and releases without the user unless they
  hold them (`PLANLAB.md` § After the PR), and the closeout follows once the
  deploy serves.
- **Personal tools** (`~/dotfiles` and the tools under `~/dev` that `twin`
  installs): `closeout` merges to `main` locally, with no PR, installs on
  every machine with `twin sync`, and removes the branch.
  For an already reviewed fix on main, `push-and-twin` checks, commits,
  pushes and syncs only the affected personal repositories. Use `closeout`
  for a branch merge or release. `review-then-closeout` resolves the
  project's own `closeout` after a clear review.
- **TabType:** as a personal tool, but its `closeout` publishes a release to
  every user.
- **No PR** — a session that only onboards, triages or reports: its recap,
  with no distill, since nothing merged.
- **iTELL — a merged PR on staging.** The stages through review and
  verification have run, the latter with a verdict that passed at the PR
  head, and the PR is open against `main` with its checks green; there are
  no review bots, so stage 8 is a person's comments when there are any.
  `merge-when-ready` merges it and follows it to staging. The production
  deploy waits for the user's grant, after a signed-in check of staging
  (`ITELL.md` § After the PR).
- **Any other project** (a new repository): no default; the user names the
  finish.

A session's Rex tab is closed once its last step has run: the closeout, or
the recap where no PR follows.

## Who decides

The one home for who decides what, whether the user drives a session by
hand or `drive-session` drives a batch; the snippets and the driver follow
it. Apply the project's grants and limits first. Record verified facts
within the task. Leave product choices, commitments and protected actions
with the user. Look up or solve what you can before proposing contact.

| Situation | Act or ask? |
|---|---|
| A PR waits on another release | Act. Add a factual comment with the remaining check. |
| Another team needs to do the check by Friday | Ask before committing them or contacting a person. |
| You can fix a failing test within the agreed change | Act. Fix and verify it. |
| Passing requires dropping a promised user behaviour | Ask. Explain who loses it and what can still ship. |

**Ask the user**, holding the work only at the step that would act on the
answer: the session builds what does not depend on it and stops there, so
the user comes back to everything else done.

- **Design questions**: scope, what the product does for the person using
  it, and what a customer is told, asked together once the design is in,
  with every technical choice listed as the default the session will take.
  The step that acts on the answer is the merge. A session that recommends
  an answer builds on it, since the user nearly always takes it and a
  rebuild costs less than a night parked; a question with no recommendation
  holds the work that depends on it. A design question that reopens later
  comes back the same way: a review finding the session judges
  foundational, or a design objection it rebutted.

  **A critical question** is asked at once, on its own, and said to be one;
  in a driven batch the driver judges which are. The session still builds on
  its recommendation, and the merge waits for the user's agreement. It is a
  question someone will have built on the answer to by the time it could be
  changed: customers who form a habit or a workflow around it, data stored in
  its shape, later work that assumes it. The test: if the answer changed a month after it ships, who would
  have to adapt? When that is nobody, or only the team editing code, it is
  a default to take and tell.

  - **Critical, for example:** whether subagents may edit the wiki, or what
    else the product does without asking its user; how a reply looks as it
    streams; how table rows are stored for every PDF read from now on; how
    a planner's "from now on" rule is saved; what counts as a planner rule
    in a release gate; a variable every release must then set.
  - **Not critical, for example:** making a schedule that refused to save
    work again; which queue tells search, how often a slow page is retried,
    how long deleted rows are kept; the wording of a notice or a report
    line; one pull request or two, and which carries a fix; a known limit
    accepted and recorded; behaviour on a path no customer takes yet.

  These are examples to reason from, on both sides: judge each case, and
  expect one or two critical questions in a batch.
- **Unplanned live mutations of production data**: any live write a session
  runs against a production database or customer workspace — ad-hoc SQL, a
  script or backfill `--commit`, a replay or `case run` in a customer
  workspace, an `--as-user` or `aperture` change — plus taking down or
  resizing production infrastructure, and any release whose migration drops
  or rewrites customer data or installs something that writes it. Normal
  shipped application code whose planned runtime writes happen when
  customers use the feature (and any other migration) rides the merge and
  release below.

The `finish-batch` limit keeps work within agreed deliverables. A design-only
session can leave an implementation brief. An agreed implementation still
gets its fixes and reviews. A later explicit addition covers only that item.
The driver records the limit under a `LIMIT:` scope in the batch grants
so a fresh wake sees it in status. It leaves merge permissions unchanged.

Before stepping away overnight, the user may explicitly send the
`go-to-bed` snippet (shadowed by Planlab's `.tabtype.toml` and iTELL's
`.tabtype.local.toml` for each project's finish and gates) to lift merge
holds on non-critical recommended design questions while keeping critical
questions (above) and every other gate (questions without a recommendation,
UI prototype picks, demo workspace writes, unplanned live production data
mutations, paused releases/cutovers, iTELL production deploys,
`next-milestone` picks, and out-of-reach limits) intact.

**Handled without asking**, and reported: anything reversible that reaches
no customer, such as the test account accepting the terms of service on
staging. A fact that can be looked up, such as whether a pull request
merged, is looked up. When unsure whether a reversible step needs the user,
do it and report it; when unsure whether a live write lands in a customer's
workspace or data, ask. Beyond that:

- **Every choice inside the change** once its design is settled:
  implementation, technical defaults and follow-up cards for work outside it.
  In Planlab follow [the personal tracking rules](../scripts/.local/share/dotfiles/planlab-rules/workflow.md).
- **Merge and release**, once the stages have run and no design question
  about the change is open: review and verification, the prompt check where
  it applies, the PR settled, the strategic review with its findings folded
  in (planlab's default; elsewhere where the change earned one), and
  required checks green. An approving review the branch rule requires and
  the project's approver skips, as on a teammate's pull request the session
  reworked, the session submits under the user's account once that
  strategic review has folded (on a colleague's PR, once `pl-colleague-pr`'s
  own review has run), and reports. The strategic review's fold is change the user
  asked for, so the code review's churn stop after it is no reason to hold:
  the merge goes on with `--churn-ok`. A churn stop before that review goes
  to the review, which reads the whole change.
  A release's migration gate is overridden with the acknowledgement it
  suggests once the release's session has read what it flagged and
  recommends it, unless the production gate above applies. A
  personal tool's `closeout` merge is the same.
- **Docs passes, handoffs, closeouts and cleanup**: the doc pass when a
  session is ready for one, and removing the branches, worktrees, review
  checkouts and scratch files the sessions recommend; a branch that is not
  merged stays, stated plainly and not asked about; a spent brief is
  retired by the project's closeout (planlab's `pl-closeout`), never by hand.
- **Reads of production, and writes to the user's sandbox, non-demo
  internal workspaces, and internal systems** such as an issue tracker or
  the handoffs repository.
  The report lists what was written (with notice
  for any internal workspace write). A write to a **demo workspace** still
  waits for the user's word, asked only when the sandbox cannot prove it
  (planlab: `CLAUDE.local.md`; a demo broke under an experiment).
- **Announcements in a channel**, by the project's own rule (planlab:
  `pl-loopy-handoff-distill` § The announcement — clear user-facing posts send
  automatically, internal changes skip, only `@channel` or genuine uncertainty
  holds, and a driver judges the borderline ones). A message addressed to a
  person goes as a draft the user sends, unless the user asked for that
  message, as for the reply on a colleague's PR (planlab: `pl-colleague-pr`).
- **A judgment the user would hand to a model**: a spec review, a blind
  comparison, whether a gate's evidence holds. A fresh session decides it.

**Out of reach for any session**, whatever the lists say:

- **What only the user can do**: creating a workspace, logging in to an AWS
  profile, credentials, money, an account beyond the ones named.
- **Shared machine state**: another checkout's database, lanes or working
  tree. Judge an action by what it touches, not by the directory it runs
  in: a cleanup inside an isolated clone has deleted other checkouts' lanes.
- **Deleting data the session did not create and cannot restore**, and
  **text the user owns**, such as a decision-ledger entry.

## Project snippets

A project binds stages to its own skills, under a new key or by replacing a
global one, in a snippets file that TabType and `drive` both read. Planlab
commits its file as `.tabtype.toml`, so each checkout reads its own branch's
copy and a snippet change ships by PR, with no local layer beside it: a
worktree older than a key's merge expands the global key of that name, or
nothing. itell and TabType keep a gitignored `.tabtype.local.toml`, read from
the worktree and from the main checkout beneath it, so a worktree sees the
main checkout's file as it stands; `twin` carries those local files between
the machines (`twin/.config/twin/twin.toml`). An edit to `.tabtype.toml` in
the main checkout leaves it dirty, and `twin` does not pull a dirty main
checkout.

```text
a new key      → planlab's verify (the verification alone, through pl-verify),
                 itell's itell-review-verify (the review with a verify lane);
                 in both, land-pr (stage 7 without the review) and merge-when-ready
                 (planlab: merge, release and confirm; itell: merge and follow it to staging)
a global key   → planlab's review-verify (the verification through pl-verify),
                 planlab's and itell's consult-then-build (each one's spike rig),
                 planlab's and itell's go-to-bed (each one's finish and overnight gates),
                 review-then-closeout (ends at a ready PR; planlab's verifies beside the review)
                 and closeout (the post-merge closeout);
                 TabType's closeout (a release, also used by review-then-closeout)
```
