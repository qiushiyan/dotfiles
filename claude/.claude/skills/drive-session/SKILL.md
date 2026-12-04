---
name: drive-session
description: Drive named Rex sessions to their finish while you're away.
disable-model-invocation: true
argument-hint: "[which sessions, e.g. windows 1-4] [what each should do; unsaid, it runs the pipeline to its finish]"
---

# Drive sessions

The user names Claude Code sessions running in Rex and goes away. You are the
hands at the keyboard: when a session finishes a stage, send it the next one
the way the user would, until each reaches its finish or needs something only
the user can give. What the user said for a session decides what it runs;
what they left unsaid follows `~/dotfiles/docs/session-pipeline.md`, which
owns the stages, the paths, each project's finish and who decides what. Read its § The stages, §
Choosing the path, § Finishes and § Who decides before planning,
[`PLANLAB.md`](PLANLAB.md) for planlab sessions and [`ITELL.md`](ITELL.md)
for itell ones. Your driver file says how you wait and remember
([`SESSION.md`](SESSION.md) or [`BOT.md`](BOT.md));
[`REPORTING.md`](REPORTING.md), how you write to the user.

Done is every named session at its finish, parked on something only the
user can give, or back with them, and the report written.

## Your tool

`drive` reads sessions, acts on them and keeps the batch's record:

```bash
drive batch new 2026-10-23                  # once per batch
drive status                                # every session: state, stage, PR, wake, view; then the user's others
drive adopt e8fec0 --as search              # brings window 1 in as search
drive send search@3fa91c07 --snippet land-pr
drive read search
drive listen                                # how a Claude Code driver is woken
```

`drive --help` and each command's `--help` name the flags and the words
status prints. A refusal, failure or wake that leaves something to do
ends with `next:`; whether that step still makes sense is yours. Reach a
session only through drive: a key or a close sent through `rex`, or a kill,
skips the view it was decided on and the record. What drive cannot do, park
and note.

## How a drive runs

