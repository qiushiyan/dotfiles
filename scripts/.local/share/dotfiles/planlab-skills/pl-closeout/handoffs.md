# Handoffs

Run the brief sweep's closeout, `~/.claude/skills/distill-handoffs/SKILL.md`
§ Closeout steps 1 to 5, on the PR's head branch. Apply its verdicts as its
§ What waits allows, and report each with its undo, naming the commit `brief
sync` printed as published: `git -C <folder> revert <sha>` undoes the sweep,
`git -C <folder> checkout <sha>^ -- <brief>` one brief. Loopy's two brief
readings are in [domains/loopy.md](domains/loopy.md).

When the merge leaves accepted work that no brief holds, write one without
asking, by the repository's handoff guide
(`.agents/skills/pl-loopy-handoff/HANDOFF.md` for Loopy,
`~/.claude/skills/handoff/SKILL.md` otherwise); the user redoes one they
would have written differently.

The report's "what to start next" is the sweep's step 7. On a live initiative
with milestones left, say beside it whether this session was sent
`next-milestone` (the docs pass's own review of the next milestone does not
count); where it was not, that step comes first, ahead of the planned brief.
