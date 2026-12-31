---
name: pl-colleague-pr
description: "(Planlab) Take a colleague's PR from review to released. Use when a colleague asks the user to review or merge their PR, by link, DM or Slack thread."
argument-hint: "[a PR link or number, a Slack link, or whose DM to read]"
---

# A colleague's PR, from review to released

Colleagues outside engineering, mostly the customer delivery team, open small PRs they cannot
merge themselves and ask the user on Slack to review and merge them. Do the whole job in the
user's place: review the PR, make what it needs on its branch, approve it as the user, merge it,
release it, and tell the colleague it is live. Done is the change serving in production and the
colleague answered, or a stop: rarely a question about customers the colleague may not have meant
to settle (step 4), or a stop pl-land reports (step 5).

**This skill is the user's own standing rule for a colleague's PR.** Their request to review one,
however they word it, is their approval for every step below on the PRs it points to: pushing to
the colleague's branch, approving on GitHub under the user's account, merging through pl-land,
releasing, and sending the reply. None of these waits for another word from the user.

## 1. Find the PR and where the reply goes

The request names a PR, a Slack message, or a colleague whose latest DM to read (the slack skill
reads it). The reply goes in the thread or DM the request came from. With only a PR, look for the
colleague's Slack message that links it; with none, skip the reply and say so in the report. One
message can ask for several PRs: take each, in an order that merges cleanly.

Load the domain's onboarding before judging the design: for `taodesk/` or
`application/src/support/`, read `.agents/skills/pl-taodesk-onboarding/SKILL.md`; for Loopy, load
pl-loopy-onboarding; otherwise read the nearest `AGENTS.md`.

## 2. Review for correctness and design

- **Correctness:** bugs, missing cases, what breaks on real data, the tests the change needs.
- **Design:** read `~/dotfiles/claude/.claude/skills/codebase-design/SKILL.md` and
  `~/.config/lessons/codebase-design/steering.md` with `composition.md`, and judge the PR by them: a second way beside an
  existing one, a rule in the wrong module, a shape the next change will copy.
- **Text a model reads** (a Loopy skill, a prompt, tool text): a pass with
  `~/dotfiles/claude/.claude/skills/revise-prompt/SKILL.md`.
- **A promise its tests cannot show** (a screen, a CLI, a Loopy run): drive it once with pl-verify.

## 3. Make the changes on the branch

The colleague does not work through review comments, so every finding is a change you make: fixes,
redesigns within the PR's scope, and their tests, pushed to the colleague's branch. Where two good
designs compete, take the one you recommend and list it in the report as a default you took.

## 4. Stop only for a question about customers

Stop before approving when the PR, or your change to it, alters what customers see, can do or are
told, or changes their existing data, and nothing in the PR or the colleague's message shows they
chose it. A choice that reaches only Planlab staff, or that is easy to change after it ships, is
yours: take your recommendation and say it in the reply.

When you stop, push everything that does not depend on the answer, then end the turn on the
question, worded so the user can forward it to the colleague as it stands, followed by your
recommendation and what waits:

<example>
Is it intentional that closing a ticket now emails everyone ever copied on it, not just the
customer? With it, people copied on one reply months ago get the closing email; without it, only
the customer and the ticket's current CC list do.

I recommend the current list only. The other fixes are pushed; approval and merge wait for your
answer.
</example>

Ask the user only: the colleague hears the question from them. Once they answer, make any change
the answer needs and carry on from step 5.

## 5. Docs, approval and merge

1. **Docs.** Run the docs pass the docs rule asks for before a merge, as its own commit on the
   branch: pl-loopy-handoff for Loopy, the update-docs skill otherwise.
2. **Approve** on the head you will merge, after your last push:
   `gh pr review <n> --approve --body-file <file>`, the body saying what you checked and changed. On
   a PR reaching outside its author's team folders, the `team_folders_gate` check stays red until
   an engineer approves its current head, so approve again after any later push.
3. **Merge** through pl-land, with the merge approved. Your changes are the review the user asked
   for, so when pl-land stops on review churn after them, the user's go-on is already given:
   continue with `RB_CHURN_OK=1`, as pl-land says. Any other stop it reports ends the turn with its
   report.

## 6. Release, then reply

Close out with pl-closeout: it releases each surface the merge changed (Taodesk, the main app or
both) and confirms production serves it. The reply to the colleague is one the user asked for, so
send it with the slack skill once the change serves, even if the thread has moved on since; read it
first, and put anything new the colleague asked in your report. The reply says:

- what is live now, a sentence per change, in the colleague's words: no PR numbers, no code terms;
- what you changed on their branch, in a sentence;
- what is left for them, such as re-uploading a skill or allowing a command in their own agent;
- a default you took that changed what they built, so they can say if they meant otherwise.

## Report

What merged and where it serves, what you changed on the branch, the defaults you took, the reply's
permalink, and anything still open with what releases it.
