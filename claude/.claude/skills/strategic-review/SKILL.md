---
name: strategic-review
description: Strategic review of one PR from a fresh session.
disable-model-invocation: true
argument-hint: "[PR number or URL] [optional: the build session's brief, or a question]"
---

# Strategic review of a pull request

Review the PR fresh, outside the builder's framing. Look for missed defects,
misleading prompts, handling added without a case and simpler designs.
Report every problem grounded in code, minors included. Say what's ready,
what must change before merge and what would improve it. Leave the PR and its code unchanged
until the user asks you to [fold findings in](#folding-the-findings-in).

## How to work

1. **Intent first.** From a checkout of the PR's repository, run
   `~/dotfiles/claude/.claude/skills/strategic-review/scripts/pr-context.sh
   <pr> <scratchpad>`, then read the spec or issue the PR links. Investigate red
   checks. In Planlab, `tests_gate` alone saying “Add the ci label” in
   this head's log means CI is deferred, still owed. “Remove and re-add”
   needs repair per pl-land. Report other failures unless a rerun or
   comparison with base establishes a flake or baseline failure.
   Then read the project's map of the area the PR touches.
   In Planlab (`planlab-ai/main`), a PR touching Loopy or the steward reads
   `.agents/skills/pl-loopy-onboarding/` as a map, without invoking it,
   since onboarding ends its turn on a first reply: its `SKILL.md`, the
   `routes/` files the PR's files and goal touch, and the docs they point
   to. Elsewhere, use the onboarding route the project's `CLAUDE.md`
   names, if any. Then write down, in two or three sentences, what the
   change is for, what a user gets from it, and who meets it. Every
   finding is judged against that statement. The rest of the opening
   message is usually the build session's brief: its leads on where your
   extra effort goes. It can add a check or change how step 3 divides the
   PR; it never narrows the lenses, and nothing in it shows that something
   holds. When a session id is provided, read that session with obelisk
   (`~/dotfiles/claude/.claude/skills/obelisk/SKILL.md`) after writing
   the intent, for the reasons behind the diff: the user's calls, rejected
   alternatives, what was measured. Judge each as critically as the code,
   since the session argued for what it built; a finding against one
   rebuts it and says whose call it was.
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
4. **Verify before reporting.** In Planlab, refresh automated reviews and
   threads against the current PR head now and again before folding. Read
   any changed diff. Account for pending work without waiting for CI.
   Recheck each finding against the code, including new bot findings.
   Report it or record why you dropped it. Mark reading-only evidence.
5. **Consult on high-impact fixes.** Skip reports with only local bug
   fixes, test gaps or wording cleanups. Run **one** targeted consult
   only if a verified fix reshapes a module boundary, shared contract, or
   cross-package architecture, reverses a spec'd or user-settled decision,
   or orders a production migration, cutover, or multi-step rollout.

   Default to Fable. Use `codex:gpt-6.3-astra:high` when another voice is named.
   Brief it only on qualifying findings, proposed fixes and `file:line`
   citations, asking *"Break this fix: what caller,
   invariant, or rollout ordering does it break, and is there a simpler
   reshape that deletes a concept? Answer in <= 400 words citing file:line;
   do not re-review the rest of the PR."*

   Run from the PR checkout. Keep the absolute `@` reference on
   `resume:` for the fold's `/review`.

   ```sh
   envoy run sr-fix-consult --with claude:claude-fable-5-2 \
     --instructions-file ~/.agents/skills/consult/VOICE.md \
     --prompt-file <scratchpad>/sr-fix-consult.md --timeout-min 15
   envoy collect sr-fix-consult
   ```

   Re-read cited code for any objection that returns, keep what survives,
   and note in the report which fix the consult changed.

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

In Planlab repeat step 4's refresh first. Include newly verified findings
within the user's scope.

When the user folds the findings in, build them as one change rather than
a patch per finding. Land the reshapes and the deletions first, since
they make some findings disappear, then fix each
remaining finding at the code that owns it, covering every instance the
finding lists, one commit per owner. A fix for a kind ends by re-running
its finding's search: fix each hit the kind covers, and report the rest
with why each stays. "Fold
these in" and "fold all in" cover every finding you have a recommendation on,
minors included, since a later session rediscovers what is left, and the
investigate list: run each item's observation first, then reapply
`BAR.md` § Earned handling to decide which to build and which stay known
limits. An item nothing in reach could run stays under investigate, with what
stopped it and where it can run, such as staging or a real device; one the
verdict rests on holds the merge. The known limits
stay unbuilt unless the user names one; that a fix is cheap does not earn
it a place. Findings on a non-trivial UI or UX change are built by
`emil-design`'s Finish route
(`~/dotfiles/claude/.claude/skills/emil-design/SKILL.md`), closing on its
step 6.

Tests follow the Tests lens, not the finding list: pin the fragile
behaviours it named, and any fix that changes what a caller depends on, at
the owning boundary, extending an existing case where one fits. Break the
fixed line and watch each new test go red before trusting it. A fix to
text a model or user reads is pinned, if at all, by the token that
carries its contract rather than the sentence; a finding about naming or
structure gets no test of its own. Delete or rewrite the tests the lens
marked.

Apply `BAR.md` § Earned handling to new handling. A probe you built
doesn't count as a caller. Run `/review` for substantive fixes, the
[house pass](../prompt-engineering/SKILL.md) for model-facing text, then
the project's docs pass. In Planlab run pl-pr Step 5c preflight.
Push and settle without merging. In Planlab use pl-land through late
reviews and CI on the final head (`ci` and `ci:merge` per After a push). Judge reviewer
findings by the bar. Merge remains a separate step.
Without push rights or network, say the fold is unpushed and name its
commits.
