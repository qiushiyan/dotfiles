# Clean up

Remove what the branch started, once the closeout no longer needs it:

- a lane the worktree runs (`lane down` from the worktree), a `tailscale
  serve` it opened, and containers or rig resources named after the branch;
- the PR's remote branch on `origin` (the check's `git push origin … --delete`
  command) and local branches whose commits are all in the merge: empty
  `git log <PR head>..<branch>` says so;
- the worktree, last, by the sweep's step 6
  (`~/.claude/skills/distill-handoffs/SKILL.md` § Closeout), holds included.

Changes this session did not make, such as an uncommitted file or newer
commits on the remote branch, are someone else's: leave them, and say what
is there.
