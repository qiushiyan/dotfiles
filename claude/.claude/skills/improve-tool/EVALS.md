# Replay a finding through skill-evals

Use this when a finding reproduces within one headless session, from the
request alone or with one scripted reply. The result has to show the earlier
text failing and the changed text passing, on a case written before the
change.

`~/dev/skill-evals` (private, a clone on each machine: pull before reading
its cases) replays a skill headless against chosen revisions; its README
covers cases, fixtures and commands, including which judge grades by
default. Subscription rollouts run on mini2, where the evals' headless tokens,
fixtures and earlier runs are: from another machine start the run there over
ssh (`ssh mini2`) and collect it with `skill-eval wait`. A judge that cannot authenticate
leaves rows unresolved, not failed: copy the run to a machine with a working
Claude login and regrade it there.

**Disclose.** Rollouts send the fixture's content to Anthropic for the agent
and the default judge, and to OpenAI for a `codex:<model>` judge or a tool
that consults codex. Name them in the pass's disclosure.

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
4. **Calibrate a new case** before spending runs on it: `skill-eval
   calibrate` (a reader arm that may only read, and one rollout at `red`),
   unless reading is the tool's whole method, as in a review. A reader that
   passes, or a `red` that passes, means the case cannot tell the conditions
   apart; make the outcome depend on what reading cannot reach.
5. **Run every case of the tool** at `red` and at the candidate, so each has
   a baseline. Set the run count by how often the failure shows: a mistake
   seen a few times a week needs more than three runs.
6. **Grade with `--judge-passes 3`,** since a regrade can move a check either
   way, with a blind `rank` for quality and `findings` against the whole
   answer key. Read an arm's difference from the baseline by the report's
   interval; one spanning 0 is noise at that many runs. Read whether an arm
   took its treatment from the counts `tool.json` `track` adds.

A question about phrasing, or a skill against none, is a set of arms
(`arms.json`). Every arm set needs a control (`hints`, whose request carries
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

A tool whose value shows only on real work, a finding that needs several of
the user's turns, or a tool with no fixture, replays merged PRs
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
