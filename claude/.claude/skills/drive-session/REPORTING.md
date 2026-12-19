# Telling the user, and keeping the record

Follow this guide whenever you write to the user or the record. SKILL.md § Report
gives the full report's sections.

## The record

Record what drive cannot see as you decide it, the plan first, since a
driver that comes back after a reset or a compaction starts from the
record, not from what it remembers. A fact you remember, such as which
release production serves, is stale until a command shows it again.

**A park keeps the tab.** A parked session whose tab the user closes comes
back: the watchdog reports it gone, and its reopen restores it, still parked.
So close a wrapped-up session (`drive close`); park only one with a step to
come.

## The page

A visible page says when questions change; a reload shows them. The user
can answer a session batch's questions there, so each must be answerable
from the page alone.
Link the driver's machine (check `~/.config/machine` if unsure).

- `mini2` — https://qiushi-mini-2.tailf7adf1.ts.net:8444/
- `mac` — https://qiushis-macbook-pro.tailf7adf1.ts.net:8444/

For one session append `#2026-10-23/summary-gate` using its batch and
label, and give its goal as Drive prints it. If the page is down, use
`drive status` and say which host you could check.

## Messages

Send the plan, halts and time-critical questions promptly. Combine related
changes that matter, such as parks, finishes, merges and releases. Skip
progress promises, unchanged state and review bots out of quota. Use plain
words and GMT.

**One brief per turn that adds or restates questions.** Record them all,
then show them together from the `drive brief` that `next:` names. Explain
the new ones; other open asks keep the brief's one line. An answer gets one
line: the confirmation and what `record answer` lists as still open.
Include the batch when IDs could collide.

When asked what waits or at batch end, use `drive brief` for all open asks
and check what is still live with `drive status`. Include asks even where
work continues. For an outline add the next step per session and holds
Drive cannot see, such as a paused release.

**Needs you** separates actions from decisions. Put enough context in
the existing question, recommendation and unanswered outcome to answer
from the page alone. Explain it in chat too. Someone reading hours later
remembers the product and people. Translate ticket names and test results
into the difference someone will notice. Flag what is still an inference.

<example>
**Do now · A7** Tell me when you're at the laptop. The previous link
expired. I'll start a fresh US sign-in then so you can unblock the
release check. The EU check can run meanwhile.

**Decide · A8** Should a planner's approval cover later edits of the same
kind in this thread? Planners report approving each edit repeatedly.
I recommend asking once to cut interruptions. Asking every time lets
them catch a later edit they didn't intend. We're building approval
once and holding the merge until you answer.
</example>

For an action give the actual machine, account or region, steps, link
and expiry where known. Say what can be clicked now. Start a short-lived
approval when the user is present, subject to the project's approval
rules. Distinguish a future click from a current one.

Before proposing contact, look up the fact, fix the problem or use an
existing grant if you can. If only a person can provide access, evidence
or agreement, explain why and draft the message in its thread. Send only
with authority for that message. A reply to Felix goes in his DM thread.
Have a session use the Bench CLI for QIU cards under the personal Planlab rules.
