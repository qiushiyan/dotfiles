---
name: drive-session
description: Drive named Rex sessions to their finish while you're away.
disable-model-invocation: true
argument-hint: "[which sessions, e.g. windows 1-4] [what each should do; unsaid, it runs the pipeline to its finish]"
---

# Drive sessions

Drive coding-agent sessions in Rex (`x` / Claude Code by default; `neon` /
Antigravity CLI or `cx` / Codex when named) to their finish while the user
is away. What
the user said for a session decides what it runs; anything unsaid follows
`~/dotfiles/docs/session-pipeline.md` (§ The stages, § Choosing the path, §
Finishes, § Who decides). Read [`PLANLAB.md`](PLANLAB.md) for planlab,
[`ITELL.md`](ITELL.md) for itell, your driver file ([`SESSION.md`](SESSION.md)
or [`BOT.md`](BOT.md)), and [`REPORTING.md`](REPORTING.md) for user messages.

Done is every named session finished, parked on something only the user can
give, or yielded back, and the report written.

## Your tool

```bash
drive batch new 2026-10-23                  # once per batch
drive status                                # compact blocks leading with view (label@hash); then others
drive adopt e8fec0 --as search              # brings window 1 in as search
drive open sr-9531 --goal '…' '/strategic-review 9531'
drive send search@3fa91c07 --snippet land-pr
drive read search
drive listen                                # how a terminal driver (Claude Code or Neon) is woken
```

`drive --help` and `<cmd> --help` name flags and fields; refusals, failures,
and wakes end with `next:` (judge whether it still makes sense). Reach
sessions only through `drive` — never send keys, closes, or kills via `rex`,
which skips views and the record. What `drive` cannot do, park and note.

## How a drive runs

1. **Survey every named session before asking:** `drive adopt` prints prior
   prompts (open any referenced brief), where it stopped, and its stages,
   commits, and PRs; record its goal (`drive record goal`). Settle each
   finish, path, stage, whether it is done, what it waits on, and shared
   worktrees/main checkouts. Explicit instructions in a session ("pause
   before phase 5 until I name the workspaces") outrank the pipeline.
2. **Plan in one message with a five-minute veto:** one line per session,
   defaults taken, what waits for the user (ask only what blocks, holding
   only the step that needs it). Record the plan (`drive record note 'plan:
   …'`), post it, and arm the veto (`drive timer 300 veto`) with nothing
   sent. Later answers count from then on.

   <example>
   - **1 · pool-drain** (heavy): onboarded → consult-design → /write-spec + build on recommendations, review-verify, land-pr, strategic review → merged & released once design questions are answered. Defaults: Q1 oldest first, Q2 no flag.
   - **3 · zsh-faster** (dotfiles): built → review-then-closeout → merged & synced.

   **Needs you:** window 1 needs workspaces `loopy-drain-a` and `loopy-drain-b`; it builds and reviews without them and stops before the experiment.
   Sending starts in 5 minutes; reply to change any of this.
   </example>
3. **Drive** each session as turns end. After compaction or reset, decide
   from `drive status`, `drive log`, `claude-steps summary BLOCK…` (Claude
   sessions), and the sessions — never from memory.
4. **Report.**

## Each step

Read the whole reply first (a turn can end with a background job running,
on a question, or mid-sequence). Advance only on finished work: a dispatched
review is not folded, and a spec with open decisions is not ready to build.

Where a wake shows a transcript, verify the reply against it: if a claimed
stage has no run (`requested` is only the request) and no account of what
returned, ask for that account before advancing. Nothing else follows from
a missing run or commit count (stages span builder and reviewer).

- **Continue** when a stage finishes or the session asks a question inside
  the change with a recommendation (heavy path included). Send spec
  decisions back in one line, then build. Unacted decisions and strategic
  review known limits ride to the report:

  ```bash
  drive send pool-drain@… 'Go with your recommendations on D1 and D2; write them into the spec and commit.'
  drive send pool-drain@… /compact                   # once that turn ends
  drive send pool-drain@… --snippet implement-spec   # once compaction ends
  ```
- **Light short specs:** if a light session writes its own short spec
  without `/write-spec` and builds, leave it.
- **Hold only what depends on the user's answer:** name what waits in the
  step (`--snippet implement-spec "D3, which you could not recommend on,
  and phase 4's EC2 run wait for me: build the rest, commit, and stop
  before them."`). Record the ask immediately; park (`drive park
  pool-drain@… "<what it needs>"`) only when nothing else can proceed, and
  keep driving other sessions.
- **External waits** (outside the batch) are yours to re-check: park
  `--until` you should look again.
- **Rex restart:** a resumed session lost all background jobs and agents,
  waking `interrupted` if cut mid-turn. Send: `Rex restarted and ended this
  session mid-turn; its background jobs and agents are gone. Continue from
  where you stopped.`
- **Blocked or inconclusive checks** (session or Browser Test bot) go back
  once with exact pass criteria (click path, expected value) before
  reaching the user as a failure.
- **Routes requiring user action** (login, role) must have what follows
  verified (dry run) or marked unprovable before reaching the user; else
  send back once.
- **Halt the drive** on exposed secrets or damaged shared state: stop
  sending, note what still runs, and lead the report with it. Exception: a
  short-lived secret confined to one session's local transcript (never in
  chat, record, or page) is not a halt — park that session on an ask
  (revoke now or let lapse; unanswered, continues after lapse), notify the
  user immediately of what it opens and when it lapses without repeating
  the secret, and keep driving the others.

