# Replay a finding through agent-experiments

Start in `~/dev/agent-experiments` on mini2. Pull before reading cases. Follow
`~/dev/agent-experiments/docs/experiments.md` for study design and recovery. Write
the regression case before editing. Preserve the failure the user cares
about even if the first check misses it.

Try a new measure on saved outputs (§ Inspect saved work in the guide)
or a small pilot. A decisive regression test needs no pilot. Preserve surprises
outside the key, keep original scores and use fresh episodes for confirmation.

Preview with `./agent-experiments plan TOOL --arm A --arm B --case X --case Y -n 1`.
Offer the everyday worker and a common judge from another family. Agree on
scope and models before spending, including calibration. Show session and
grade counts and providers receiving private content, including nested calls.
Carry agreed choices through retries. Ask before expanding scope or changing
models. To freeze the agreed plan, repeat the preview with
`--model WORKER --judge JUDGE --out DIR` in an empty destination.
Record criteria, regressions and stopping rule in `DIR/protocol.md`.
Launch with `./agent-experiments run --plan DIR`.

## A finding becomes a case first

1. **Record the commit** the skill is at before editing; that sha is the
   case's `red`.
2. **Write the case:** the request, the source session, and what passes and
   fails, stated as things a transcript shows. Include the outcome, so a run
   cannot pass on process alone. If a case already tests the behavior,
   tighten it; a case that passed the failure you found is itself a finding.
3. **Edit a copy or a worktree,** which keeps a candidate out of live
   sessions until it passes, and pass its directory as the revision.
   `WORKTREE` is the skill in the checkout `tool.json` names.
4. **Check that the case can discriminate.** For a task requiring action,
   `./agent-experiments calibrate TOOL --case X --model WORKER --judge JUDGE`
   runs a reader and a reference rollout. If reading suffices, check the
   outcome. If `red` passes, the failure may be intermittent. For a review,
   reading is the job. Use a hinted control instead.
5. **Check for regressions.** Propose every case at `red` and at the
   candidate. Set the draw count by how often the failure appears.
   Report fresh evidence separately from cases that shaped the check.
6. **Read the results.** Use `report RUN --json` for coverage and current
   grades. For a consult, trace the reply from the tracked exchange
   into the final fix. An interval spanning zero leaves direction uncertain.
   Use blind `rank` for quality or `findings` for the whole answer key
   when those would change the decision. Both take `--judge JUDGE`.

A question about phrasing, or a skill against none, is a set of arms
(`arms.json`). Use a control for skill corrections (`hints`, whose request carries
`## Control`, naming where the outcome lives) so zeros distinguish missed
outcomes from a broken rig. Keep case answers distinct from code examples in
the tested skill, or blind ranking measures example-echoing rather than
generalization. Test across model families when disposition (copying neighbours
and prose vs reading widely and widening edits) can outweigh prompt or shape.

## Reading the result

- **Evidence for the edit:** the earlier revision fails, the edit passes, and no
  passing case regresses. Report per-case counts, not one verdict.
- **Earlier revision passes too:** the harness did not reproduce the mistake at
  this run count; say so rather than claiming gain. When binary checks saturate
  (~100-file synthetic repos saturate both correctness and cold-session joins),
  blind `rank` breaks ties but measures rubric conformity by the same model
  families, not proven real-repo outcomes. A rule becomes a deletion candidate
  once enough runs and live history show the model no longer makes the mistake.
- **Deleting a rule:** replay without it; compare cost as well as verdicts,
  since a rule can stop guarding correctness and still save a round.
- **After a model upgrade:** rerun at HEAD to see which rules the new model
  still needs.

After committing, set the case's `green` to the commit.

## Work that one session cannot show

Use `## If it asks` for a conditional reply and `## Then` for a follow-up.
For a defect only real work can show, replay a merged PR
(`docs/pr-replay.md` in the repo: the answer key, a fixture recipe, the
case, arms). A tool judged on a session's first reply replays that turn
(`docs/turn-replay.md`). The replay head is
the commit the PR was at when the tool was asked for. The answer key is what
its reviews, bots, CI, and later fixes found at that head; mark which defects
the stack can reach.

A replay that needs the project's running stack runs on the owner's machine,
beside their other sessions. An old head's tooling meets today's shared
state there: its cleanup can take another checkout's resources for orphans,
and an agent blocked by a format it cannot read routes around the block. So
give the live tool a read-only `preflight.check` that refuses while shared
state looks like the replay's own, and a `forbid` list denying the commands
that redirect or destroy it.
