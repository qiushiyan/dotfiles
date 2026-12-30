# Session pipeline — the stages a branch goes through

A coding session takes one branch from its first prompt to a finish. Each
stage starts with a prompt the user sends — a TabType snippet, named here by
its key, or a slash command — and ends in something the next stage reads: an
analysis, a settled direction, commits, a review report, a PR. This
doc owns the order of the stages, when to pause, what finishes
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

**Models:** the stages below name none. [model-selection.md](model-selection.md)
says how a driver or desk session chooses the builder and who then consults
and reviews. Codex builds use the same review brief.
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
   - Desk session (the user holding one track across batches and staying in
     its designs), one conversation from recap to hand-over: `route-recap
     <topics>`, or the track's personal key, then `advise-tabs` and
     `driver-handoff`, each acting on the tabs the conversation started.
     [desk-session.md](desk-session.md) owns why it exists, who owns what
     and what each step leaves.
2. **Design.** Choose where to stop (§ Choosing the path).
   - `consult-then-build` runs one round, tests unresolved assumptions
     and builds unless a decision has no sensible default.
   - `consult-design` stops at the decision brief. Keep the intended
     benefit, who else could be affected, the merge conditions and
     measurements due later in the conclusion. Recommend an answer to
     each open question and explain the consequences.
   - Both consult snippets use the repeating shape rule in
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
   - **UI / UX look-and-feel:** one of the emil keys (§ UI work: which
     snippet).
3. **Optional spec.** On request, `/write-spec <answers>` tests premises,
   commits the agreement and checks it with a cold reader and a consult.
   Fold settled answers into it before sending `implement-spec`.