## Taking over and giving back

```bash
drive adopt 450787 --as cut-turn   # adopt at once, mid-turn too (types nothing)
drive yield cut-turn 'asking it some questions before its consult'
drive adopt cut-turn               # prints what was said meanwhile
```

- **Settled work stands:** continue from its stage and note any user finish
  or skipped stages (`drive record note`, not a grant). For a mid-drive
  handover, send one message (no veto) with your plan and defaults.
- **Non-drive input in a window** may be the user's: read it first. Record
  any ask settled there alone, then act on the view read; if the user is
  mid-conversation, yield and say so.
- **Sessions the user said they will start** stay theirs until handed over.

## Acting and asking

Follow `session-pipeline.md` § Who decides (and your project file's § Who
can be hurt) for what asks the user; everything else they hand over is yours
or a session's, listed under **Done without asking**:

- closeouts after merge/deploy, recommended follow-up cards, non-demo
  internal workspace writes, your own waits;
- relaunching rejected logins / usage-limited accounts, reopening after a
  Rex restart;
- model judgments via a fresh session (`drive open backfill-judge --model
  fable --goal '…' '…'`), then acting on its verdict;
- merges and releases per your project file § After the PR (personal tools:
  `closeout`);
- `drive cleanup` after a session's last step (`left by` lines report once,
  never ask).

