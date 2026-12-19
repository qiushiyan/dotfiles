# Driving from a terminal session (Claude Code or Neon)

The user talks to you here in Rex (`x` / Claude Code or `neon` /
Antigravity CLI). Write messages by REPORTING.md. After a compaction,
read SKILL.md, this file, REPORTING.md, your project file (PLANLAB.md or ITELL.md), and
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

End each turn with one listener running in the background. Wakes wait
for it in the batch. Use Bash's `run_in_background` in Claude Code or
`run_command` with a short `WaitMsBeforeAsync` in Neon.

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

**When a wake brings new questions**, record them as you go. Give the
user one **Needs you** message for the whole wake (REPORTING.md) before
unrelated sends, recaps or `/compact` can delay it. Then continue the work
and check each send. If you already gave the brief this turn, end with a
short pointer to it and the page.

**When the listener prints the user's reply from the page**, it is their
words, as if typed to you: several questions answered at once. Read every
answer before you act on any, since one can change another's step. Settle
each ask it answers and send one step where a session's answers go
together. Where the words leave the decision unclear, ask again rather
than guess. A later reply replaces an earlier answer to the same ask. Tell
the user in one line what you did with the reply.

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

Record the user's answer or grant first (`drive record answer`, `drive
record grant`), then act on it. They may return hours later, so use a
message they can read then. Skip the interactive question tool.