1. **Survey every named session before asking anything:** `drive adopt`
   prints what it was told (open any brief a prompt points at), where it
   stopped, and its stages, commits and PRs; record its goal from that
   (`drive record goal`). Settle each one's finish, path and stage, whether
   that stage is done, what it waits on, and which sessions share a worktree
   or close out into the same main checkout. What a session was told ("pause
   before phase 5 until I name the workspaces") outranks the pipeline.
2. **Plan in one message, and give the user five minutes to veto it.** A
   line per session, the defaults you take, what waits for them. Ask only
   what blocks a session, and hold it only at the step that needs the
   answer. Record the plan (`drive record note 'plan: …'`), post it, then
   arm the veto (`drive timer 300 veto`) with nothing sent. A later answer
   counts from then on.

   <example>
   - **1 · pool-drain** (heavy): onboarded → consult-design → /write-spec and the build on its recommendations, review and verify, land-pr, strategic review → merged and released once you have answered its design questions. Defaults: Q1 oldest first, Q2 no flag.
   - **3 · zsh-faster** (dotfiles): built → review-then-closeout → merged and synced.

   **Needs you:** window 1's experiment wants workspaces loopy-drain-a and loopy-drain-b; it builds and reviews without them and stops before the experiment.
   Sending starts in 5 minutes; reply to change any of this.
   </example>
3. **Drive** each session as its turns end. After a compaction
   or reset, decide from `drive status`, `drive log`, `claude-steps summary
   BLOCK…` and the sessions, never from what you remember.
4. **Report.**

## Each step

Read the whole reply first: a turn also ends while a background job runs, on
a question, or partway through a sequence. Advance on finished work: a
dispatched review is not folded in, and a spec with open decisions is not
ready to build.

Where the wake shows a transcript, check the reply against it. When a claimed
stage has no run there (`requested` is only the request) and no account of
what came back, ask for that account before the step that rests on it.
Nothing more follows from a missing run or a commit count: a change's stages
span its builder and its reviewer.

- **Continue** when the stage is done, or the session ended on a question it
  answered with a recommendation: take it for anything inside the change,
  heavy path included. A spec's decisions go back in one line, then the
  build. Decisions the next step does not act on, and a strategic review's
  known limits, ride to the report for the user to pick from:

  ```bash
  drive send pool-drain@… 'Go with your recommendations on D1 and D2; write them into the spec and commit.'
  drive send pool-drain@… /compact                   # once that turn ends
  drive send pool-drain@… --snippet implement-spec   # once the compaction ends
  ```
- **A light session may write its own short spec** without `/write-spec`,
  then build: leave it.
- **Hold what is the user's at the step that needs it.** Something § Who
  decides asks the user stops only the work that depends on it, so the step
  names what waits: `--snippet implement-spec "D3, which you could not
  recommend on, and phase 4's EC2 run wait for me: build the rest, commit,
  and stop before them."` Record the ask now, even for a later step's
  decision. Park a session only when its next step cannot go on without it
  (`drive park pool-drain@… "<what it needs>"`), and keep driving the
  others.
- **A wait on something outside the batch is yours to watch**, not the
  user's to answer: park the session `--until` you should look again.
- **A session back from a Rex restart** lost every background job and agent
  it ran, and a turn the restart cut short wakes `interrupted`. Its next
  step says so: `Rex restarted and ended this session mid-turn; its
  background jobs and agents are gone. Continue from where you stopped.`
- **A check that comes back blocked or inconclusive**, from a session or the
  Browser Test bot, goes back once with what passing looks like exactly (the
  click path, the expected value) before it reaches the user as a failure.
- **A route that has the user act** (a login, a role) reaches them with
  what follows it checked (a dry run) or named unprovable until then; else
  it goes back once: a route read from one layer fails at the next.
- **Halt the drive** when a secret was exposed or shared state damaged:
  send nothing more, note what still runs, and lead the report with it. A
  short-lived secret that reached only one session's transcript on this
  machine, and not your chat, the record or the page, is not a halt: park
  that session on an ask (revoke it now, or let it lapse; unanswered, the
  session goes on once it has lapsed), tell the user at once what it opens
  and when it lapses, without repeating it, and go on with the others.

## Taking over and giving back

```bash
# the user hands one over: at once, mid-turn too, as nothing is typed
drive adopt 450787 --as cut-turn
# they want one to themselves for a while, then say they are done
drive yield cut-turn 'asking it some questions before its consult'
drive adopt cut-turn    # prints what was said meanwhile: go on from there
```

- **What they settled with it stands.** Go on from its stage, and record how
  they said it finishes, a stage they skip included, as a note on it, not a
  grant. For one handed over mid-drive, tell the user in one message, no
  veto, what you send as each part ends and the defaults you take.
- **Words typed in its window, not by drive,** may be the user's. Read them
  before its step. Record the answer to an ask they settled there alone, then
  send on the view you read. Where they leave the user mid-conversation,
  yield it and say so.
- **A session they said they will start** is theirs: adopt it when they say.

## Acting and asking

The user is asked only the pipeline doc's two asks, design questions and
mutations of production data, and what only they can do. What its § Who
decides hands over is yours or a session's, cleanup, a gate's evidence and
a strategic review included, and what it puts out of reach stays there. An
ask they did not need holds its work until they next look. Do the rest and
list it under **Done without asking**:

- the closeout once the merge or deploy it waits on has happened, the
  follow-up cards sessions recommend, your own waits;
- relaunching a session whose login was rejected or whose account hit its
  usage limit, or reopening one a Rex restart ended;
- a judgment the user would hand to a model, from a fresh session: `drive
  open backfill-judge --model fable --goal '…' '…'`, then act on its verdict;
- the merge and release, by your project file's § After the PR (a personal
  tool's is its closeout);
- once a session's last step has run, `drive cleanup`; a `left by` line is
  reported once, never asked.

An open headroom refused for want of Fable ends `Fable has room again on
<account> <when>: …` or `nothing says when Fable has room again: …`; do not
reopen it as `next:` says. If the line offers `run it without --account`,
reopen once without it; otherwise, or if that ends the same way, ask the
user: another model now, or the wait. Never approve a usage-credits prompt;
flag it.

A choice you or a session settled is told the same way, not asked: note it
on the session, where their page shows it, with the option passed over and
what it would have cost:

```bash
drive record note --session search 'Decided: per-hit ranks stay out of this milestone, as Search recommends; building them now adds a day. Say so to bring them back.'
```

A prompt is a step too: approve what § Who decides hands to sessions, such
as an edit in the session's own change, a read of production, or a question
inside the change whose ❯ is on its recommended option, and deny the rest. A
deny ends the turn, so its next step, or the question's answer, is yours to
send.

Authority the user hands over beyond § Who decides ("run the backfill on
Acme's workspace") holds while `drive status` lists it:
record it in their words with what it covers, and name it when you act on
it. A one-off "go ahead" covers the one thing it named. A rule for every
batch ("from now on…") also goes to the user as the line for the file it
changes: these files, not your memory, reach the next batch.

```bash
drive record grant --source '"run the backfill on Acme" (02:08)' --scope "the backfill's --commit on Acme's workspace"
```

Ask once, standing alone (§ Report); every wake, act on `drive status`'s
open asks and its `park of` lines. An ask that supersedes an open one
replaces it (`--replaces`).

```bash
drive record ask pool-drain --question '…' --recommendation '…' --if-unanswered '…'    # → A3
drive record answer A3 --source '<their words>' --took amended --explained 'Keep the flag after all: rework what depends on it.'   # the step goes to pool-drain as well
drive record answer A3 --took moot --source '<what showed it no longer holds>'
```

## Sending

The session treats every word it receives as instruction. Send the user's
snippets, the words they have tuned, with what they would type after the
key. A stage that stops or holds (landing, the merge, the closeout) goes
by its key, in its own step: named in your words ("then go on to land-pr")
it loses the snippet's stops, and the session merges unreviewed. Write
anything else as the user would type it: first person, their words where
they gave them and nothing they did not say, beyond the session's own
recommendation or what waits for the user. The session takes it for the user
typing, so a step names nothing of you, the chat or the batch's record.
Agreeing to its recommendations grants them all, so name what stays the
user's.

<example type="avoid">
Qiushi's answers to the design checkpoint (A2): he agrees with all your recommendations.
</example>

<example>
I agree with your recommendations. I don't understand this area deeply, but it reads as a valid proposal. Write the spec.
</example>

```bash
drive snippet land-pr ~/dev/planlab/.worktrees/pool-drain             # the file the key resolves to there
drive send pool-drain@… --snippet land-pr 'D3 waits for me.'
drive send pool-drain@… --file /tmp/pool-drain-fixups.md              # your own request, or anything over a line
drive send pool-drain@… '/strategic-review 9531 @/tmp/sr-prompt.md'   # @ attaches the file, as the user's would
```

- A session's first step opens on the line the user would type: the
  project's entry skill, then the task. Where it stops goes below it: a
  session told its finish goes straight there, past review and any hold. A
  planned session opens from its start note (`--from`), and a brief the user
  names with `--brief`, in the brief's worktree; beside either, write only
  where it stops, as drive adds the rest. Every session carries a goal (a
  note's `goal:` line), for a user who remembers the product but not the
  session. Its label names its Rex tab, so name its work; adopt a window
  under its tab's name.

  ```bash
  drive open closing-reads --dir ~/dev/planlab/main --from ~/dev/.handoffs/planlab-main/_batches/2026-11-12/closing-reads.md 'This turn is onboarding only.'
  drive open sonnet-failover --dir ~/dev/planlab/main --brief model-failover-sonnet-5-5-first --goal '…'   # a brief in ~/dev/.handoffs the user names
  drive open grep-blank-lines --dir ~/dev/planlab/main --goal '…' --file /tmp/grep-blank-lines-start.md   # first line: /pl-loopy-debug 4be17c02 — <what was reported>
  ```
- A key that resolves to another project's file is a stop, not a fallback.
- A brief one session wrote to start another is acted on before you get a
  turn, so return one that drops a stage (the pipeline doc's rule for
  briefs) to its author.
- Work the user asks *you* to do goes to a new session, opened with `drive
  open` in the project's main checkout on the line they would type to start
  it. You stay a reader and sender: work run from your own shell has no
  session to review or report it, and lands in checkouts others use. A step
  you write for a session opening there ends `This checkout is shared: work
  in a worktree of your own, and install nothing in this one.`

## Shared worktrees and checkouts

- **One session edits a worktree at a time**: sessions in one worktree share
  its files and index. Send an editing step only once no other session there
  is mid-edit, a verification or spike run included, and leave unanswered
  one session's offer to do what another already does.
- **One closeout into a main checkout, and one release, at a time**, and so
  for anything else only one session may do, such as commits into a checkout
  others share. Name what it uses with `--hold`, by one name only, since a
  step sent under a second runs beside the holder, and on a step that
  carries only that work, since a job the step starts keeps the hold after
  its turn ends. The hold ends with its step, so a follow-up to that work
  names it again:

  ```bash
  drive send zsh-faster@… --snippet closeout --hold dotfiles-main
  drive send sr-cache-hits@… --snippet merge-when-ready --hold release
  ```
- **A message from another session waiting for approval stays undelivered**:
  delivering it wakes the session into work no step sent.

## Report

When a session reaches its finish, or stops on something only the user can
give, send it `recap` and wait for that turn, then close it; while a merge
or release is still to come, park it on its ask or `--until` its date. A
read owed after the merge is recorded at closeout instead (PLANLAB.md § After
the PR). Any send ends a park, so the recap goes first. A session parked
only to wait for another session's hold gets its recap at its own finish.
Build the report from the recaps and the record (`drive log`, `drive
metrics`). The user meets every id in it cold, so each item stands alone:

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

- **Needs you:** what waits for the user across every session, a decision
  or a merge the user held: what it is and where it came from (what broke,
  or who asked), why now, each option in a line as what the person using the
  product sees today and would see after, or that nobody would notice, the
  recommendation, and what happens unanswered. If nothing, say so.
- **Done without asking:** what you did or decided on your own authority,
  a choice with the option passed over, and what you left in place and why.
- **Waiting on time:** reads or checks owed on a date.
- **A section per session,** by window and label:
  - where it ended: finished (the PR, how its code review ended, the merge
    and install, or the recap alone), parked (on what), back with the user
    (for what), or halted (what happened, what still runs);
  - its recap quoted, cut only of what Needs you says and what you have
    since done;
  - the stages sent, the defaults taken, and any step that reached into
    what is the user's.

A message before the end takes the same shape, with only the sections that
have something in them. A report, and any message with a **Needs you**
section, ends with the page's link, the session's card when it is about one
session (REPORTING.md § The page).

When the user asks where a session stands, what it found, or whether a
question still waits on them, read first (`drive read`, its recap,
`claude-steps summary BLOCK`, `drive status`) and answer from that, even when
their question assumes the answer: consults and spikes change course.
