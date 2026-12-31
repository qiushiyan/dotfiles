# Planlab overlay review, 31 December 2026

[Design and next review](planlab-overlay.md#run-the-next-review) · Planlab baseline `9180b3b4f09` · dotfiles `bcfd44a8`

Counts are from Mini 2, 13 to 31 December unless a line says otherwise.

## What changed

- **`pl-burnsgrind` is visible.** The owner named it in 11 sessions and 25
  sessions since 16 December opened it by path while its description was hidden.
- **The support-ticket rule left the startup text.** `pl-closeout`'s app and
  Loopy notes, the `slack` skill and the team's announcement skill carry the
  link format. No `slack post` since 11 December showed a ticket link, and how
  many posts concerned a ticket was not counted. A session that runs `slack
  post` without loading the skill now gets no reminder. Restore the rule if a
  post about a ticket goes out without its link.
- **The decision rule asks for labels to be explained where they are used.**
  By a rough keyword count the owner asked what something meant in 2.3% of
  typed turns before 7 December and 3.7% since 17 December. The questions named
  labels such as “A9”, “Release 2” and “option B”.
- **The driver no longer resends permission to pass a churn stop.** The rule in
  `planlab-rules/workflow.md` grants it. Of the messages drivers saved to a file
  from 21 to 29 December, 52 contained `--churn-ok`. Restore it if sessions stop
  on churn from the owner's own fold.

## What stayed

- **Both decision rules.** Codex gets no global `stops.md`, so the Planlab one
  has to stand alone.
- **Overlap search.** 136 of 149 committing sessions since 16 December ran
  `bench search`.
- **The Steward freeze.** Review briefs repeat it and no session was seen
  working on it.
- **The team guide's Scoping work section** repeats much of the global
  `scoping.md`. No conflict was found, and it serves colleagues.
- **Our reminder to read scoped `AGENTS.md` files.** The team guide cannot take
  the four folders it names. With the guides under
  `application/src/lib/loopy/dispatch` it is 52 bytes below the limit that
  `scripts/check-agent-layout.py` enforces.

## Not established

These are counts of text and commands. None shows that a change made the
software better.
