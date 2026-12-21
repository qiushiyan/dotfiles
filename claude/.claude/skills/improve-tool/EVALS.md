# Replay a finding through agent-experiments

**Name the decision first.** What did the user need, what went wrong,
and what would a successful alternative let them do? Identify the evidence
that would change your recommendation. For a reproducible failure, write
the case before editing.

**Saved work may settle it.** Look in `~/dev/agent-experiments` before
planning a run:

- **Could a passing check miss a failure?** Break one thing on purpose and
  confirm the break reached the check. `docs/2026-12-12-downstream.md` § When
  a check passes shows two plausible checks making opposite errors.
- **Did the grade capture what mattered?** `docs/experiments.md` § Inspect
  saved work pairs old results. Follow the answer into its next use.
- **Who had to get something right next?** The same downstream study compares
  what a fresh reader kept from a handoff, tests a review's final fix against
  its own objection, and breaks a project after someone else changed it.

Name what a result came from: real history, a replay or a synthetic task.

## 1. Capture the failure

Work in `~/dev/agent-experiments` on mini2. Pull before reading cases.
Paths below are relative to that checkout.

Record the source session, original request and observable outcome in
`cases/TOOL/`. For a skill fix, record the pre-edit commit as `red`.
Tighten an existing case if it passed the failure. Keep the original
failure visible even if your first check misses it.

- **A first reply** needs the information available at that turn. Use
  `docs/turn-replay.md` to decide which later corrections were knowable.
- **A review** needs the head the reviewer saw. Use `docs/pr-replay.md`
  to separate reachable defects from hindsight.
- **A later action** may need a conditional reply (`## If it asks`), a
  follow-up (`## Then`), or a probe of the resulting artifact.

The case is ready when you can point to what would fail the original
answer and pass a different valid solution. Keep answers out of examples
in the skill under test.

## 2. Choose the comparison

If the task needs the owner’s [running stack](#when-a-replay-needs-a-running-stack),
check isolation before any pilot or calibration. Edit a copy or worktree
to keep the candidate out of live sessions.
Inspect `./agent-experiments list TOOL` and the suite’s files before choosing.

| Question | Selection for `./agent-experiments plan TOOL` |
|---|---|
| Does each case distinguish its original failure from its fix? | `--admit` uses each case’s `red` and `green` (defaults to `WORKTREE`). Cases without `red` are skipped. |
| Does this candidate improve on one baseline across cases? | Repeat `--rev` for the commit and candidate directory. `WORKTREE` reads the checkout named in `tool.json`. |
| Does wording, a hint or the presence of a skill matter? | Repeat `--arm` for conditions defined in `arms.json`. Use `"skill": "none"` for a no-skill arm. Project skills require arms. |
| How do workers compare on an unassisted task? | For a suite with no skill, omit the skill selectors. Compare workers with repeated `--model`. |

For an action task, `calibrate` compares a reader with a reference rollout.
If reading alone passes, check that the case requires the action. For a
review, reading is the job. Give a hinted control the decisive fact in
`## Control`. If it fails, inspect the fixture, evidence and judge first.

## 3. Run only what could settle the decision

Follow `docs/experiments.md` for saved work, offline previews, user agreement
before spending (including calibration and nested calls), launch and recovery.
Propose the affected cases and passing cases at risk. Choose repeats by
how often the failure appears. Include another model family when its
behavior could reverse the result.

## 4. Decide what the comparison supports

Check coverage with `./agent-experiments report RUN --json`. Break counts
down by case and separate fresh tasks from those that shaped the check.

- **Baseline fails, candidate passes.** Check for regressions on passing
  cases before recommending the edit. Record a committed fix as `green`
  on the case for that regression.
- **Both pass.** The failure did not recur at this sample size. For a
  possible deletion, compare cost as well as quality with the rule removed.
  Check live history too. After a model upgrade, retest at HEAD.
- **Both fail.** Trace the first missed requirement. A failed control
  leaves the comparison unresolved until you can explain it.
- **Results disagree.** Trace which cases drive the difference. An interval
  spanning zero leaves direction uncertain. For advice, follow the tracked
  exchange into the final fix. Blind ranking measures preferences under a
  rubric. Check the downstream outcome separately.

## When a replay needs a running stack

Live tools share the owner’s home. Old cleanup scripts can mistake another
checkout’s resources for orphans. Before launch, give the tool a read-only
`preflight.check` that refuses ambiguous shared state and a `forbid` list
blocking destructive commands and redirects around them. Verify the owner’s
state survives setup and teardown.
