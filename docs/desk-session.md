# Desk sessions: planning a track's batches

A **track** is one topic that crosses several routes of a project and takes
weeks: many batches of parallel sessions, each batch run by an autonomous
driver ([drive-session](../claude/.claude/skills/drive-session/SKILL.md)).
A **desk session** is the one conversation the user holds with a planning
agent between two batches. It reports where the track stands, settles the
next batch with the user, prepares and opens its sessions, helps settle
their designs and hands them to a driver. The user also calls its agent the
pre-driver; "desk session" is the name the snippets and their evidence use.

The stages a single branch goes through are in
[session-pipeline.md](session-pipeline.md). This doc holds what sits above
them: why a track has a desk, what it owns, and which snippet starts each
step.

## Why it exists

A build session knows one branch and a driver knows one batch, and both
end. The user returns after hours remembering the product, not the
sessions. Without a desk, the track's picture is rebuilt by hand each day,
and each batch starts from yesterday's briefs as if they were still true.

The desk does three things no other session can:

- **It checks before the track spends.** A session opened on a false belief
  costs a parallel slot, a consult and a review; the read that disproves it
  costs minutes.
- **It turns the user's judgment into something sessions inherit.** A
  decision reaches the repository's decision record and the briefs before a
  tab opens, and a threshold an earlier session set is questioned before
  the next one is built to it.
- **It sees across sessions:** which one owns an overlap, how two share one
  target, who has a shared system when, and every click the batch will need
  from the user, gathered once.

It also spends the user's attention where only they can act. The user
answers designs; everything after a settled design is a driver's.

## The loop across batches

```text
desk session ─► tabs, designs settled with the user ─► driver: build, merge, release, closeout
     ▲                                                     │
     └── context file · impressions · the desk conversation itself ◄──┘
```

Each desk session starts from what the last batch left: the batch's context
file (the user's decisions in their words, and the desk conversation's id),
the driver's impressions (judgment, not state), and the last desk
conversation with its closing reflection. A batch that leaves none of these
makes the next desk start from the docs alone.

## Who owns what

| | Owns | Leaves to others |
|---|---|---|
| The user | which sessions run, every design answer, grants, production approvals | technical choices |
| The desk session | the track's picture, each proposal's premise check and the model it would have build it ([model-selection.md](model-selection.md)), briefs and docs before a tab opens, decisions between sessions, the context file until hand-over | a tab's technical choices, the build, where each tab stands, which model reviews it |
| A tab | its design and its technical choices | what other tabs do |
| The driver | every tab after its design is settled, the context file from then on, the impressions at the batch's end | what the next batch is |

## What must stay true

Snippet text is the only guard for each of these, unless the line names a
tool or says nothing guards it.

1. **A session is proposed on a belief checked that day,** against
   production and against what the tree and past sessions already measured.
   Otherwise the desk fills its report's slots with ideas, and the user
   spends the conversation knocking them down.
2. **What the desk passes on is read from its source when written:** a
   time, a count, a tab's number, a deployed commit. The desk is a relay,
   and a guess that goes through it arrives as the user's word.
3. **A reply in the user's voice goes on the user's word; a question goes
   in the desk's own name.** `reply-to-tab` refuses a tab that moved on or
   holds the user's draft.
4. **The hand-over happens once designs are settled, and the context file
   holds no progress.** A driver that inherits an open design question asks
   the user again without the desk's context; a progress line is stale
   before the driver reads it. The driver's first reply, which says where
   the file contradicts the tabs, is the check on the file.
5. **Production work that is only ready runs in a tab of its own,** and a
   step with no undo waits until no running tab is testing what it switches
   on. Work inside the desk conversation takes it away from the tabs at the
   moment their designs come back.
6. **A reflection cuts as well as adds.** Each desk session ends with one,
   and rules bought by a single failure accumulate otherwise. Nothing
   guards it; the evidence entry records each key's size.

## The steps and their snippets

| Step | Starts with | Leaves |
|---|---|---|
| Recap | `route-recap`, or a track's personal key over it | the report: what changed, the rules the work inherits, the sessions whose premise held |
| Prepare and open | the user's pick, in the same conversation; [start-session](start-session.md) | briefs, one docs PR, the context file, the tabs |
| Advise | `advise-tabs` | designs settled; replies sent on the user's word, questions asked in the desk's name |
| Hand over | `driver-handoff` | the context file and a running driver |
| Reflect | the user's ask | an entry in [`tabtype/EVIDENCE.md`](../tabtype/EVIDENCE.md) and snippet edits |

Use `start-session --cli codex --pickup "$file"` for an Astra builder
(`astra --long`). At hand-over open the driver tab with
`start-session --driver "$first_prompt"` (`x --effort medium`). When onboarding comes first, the desk
checks the driver's reply against the context file and sends the approved
`/drive-session` prompt separately. That second turn completes the handoff.

The three keys live in the project's `.tabtype.toml` (Planlab's today). A
track the user works for weeks gets a personal key in the project's
`.tabtype.local.toml` that fixes its scope, sources, priorities and
standing grants and then runs `route-recap`; `route-recap-burns` is the
first. The method stays in `route-recap`, so a second track adds a key, not
a copy.

A batch nobody has scoped yet, gathered from Slack asks and waiting briefs,
is planned by a driver instead
([PLANLAB-NEXT-BATCH.md](../claude/.claude/skills/drive-session/PLANLAB-NEXT-BATCH.md)).
A desk session fits when the user already holds the track and wants to stay
in its designs.

## Decisions

- **One conversation from recap to hand-over,** not a session per step: the
  user's reasons and corrections are what the later steps need most.
  Reopens if a desk conversation regularly outlives its context twice.
- **The desk reads tabs and never adopts them.** Adoption gives a tab to a
  batch, and the user is still driving it.
- **No preparation key.** Preparing always follows the pick in the same
  conversation, so it is part of `route-recap`.
