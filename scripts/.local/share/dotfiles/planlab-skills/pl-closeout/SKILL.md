---
name: pl-closeout
description: "(Planlab) Close out a merged PR: ship it, check production, record and announce it, settle its briefs, clean up. Use once a PR merges, or when told one merged."
---

# Close out a merged PR

A PR merged. Leave nothing behind it: the change serves wherever it runs,
production has shown what its tests could not, the records and the people it
is for know, the briefs say what is left, and what the branch started is gone.
This is the merging session's own next step, taken without asking; the user
reads the report, often hours later.

Done when every `owes` line of the check is done or in the report with why it
stayed, and the report carries each `judge` and `waits` line with what you
found or what releases it.

## Start from the check

```bash
python3 ~/.local/share/dotfiles/planlab-skills/pl-closeout/scripts/closeout_check.py <PR>
```

It prints one line per area, with its state and the note beside this file
that holds the procedure; rerun it before reporting. Start each area from what is already recorded,
since a closeout can be started twice. Brief and cleanup commands take the
PR's head branch the check prints, not the branch this session sits on, which
in a review session is another.

## The areas, in order

1. **Ship.** Each surface the merge changed serves it. The deploy or release
   that takes is this session's to run, as the domain note says.
2. **Check in production.** Take each owed read whose condition holds,
   usually one conversation driven on `planlab-dev-qiushi`, and post its
   verdict on the PR. An unready read goes in the report with its exit
   criterion, progress and when to look again.
3. **Record and tell.** The production records the merge made true, the
   Bench card under the personal Planlab tracking rules, and the people the
   change is for. Burns work also updates or creates its #burnsgrind card
   through `pl-burnsgrind`, at the user's standing request.
4. **Handoffs.** [handoffs.md](handoffs.md).
5. **Clean up.** [cleanup.md](cleanup.md).

Follow each release line and any domain note it names. For a team skill
that won't load, read `.agents/skills/<name>/SKILL.md` in the checkout.

## What waits for the user

Almost nothing: brief verdicts, triage records, verdict comments, deploys and
clear user-facing `#loopy` posts go ahead and are reported. A post tags
the colleague the work came from, whoever reported the problem, asked for it
in Slack or assigned the Bench card, and nobody else unless the user names
them. Wait with a ready preview the user answers in one word for a reporter
or customer reply, or a `#loopy` post recommending `@channel` or uncertain
in value or audience. Also
wait for any gate a domain or deploy note keeps for a person (state what it
protects and your recommendation), and any read only a person can waive.

## Report

- what merged and where it serves, in a line;
- what this closeout did, area by area—each reversible default with its undo,
  and each posted announcement with its permalink;
- what is still open, each with what releases it, and each held preview
  with its send command;
- what to start next, as [handoffs.md](handoffs.md) says.