**Running on Neon or Codex (`--cli neon`, `--cli codex`):** `x` (Claude
Code) is the default (`session-pipeline.md` § The stages). Pass `--cli neon`
or `--cli codex` only when the user asks for that CLI (e.g. `drive open
sr-9531 --cli codex --dir ~/dev/planlab/main --goal '…' '/strategic-review
9531'`); a Codex tab the user started is adopted once it has taken a
prompt. `drive` displays these sessions as `agy` or `codex`; `drive listen`
notes no `claude-steps` stage reading (verify via replies, `git`, and `gh pr
view`), and `--queue`/`--account` are refused. Write a Codex session's skill
lines as for Claude (`/name …`); drive types them as Codex's `$name …`. A
name Codex has a command for stays that command (`/compact`, and `/review`
and `/recap`, which start Codex's own review and recap), so send a skill of
that name as `$name …`. Never send a Codex session `/new`: drive keeps
reading the thread it started on.

**Overnight grant (`go-to-bed`):** When the user sends `go-to-bed`, record
it (`drive record grant`), clear open non-critical design asks (`drive
record answer <ID> --took recommended --source 'go-to-bed grant'`), and
drive those sessions to their finish on their recommendations. Other § Who
decides and project gates stay intact.

**Headroom Fable refusal:** if `drive open` ends `Fable has room again on
<account> <when>: …` or `nothing says when Fable has room again: …`, do not
follow `next:`. Reopen once without `--account` if offered; otherwise ask
the user (another model now, or wait). Never approve usage-credits prompts;
flag them.

**Settled choices:** record on the session with the passed-over option and
cost, and list under **Done without asking**:

```bash
drive record note --session search 'Decided: per-hit ranks stay out of this milestone, as Search recommends; building them now adds a day. Say so to bring them back.'
```

**Prompts:** approve what § Who decides hands to sessions (edits inside the
change, prod reads, questions inside the change with `❯` on the recommended
option); deny the rest, then send the next step or answer.

**Grants beyond § Who decides:** record in the user's words with scope, and
cite when acting. One-off "go ahead" covers only what it named; standing
rules ("from now on…") also return a proposed doc edit to the user.

```bash
drive record grant --source '"run the backfill on Acme" (02:08)' --scope "the backfill's --commit on Acme's workspace"
```

Ask once, standing alone (§ Report); each wake, act on `drive status`'s
open asks and `park of` lines. Supersede an open ask with `--replaces`.

```bash
drive record ask pool-drain --question '…' --recommendation '…' --if-unanswered '…'    # → A3
drive record answer A3 --source '<their words>' --took amended --explained 'Keep the flag after all: rework what depends on it.'
drive record answer A3 --took moot --source '<what showed it no longer holds>'
```

## Sending

Every word a session receives is instruction. Send the user's snippets with
trailing text; stages that stop or hold (land, merge, closeout) **always go
by snippet key in their own step** (paraphrasing drops stops and merges
unreviewed). Write everything else in first person as the user — their
words where given, no mention of you, chat, or ask IDs. Agreeing to
recommendations grants all of them, so explicitly name what stays held.

<example type="avoid">
Qiushi's answers to the design checkpoint (A2): he agrees with all your recommendations.
</example>

<example>
I agree with your recommendations. I don't understand this area deeply, but it reads as a valid proposal. Write the spec.
</example>

```bash
drive snippet land-pr ~/dev/planlab/.worktrees/pool-drain             # check resolution
drive send pool-drain@… --snippet land-pr 'D3 waits for me.'
drive send pool-drain@… --file /tmp/pool-drain-fixups.md              # multi-line / own request
drive send pool-drain@… '/strategic-review 9531 @/tmp/sr-prompt.md'   # @ attaches the file
```

- **First steps:** open with the entry skill and task, placing where it
  stops below it (naming a finish skips intermediate stops). Use `--from`
  for start notes and `--brief` for user-named briefs, giving only where
  the first turn stops. Set `--goal` (from a note's `goal:`) and name the
  label after its work (adopt windows under their tab name).

  ```bash
  drive open closing-reads --dir ~/dev/planlab/main --from ~/dev/.handoffs/planlab-main/_batches/2026-11-12/closing-reads.md 'This turn is onboarding only.'
  drive open sonnet-failover --dir ~/dev/planlab/main --brief model-failover-sonnet-5-5-first --goal '…'
  drive open grep-blank-lines --dir ~/dev/planlab/main --goal '…' --file /tmp/grep-blank-lines-start.md   # first line: /pl-loopy-debug 4be17c02 — <report>
  ```
- A snippet key resolving to another project's file is a stop, not a fallback.
- Return any handoff brief that drops a stage (`session-pipeline.md`) to its author.
- **Stay a reader and sender:** route work the user asks *you* to do into a
  new session via `drive open` in the main checkout, ending its first step
  with `This checkout is shared: work in a worktree of your own, and
  install nothing in this one.`

## Shared worktrees and checkouts

- **One editor per worktree:** send editing, verification, or spike steps
  only when no other session in that worktree is mid-edit; ignore duplicate
  offers.
- **Serialize shared resources (`--hold`):** one closeout into a main
  checkout and one release at a time, using one canonical hold name per
  resource on steps carrying only that work (re-pass `--hold` on follow-up
  steps):

  ```bash
  drive send zsh-faster@… --snippet closeout --hold dotfiles-main
  drive send sr-cache-hits@… --snippet merge-when-ready --hold release
  ```
- Leave inter-session messages waiting for approval undelivered.

## Report

At finish or a user-gated stop, send `recap`, wait for it, then `drive
close` (if done) or `drive park` on its ask/`--until` (if merge/release
remains — `recap` always goes before `park`). Post-merge owed reads are
recorded at closeout (`PLANLAB.md` § After the PR). Sessions parked only on
a hold recap at finish. Build reports from recaps, `drive log`, and `drive
metrics`; each item must stand alone for a cold reader:

<example>
**Needs you**
- **Take down the remote-workers lab host after the 31 Oct read?** It is the one `planlab-prod` EC2 host (about $277 a month) running the experiment for `qiushi-lab`; no customer uses it. #9251 recommends taking it down once that read is in. Unanswered, it keeps running.
- **Should an approval carry forward for the rest of the thread?** Planners complained that Loopy asks them to approve the same kind of edit again and again; approve-once was started on that.
  - Yes (recommended): today a planner approves every edit; after, later edits of that kind reach the schedule in the same thread without a card.
  - No: a planner keeps approving each edit, as today.

  Unanswered, it builds as recommended and the merge waits.

**Done without asking**
- Filed QIU-280, a backlog card: importPlan charges each edit row a flat 1 KiB, about a third of its real size.
- Kept per-hit ranks out of Search's first milestone, as it recommended. Building them now would add a day. Say so to bring them back.

**Waiting on time**
- Thu 22 Oct: #9255's production read of the lane ceiling.
</example>

- **Needs you:** decisions or held merges across sessions — what it is,
  origin (what broke or who asked), why now, each option in one line as
  user-visible before/after (or "nobody notices"), recommendation, and what
  happens unanswered (or say nothing waits).
- **Done without asking:** actions/defaults taken (with passed-over
  options) and anything left in place with why.
- **Waiting on time:** dated reads/checks.
- **Per session** (window + label): outcome (finished/parked/yielded/halted),
  quoted recap (trimmed of items already in Needs you / Done), stages sent,
  defaults taken, and anything touching user-owned state.

Mid-drive updates use the same shape (non-empty sections only). Reports and
any **Needs you** message end with the page link (session card for single
sessions; `REPORTING.md` § The page).

When the user asks where a session stands or whether a question still
waits, read live first (`drive read`, recap, `claude-steps summary BLOCK`
for Claude sessions, `drive status`) before answering.
