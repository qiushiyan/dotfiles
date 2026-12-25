# Which model does which job

Every default is one line in
[`models.toml`](../scripts/.local/share/dotfiles/models.toml): the exact
release behind each name, and which names consult, review and build. Skills,
snippets and launchers reach it through `models`, so none of them says which
model it uses. `models` alone prints the choices and the flags that open
each one. This page holds what the file cannot: how to pick a builder, why
the choices stand, and how to change one.

A model the user names always wins, for that request.

## When a model arrives, or a job moves

1. **See that every machine can run it.** An edit here is live at once, and
   consults and reviews ask for the exact ID, so an ID that does not answer
   stops them. Run one turn with it on each machine and each account first,
   since headroom may place a session on any of them. An old client can
   refuse a new model with an error that blames the account
   ([Codex](twin.md#codex-config)). `x` follows Claude Code's own `opus`, so
   it moves only when the client knows the new Opus, and until then builds and
   consults run on different releases.
2. **Release.** Change its line under `[voices]`. A model new to the stack
   gets a line of its own; a new Claude one also needs its effort in
   `claude/.claude/settings.json`, beside the old release's while sessions
   still run on it.
3. **Run `models check --fix`.** It updates the settings that must hold an
   exact ID, agent-experiments' included, which you commit in that
   repository. Then it lists what starts each job, including what names no
   model. Fix what it reports. `twin sync dotfiles` carries the change; run
   `models check` on the laptop too, which alone holds iTELL's snippets.
4. **Jobs are a separate decision.** A new release of a model keeps its jobs.
   A new model gets one by evidence. `~/dev/agent-experiments/docs/model-trials.md`
   has the saved cases for each job, what the current models scored on them,
   the cost and what result moves a job. Propose the trial and its cost, and
   run it on the user's yes. Take the result back to them, then change the
   line under `[jobs]` and run step 3 again. Asked to "evaluate" a model, this
   is the step, for every job `models check` lists.
5. **Read this page whole.** The reasons, strengths and costs below were
   measured on particular releases. Correct what the change made false, and
   mark what was not measured again.

One move reaches further than its line. A review also resumes a consultant
who shaped the build and is not the reviewer's own model, so a change to
`consult` changes who takes part in reviews.

## Why the choices stand

- **Consult: Opus and Astra.** They miss different things. Opus asks what
  the change does to people nobody mentioned. Astra audits what the code
  does between steps. On five Planlab designs, one answer each, the two
  covered 42 of the 50 points that mattered, Fable and Astra 37 and Fable
  alone 27 (consult's `EVIDENCE.md`, 2026-12-22).
- **Review: whichever did not build it.** A reviewer that did not build the
  change matters more than which model it is, and the two find different
  defects. Opus reviewing Astra's builds is the less proven half: on four
  past changes it found 10 of 19 known points, Astra 13 and Fable 14
  (review's `EVIDENCE.md`, 2026-12-22). The user accepted it.
- **Strategic review: the same rule,** applied when its tab is opened. Look
  again at what was actually built when the PR is filed; you may switch to
  the other without asking, and say why in the report.
- **UI-heavy work: Opus gives the strategic review, in a fresh session, even
  when Opus built it.** This is the user's standing choice. UI-heavy means
  the change is mainly what a person sees or does on screen. A backend change
  that also touches a card keeps the rule above.
- **A strategic review's fixes** go to the consultant that did not write
  them, one reader. That choice was not replayed.
- **Fable has no job.** It proposes the simplest shape for a new system, so
  name it when that is the question, and check what it says is missing.
- **The driver runs on Opus at medium effort,** which `start-session
  --driver` sets. Replayed on 5.6 at real decisions, it kept unfinished code
  from its merge 6 times in 6 and missed the release hold once
  (agent-experiments, `drive-fork`). Other models were not tried.

## Choosing the builder

Propose one for each task and say why. The user approves builders with the
plan, and a model outside `build` only by name. Start near an even split and
move away from it when the work, the user's preferences or room call for it.
A session you adopt keeps the model it runs on. Leave effort to the launcher
unless the user asks.

These are tendencies from a few mixed batches, on Opus 5.5, and one small
study of 5.6. Let the work in front of you break a tie.

**Opus 5.6**

- Product decisions that have to fit together across several parts of the
  product, and work that needs answers from the user along the way.
- A change that must stay contained, above all where customers rely on what
  is there. It builds what was asked and reports the related bug it left.
- UI and UX improvements and refactors, which is the user's standing choice.
- Reviewing what a change does once it ships: the rollout and rollback
  plan, the screens, text the product's own model reads, and whether the
  evidence supports the claim.
- Worth a second look: it tests what it added and seldom what must keep
  happening around it, so say what that is when you send the build step.
  As a reviewer it can see a blocker and file it as a known limit, so read
  those before the merge. Opus 5.5 also tested settled states more than the
  steps between them, and called work ready beyond what it had verified.

**Astra 6.3**

- Work where an experiment, a reproduction or a measurable target settles
  the design, large builds included: performance, reliability, a hotfix.
- Fixing the cause behind a problem. It also changes related behavior
  nobody asked about, and says so. When the scope is fixed, say that in the
  build step.
- Reviewing what happens between steps: mid-deploy, rollback, a retry, a
  race, and who may see or own each row. Its first verdict comes back fast.
- Worth a second look: each part can be right while its effect on the whole
  release is missed.

**Fable 5.2** is for open-ended design or architecture that neither suits.
When asking for approval, say what it would add.

Severity labels differ between models, so judge a finding by what it showed
and who it reaches.

One clause per session in the plan carries it:

```text
- **2 · sync-cutover**: Astra builds (settled by measurement), <reviewer> reviews. …
- **4 · share-dialog**: Opus builds and reviews (UI-heavy). …
```

## Room

Headroom places each session on the least-loaded account. Before
you post the plan, check that it would not drain one model:

```sh
headroom models     # in the target repository
```

The percentages are the share of a limit already used. `ready` means the
next launch has room, not the whole batch, so count what the plan adds. On
`low`, lean to the other model for new sessions; on `blocked`, use the
other model. `unknown` means stale or unreadable figures, not a refusal.
If room rules out a builder the user approved, ask whether to switch or
wait, and carry on with the rest.

Astra is the scarcer of the two, since Codex has fewer accounts (`room=`
shows the counts). As a rough guide, an Astra build takes 5 to 10 points of
one account's week (one day-long build took about 20), a review 2 to 6, and
a consult about half a point. When Astra is running short, keep it for the
reviews that matter most: name Opus after the `consult-then-build` key, and
its consult asks Opus alone.