4. **Build.** Normally tell the session to build the settled design
   directly. Commit at milestones. When code disproves a decision,
   adapt the approach and report it. Pause the affected work if the
   agreed goal or a promised behaviour must change.
   When work competes for a resource, exercise the other caller while it
   is busy. Name the workload and what remains unverified.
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
   [review the outcome and implementation](consultation.md#verification)
   while proving intended behaviour where it runs. Fold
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
8. **Hand off the PR** (Planlab). The session with the final changes
   owns CI. Both filing keys finish docs and preflight, request
   `codereview` and report the SHA and gaps. Neither approves merging.
   - **Strategic review next.** Send `strategic-review-brief` now. Open
     the fresh reviewer while bots work. Recap the builder, relay gaps
     and transfer live work and asks before closing it. Keep its worktree.
   - **No strategic review.** The builder runs `pl-land` to ready.
     Choose this explicitly (`land-pr no SR`) or when the build report
     shows its review settled a simple, isolated fix off production paths.
     For a single manual pass over comments use `handle-review`.
9. **Strategic review** (Planlab default, elsewhere on request or an
   itell driver's judgment). A fresh session runs `/strategic-review <PR>`
   and stops at its report. The brief quotes the commitments from
   the consult or request, including exact thresholds. Recover them from
   the source or identify the gap. Pass on later changes, approvals and
   outstanding holds. Ask about unclear approval before recommending
   reversal on those grounds.
   Check competing callers of changed limits and whether the promised
   measurements will be possible. On instruction it folds in all recommendations,
   minors included. Build recommended design choices and ask about them.
   Leave choices without a recommendation open. Ask about unrun checks
   the verdict depends on and hold merge (§ Who decides).

   When a consultant helped design a fix, `/review` decides whether they
   return beside the fresh reviewer.
   In Planlab refresh bot findings before reporting and folding. The fold
   settles the final head with `pl-land`. Without a fold the driver sends
   that step separately. By hand, `merge-when-ready` can settle and merge
   together once you approve.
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

On a multi-milestone track send `next-milestone` to the session holding
the last milestone's work (builder, or planlab review session) once merged
or ready to merge and before opening the next milestone. It reconsiders
what comes next from the work and usage; this question waits for the user's
pick (never rewrite a brief or open the next session on recommendation
alone). If the user diverges from the plan, that session updates the
sequence and next brief. In a batch limited by `finish-batch` nothing waits:
the session saves its recommendation in the brief, marked as not picked yet,
and the user picks when planning the next batch.

A brief written to start another session must list every applicable stage by name from
entry to finish so none are silently dropped.

Every judging stage (consult, spike, review) buys judgment the author
cannot make about itself: an author is never its only judge, and outside
findings are checked against source before acting (peer = evidence, not
authority). Each harness manages its own context and compaction.

## Choosing the path

By hand, use `consult-design` to decide before implementation, or
`consult-then-build` to continue in one turn. A settled design needs
only a build request. Keep a working spec current if one exists.

For personal tools, the driver normally sends `consult-then-build`.
Use `consult-design` when the user wants a design checkpoint or a formal
spec before implementation. Planlab and iTELL use that checkpoint for
unsettled designs. Build on recommendations and hold merge for open
design decisions under `PLANLAB.md` or `ITELL.md`. Use `spike-check` when
a premise still needs testing.

Suggest a formal spec only when a durable agreement would prevent a
specific mistake. A different builder might inherit the design, several
implementations might share a contract, or rollout and measurement
criteria might need recording before results can influence them.
For example, “I suggest a spec for the migration so the next builder can
check which old clients must still write during rollback.”

Make the suggestion in the plan or separately before sending the build.
Only the user's explicit choice of that step authorizes the driver to
send `/write-spec`. A plan veto expiring, accepting design recommendations
or lifting merge holds overnight does not. Decline or no answer leaves
the build moving. A suggestion creates no merge hold. If the user opts
in mid-build, have the builder cover the remaining work at the next
milestone. A builder may write
its own working document and continue.

## UI work: which snippet

Each key is a way into `claude/.claude/skills/emil-design/SKILL.md`, which
owns what happens next. Pick by what you are thinking:

| What you are thinking | Start with |
|---|---|
| "This feels bad, I can't say why" | `emil-prototype` |
| "Make it better, but keep the direction" | `emil-improve` |
| "How do others handle this?" | `emil-research`, then `emil-prototype` |
| "Should we build this, and what is it?" | the course's `emil-product-thinking`, by name, then `emil-prototype` |
| "It's already built, close it out" | `emil-finish` |

- **Prototype or improve?** Prototype if you would need to see options to
  choose. Improve if the layout is staying, even when the ask is open-ended.
- **Research or not?** Research when other products have already solved the
  problem, whatever the size: a loading button, a filter bar, how a chat
  shows its tool calls. Skip it when the hard part is your own users'
  workflow.

Three patterns, the first being the default for open-ended work:

1. **Prototype, with research in the middle.** Its first reply lists what is
   wrong and stops. Answer with what to look up: "research the filters first,
   then build the variants".
2. **Research, then prototype,** when you can already name the pattern. Stay
   in the same session and say which findings you believe. Those become
   variants.
3. **Research only,** out of curiosity or before a later redesign. Ask for
   saved screenshots if you want to browse them.

`emil-prototype` already runs the polish, review and production checks after
your pick. `emil-finish` is for UI built another way, a new session, or an
agent that stopped at the pick. A one-value tweak needs no key.

What follows the key matters more than which key it is. Say what is wrong and
why, or the decision to settle:

```text
;;emil-prototype  the metadata fights with the title, and at 390px the action falls below the fold
;;emil-improve    selected rows are hard to spot in dark mode; keep the layout
;;emil-research   how should filters and saved views work on a ticket queue? Look at Linear
;;emil-finish     the second variant, with the count from the first
```

For advice or a read-only review, name `emil-design` and ask: its Reference
route answers and returns to the task. The skills themselves are private, in
`~/dev/aiforui-skills` (`README.md` picks a skill, `PROJECTS.md` holds each
project's prototype notes).

## Spikes

A spike is throwaway code that settles an assumption reading the code
cannot, before the build commits to it, and it may kill the approach
(`claude/.claude/skills/spike/SKILL.md`). `/write-spec` runs them when
requested, `consult-then-build` after its consult round,
`go-cli-maintain` throughout its pass, and `spike-check` asks for them on
their own and ends at their verdicts: by hand the build waits for the user
to read them, and in a driven batch the next step sends it on. In planlab they run on the real stack,
on the rig `pl-verify`'s patterns give for the question (the lane, a
container, the `planlab-personal` AWS account's kits), cleaned up afterwards;
planlab's `consult-then-build` says so. In itell they run in the
worktree's verification lane (`pnpm verify`) where it holds the question, as
itell's `consult-then-build` says.

## Finishes

- **Planlab — a polished PR, merged and released.** The session owning
  the final changes settles reviews and required checks before a driver
  takes the release hold. The driver pins merge approval to that SHA.
  A changed head or pending work goes back for settlement outside the
  hold. A newer `develop` alone leaves a mergeable head intact.
  `merge-when-ready` includes release and closeout, subject to holds
  (see [the Planlab driver](../claude/.claude/skills/drive-session/PLANLAB.md#after-the-pr-strategic-review-merge-release)).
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

The `finish-batch` limit keeps work within agreed deliverables and saves what
the batch finds. A fault the batch's own changes caused is agreed work. If
undoing them would not stop it, it is an older fault: save it without asking,
even if the batch made it more common. Where a card already holds the
evidence, a handoff line linking it is enough. A design-only session saves
its design in an implementation brief. An agreed implementation still gets
its fixes and reviews. A later explicit addition covers only that item.
The driver records the limit under a `LIMIT:` scope in the batch grants
so a fresh wake sees it in status. It leaves merge permissions unchanged.

Before stepping away overnight, the user may send the `go-to-bed` snippet.
Its text is the grant: what it says yes to goes ahead without asking, and
what it keeps for the user stays gated. Every version lifts merge holds on
non-critical design questions that have a recommendation. Planlab's
(`.tabtype.toml`) also covers expected operational steps, such as
break-glass applies and emergency merges. iTELL's (`.tabtype.local.toml`)
keeps production deploys with the user. The grant ends when the user is
back, unless they extend it. Planlab's break-glass clause alone stands by day
too, for a session driving a batch (`~/dev/planlab/CLAUDE.local.md`).

**Handled without asking**, and reported: anything reversible that reaches
no customer, such as the test account accepting the terms of service on
staging. A fact that can be looked up, such as whether a pull request
merged, is looked up. When unsure whether a reversible step needs the user,
do it and report it; when unsure whether a live write lands in a customer's
workspace or data, ask. Beyond that:

- **Every choice inside the change** once its design is settled:
  implementation, technical defaults and follow-up cards for work outside it.
  In Planlab follow [the personal tracking rules](../scripts/.local/share/dotfiles/planlab-rules/workflow.md).
- **Merge and release** when design questions are closed, verification,
  review and any prompt check are complete, strategic findings are handled
  and the final head is ready. If a required approval is missing because
  the project's approver skips the PR, submit it as the user and report
  it. Wait for the strategic fold first, or for `pl-colleague-pr`'s review
  on a colleague's PR.

  [Personal Planlab rules](../scripts/.local/share/dotfiles/planlab-rules/workflow.md)
  let manual and driven sessions continue reviewing directed rework that
  hits the churn limit. Earlier churn goes to the planned review.
  CI and merge approval remain separate decisions. Only the
  [Planlab driver](../claude/.claude/skills/drive-session/PLANLAB.md#after-the-pr-strategic-review-merge-release)
  has standing emergency authority for proven independent failures.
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
worktree keeps its old definition until updated. A missing key falls back
to the global definition if one exists. itell and TabType keep a gitignored `.tabtype.local.toml`, read from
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
                 review-then-closeout (Planlab verifies beside review and hands off at stage 8)
                 and closeout (the post-merge closeout);
                 TabType's closeout (a release, also used by review-then-closeout)
```
