# The handoff loop's moving parts

`/handoff` writes a brief addressed to the next session's agent;
`/distill-handoffs` reconciles them against the repo — one landed branch's
briefs (the closeout pass, the common post-merge case), the whole folder, or
a question about what moves next. Satellite of
`docs/doc-loop.md` — that doc places both in the session loop; this one says
what a brief hands over and where the machinery lives, which is what you need
before editing any of it.

## Three homes, and the split between them

The loop is split so that staleness cannot misroute a session:

- **`~/dev/brief`** (a separate repo, not stowed) — the `brief` CLI: the
  project-folder scheme, the fenced head grammar, the git/gh join, worktree
  placement, and the pickup pointer. **Read its `CLAUDE.md` before changing
  any surface this repo consumes** — it carries the contracts and the
  consumer rule, and routes to its `docs/` for each domain.
- **`claude/.claude/skills/{handoff,distill-handoffs}/`** (here) — the judgment
  half: what a brief says, when one is earned, what a sweep verdict is. A
  gate in `/handoff` decides up front whether a stop is a full handoff, a
  brief-only stop, or a doc pass with no brief at all. Prose
  only; the mechanism is the CLI (`brief closeout` is the sweep's input,
  `brief delete` its default retirement), and `handoff/SLUG-NAMING.md` is the
  slug contract.
- **`zsh/.config/zsh/git.zsh`** (here) — the `brief()` wrapper and its
  completion. It holds only what a parent shell alone can do: `brief start`
  needs its `cd` to stick, so the wrapper passes `--cd-file` and applies what
  lands there. The binary also works without the wrapper: standalone `start`
  prints a quoted `cd` command. Everything else is a straight exec of
  `~/.local/bin/brief`.

`gwt`, the shared worktree boundary, creates the worktree `brief start`
places and removes it for `brief closeout`'s cleanup commands
(`docs/worktrees.md`).

## The next session's first prompt

`brief start <slug>` places the worktree and copies a pointer to the
clipboard. It gives the invocation and goal, brief path, literal drift
command and pickup gate last. The agent reads the brief itself. Its paths
are repo-relative so they survive the worktree switch. Its prose calls
itself "this brief" because it outlives its filename.

For an [attended session](start-session.md), `start-session --brief <slug>`
opens the agent in that worktree with the full pointer as its first prompt.
For a driven session, use `drive open --brief` or a start note's
`opens: brief <slug>`. Both paths use `brief start --json`, which leaves
the clipboard alone.

The pointer's last line names the **pickup gate** — `build` or `design`,
`claude/.claude/skills/handoff/pickup/` — which fixes the receiving session's
first turn: no edits; a re-grounding written for the user, who picks a brief
up days after writing it; the brief's premises checked against the code;
and the next move named, usually `/consult`. The
[design gate](../claude/.claude/skills/handoff/pickup/design.md) tests the
problem, the approach and any claimed cause against the intended end state.
After time away, the user should be able to decide from section 7 alone.
The [build gate](../claude/.claude/skills/handoff/pickup/build.md) takes
the direction as settled and tests the premises and scope.

`drift`, `show` and `check` accept the pointer's brief path from a checkout of
its project. What each scans, and how little a clean result covers, is the
CLI's own contract: `brief drift -h`, `~/dev/brief/docs/drift.md` for citation
attribution, and `~/dev/brief/docs/brief-format.md` for the claims `check`
accepts.

## The slug is the *next* session's branch

Naming a brief after today's branch files it under work that is already over,
and leaves the next worktree's name to be looked up. Named forward, one token
serves as brief name, branch, worktree dir and PR lookup key. That also closes
the lifecycle: the brief that spawned the session you are in is named for the
branch you are on, so retiring a spent one is a lookup rather than a hunt.
Review posture has no next worktree, so its slug is `review-<branch>`, and
cleanup checks both names. The cold-read test a slug has to pass lives in
`claude/.claude/skills/handoff/SLUG-NAMING.md`.

## Where briefs live

`~/dev/.handoffs/<project>/<slug>.md` — central, outside every worktree, a
sibling of `~/dev/.worktrees`. Living outside the project's own checkouts keeps
one brief visible from every worktree, whatever branch it is on.

A project folder takes one of two shapes, and the folder itself says which.
Flat: `<slug>.md` files and no notes, small enough to read whole. With a root
`README.md`: briefs in domain folders, `<domain>/<slug>.md`, each domain's
README listing its briefs in working order with what each is for, and the root
README what crosses domains; no order spans them (`~/dev/brief/docs/corpus.md`).
Planlab's domains are its onboarding routes. A folder that is a git clone is shared across
machines and teammates (Planlab's is `planlab-ai/handoffs`, cloned at the same
path on the Mac mini): `brief start` pulls it first, and the handoff and sweep
skills end on `brief sync`. Evidence over 256 KB, nested repositories and
briefs `brief check` refuses stay on the machine that made them.

```text
work landed + durable knowledge has an owner → brief delete <slug>
live successor needs a unique passage          → brief retire <slug> --reason "kept: …"
premise died but useful work remains            → rewrite forward, then delete the old brief
```

The kept `.md.done` form is the exception, not the archive. The READMEs name
live briefs and their order; retirement
removes the slug from them in the same change.

**Honesty floor:** a session that taught nothing transferable hands off state
and next move, and nothing else.
