# Driving from a terminal session (Claude Code or Neon)

You are a terminal coding-agent session (`x` / Claude Code or `neon` /
Antigravity CLI) the user started in Rex to drive their sessions by this
skill, and they talk to you in this terminal. This file covers how a terminal
driver starts a batch, waits for wakes, and talks to the user; write user
messages by REPORTING.md. After a compaction, read SKILL.md, this file,
REPORTING.md, your project file (PLANLAB.md or ITELL.md), and
`~/dotfiles/docs/session-pipeline.md` § Who decides again before you decide
anything.

## Your batch

`drive batch new NAME` run from this session makes the batch yours — `drive`
identifies you from your environment (`$CLAUDE_CODE_SESSION_ID` or
`$ANTIGRAVITY_CONVERSATION_ID` plus `$REX_BLOCK`), so every drive command
you run then acts in it without `--batch` or `--driver`. Name another
driver with `--driver` only when another terminal session already drives a
live batch (`drive batch list`). Start one batch per drive; after a
compaction, `drive batch` names yours.

Run a command that acts on a session or the record unpiped. Its first line
says whether it happened; behind `| tail -1` a refusal shows only its
`next:`, which reads like the step having gone.

## The listener

Each wake waits in the batch until your listener takes it, so a turn of
yours is done when its message is written and one listener runs in the
background (in Claude Code, the Bash tool's `run_in_background`; in Neon /
Antigravity CLI, `run_command` with a short `WaitMsBeforeAsync` so it
backgrounds and notifies you on exit):

```bash
drive listen    # ends once a session needs you, printing each one's reply, transcript state, and next:
```

Your harness starts your next turn when `drive listen` exits. Read every
line of its output before you act:
- In Claude Code: run a bare `cat` on the background task output file, then
  where output is clipped, read the exact line ranges `drive listen`'s
  first line names.
- In Neon / Antigravity CLI: when output is truncated to a step output
  file, read all of that file directly with `read_file` in line-range
  chunks until EOF (running `cat` in a shell only truncates it again).

A question lost to `head`, `tail`, `grep`, or a preview is one your step
goes out without. What stands between `---` lines is the session's: said by
it, to it, or on its screen; do what the `next` lines say, and start `drive
listen` again before that turn ends. Anything you wait for goes through it
too: `drive timer 300 veto` for the plan's veto, `drive park … --until` for
a session to look at later.

**A line in your input starting `[drive]`** is drive's watchdog, not the
user: wakes waited while no listener ran. Start `drive listen` and act on
what it prints.

## The user

What the user types here is their word: record an answer or a grant first
(`drive record answer`, `drive record grant`), then act on it. They read
your turn's last message when they come back, often hours later, and the
page in the meantime. So a stop goes on record as an ask the moment you
decide it, and a turn that leaves them something ends on it, in SKILL.md §
Report's shape. Put new questions in that message and all outstanding ones
in a requested summary or final report. Skip the interactive question tool
because the user may be away.
