---
name: strategic-review
description: Strategic review of one PR from a fresh session.
disable-model-invocation: true
argument-hint: "[PR number or URL] [optional: the build session's brief, or a question]"
---

# Strategic review of a pull request

Judge the PR independently. Look for missed defects, misleading prompts,
unnecessary handling and simpler designs. Report every issue grounded
in code, minors included. Say what must change before merge and what
would improve it. Stop at the report. Change the PR only when asked to
[fold findings in](#folding-the-findings-in).

## How to work

1. **Intent first.** From a checkout of the PR's repository, run
   `~/dotfiles/claude/.claude/skills/strategic-review/scripts/pr-context.sh
   <pr> <scratchpad>`, then read the linked spec or issue
   and the project's map. For Planlab Loopy or steward changes read
   `.agents/skills/pl-loopy-onboarding/SKILL.md`, the relevant `routes/`
   and linked docs. Invoking onboarding ends the turn, so read it directly.
   Elsewhere follow the onboarding route in the project's `CLAUDE.md`.

   Write two or three sentences on purpose, audience and benefit. Judge
   every finding against that intent. The builder's brief gives leads.
   It can add checks or guide the split in step 3, never narrow the
   lenses or establish a claim. With a session id, now read the build
   via [obelisk](../obelisk/SKILL.md). Check decisions, rejected options
   and measurements against the code. When challenging a decision,
   explain why and whose call it was.
2. **Read the bar** yourself, including applicable standards, in full:
   `~/.agents/skills/strategic-review/BAR.md`.
3. **Review.** A PR too large to read whole in one pass splits into two to
   four broad areas, each read completely by a subagent. Hand each one the
   intent, the context file's path, the area's files and diff base,
   `~/.agents/skills/strategic-review/BAR.md`, and anything you or the brief
   already suspect there.
   When a question that matters is settled only by meeting the change as
   its user does, run that check by
   `~/.agents/skills/strategic-review/USE-CHECK.md`, yourself
   or through a reviewer you hand that file.
   Keep for yourself the read no single area shows: how the change joins the
   existing code, whether it duplicates a mechanism that already exists,
   which reshape would delete a concept, what the next change of the same
   kind would copy, and where earlier review rounds patched the same place
   twice. Await all reviewers' completion notices. A scheduled wakeup
   naming `/strategic-review` starts another review.
4. **Verify before reporting.** Reviewers can sound equally confident
   when wrong. Re-read the cited code for every finding. Report each or
   record why you dropped it. Mark conclusions based on reading alone.

   **Planlab.** Run `pnpm review-engine check <pr>` to refresh CI and
   automated findings. Read any new diff and threads on that head.
   Verify late findings the same way. Leave triage to pl-land.

   Investigate red checks. Report failures unless a rerun or comparison
   with base establishes a flake or baseline failure. In Planlab, when
   only `tests_gate` is red, read its log. “Add the ci label” means tests
   haven't run. “Remove and re-add” needs label repair per pl-land.
   Name pending work in the report and keep going without waiting for CI.
5. **Consult on high-impact fixes.** Skip reports with only local bug
   fixes, test gaps or wording cleanups. Run **one** targeted consult
   only if a verified fix reshapes a module boundary, shared contract, or
   cross-package architecture, reverses a spec'd or user-settled decision,
   or orders a production migration, cutover, or multi-step rollout.

   Unless a voice is named, ask the other model: `codex:gpt-6.3-astra:high`
   from Claude, `claude:claude-opus-5-6` from Codex. Brief it only on
   qualifying findings, proposed fixes and `file:line` citations, asking
   *"Break this fix: what caller, invariant, or rollout ordering does it
   break, and is there a simpler reshape that deletes a concept? Answer in
   <= 400 words citing file:line; do not re-review the rest of the PR."*

   Run from the PR checkout. Keep the absolute `@` reference on
   `resume:` for the fold's `/review`.

   ```sh
   envoy run sr-fix-consult --with <voice> \
     --instructions-file ~/.agents/skills/consult/VOICE.md \
     --prompt-file <scratchpad>/sr-fix-consult.md --timeout-min 15
   envoy collect sr-fix-consult
   ```

   Re-read the code each objection cites, keep what survives, and report
   which fix the consult changed.

## The report

Open with the verdict, then the short list to fix before merge. Then the
findings grouped by lens. Give each one a severity (critical blocks merge,
moderate is fixed before merge, minor is optional) and its class tag from the bar, then where it is
(file:line), the evidence, and how it was confirmed. Give the fix,
including the reshape when one would make the problem disappear, and name the callers and invariants the
fix changes, since a right finding with a wrong fix still ships a defect.
Answer the questions the opening message asks; if one does not fit this
PR, say so and answer the nearest question that does.

**A finding that is the user's to decide says so, and only these are:**
the product's scope or what it does for the person using it, what a
customer is told, a fix that writes or migrates production or customer
data, and a finding against the design's premise or a decision the user
made. Each says what its options change for the person using the product,
with your recommendation or none. A choice between ways of building a fix
is yours: take it and list it as a default you took, so "fold these in" is
the whole answer.

Then two lists, each omitted when empty: **Investigate** and **Known
limits, not built**, one line a case. A check the verdict rests on that
nothing in reach could run leads the report instead, with what running it
would take.

<example>
**Known limits, not built**
- An export started while the same workspace is mid-import reads a half-written
  sheet (`export_job.ts:142`). Imports and exports share one queue per
  workspace, so they never overlap today. Earns a lock when the queue splits.
</example>

Close with what you checked and found correct, so the user knows what the
verdict covers.

## Folding the findings in

**Scope.** In Planlab refresh the head as in step 4 first. Include
verified late findings within scope. “Fold these in” and “fold all in”
cover every recommendation, minors included, plus **Investigate**.
Run each observation before applying `BAR.md` § Earned handling. Keep
blocked checks under Investigate with the blocker and where to run them.
If the verdict depends on one, hold the merge. Build known limits only
when the user names them.

**Fix the cause.** Start with reshapes and deletions that retire whole
findings. Fix remaining instances at their owner, one commit per owner.
Repeat each defect search. Fix all matching instances and explain exclusions.
Apply the bar to new handling. A probe you wrote doesn't count as a caller.
For non-trivial UI or UX follow [emil-design](../emil-design/SKILL.md)'s
Finish route through step 6.

**Test the contract.** Follow the Tests lens. Pin fragile behaviour
and changes a caller depends on at the owning boundary. Extend existing
cases where possible. Break the fix to see each new test fail. For text,
pin only a token a caller depends on. Skip tests for naming and structure.
Delete or rewrite tests the lens flagged.

**Settle the final head.** Run `/review` for substantive fixes, the
[house pass](../prompt-engineering/SKILL.md) for model-facing text and
the project's docs pass. In Planlab run pl-pr Step 5c before pushing.
Push and settle without merging. Judge reviewer findings by the bar.
In Planlab use pl-land through late review and CI (`ci` and `ci:merge`
per After a push). Report the ready SHA or the blocker.

Without push rights or network, say the fold is unpushed and name its
commits.
