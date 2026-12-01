---
name: revise-prompt
description: Revise model-facing text that exists. Use when a prompt, skill, CLAUDE.md or tool text misbehaves, needs tightening or a review, or a review finding needs folding in.
---

# Revise model-facing text

Change text a model reads (prompts, skills, `CLAUDE.md`, briefs, snippets, tool text) so its reader does better, growing only by what the fix needs. Most passes polish what a session touched, new text included, with no failure in hand. Failures and review findings enter at `§ Starting from a failure or a finding`. A review asked not to edit runs the house rules' pass and reports in its format, without editing. Text not yet written goes to [`write-prompt`](../write-prompt/SKILL.md).

You are done when every surface in scope has had the pass, each defect is fixed in its owning layer and checked, nothing working breaks, and your report says what changed or that nothing needed to.

Read [`../prompt-engineering/SKILL.md`](../prompt-engineering/SKILL.md) first, plus any companion your surface needs, and run its pass (`## The pass`).

## Fixing

- **Fix each defect in its owning layer.** Code owns what code can do. When the cause is in code, the assembled context, a tool result or the model choice, say so and fix it there, even when the request named only the text; a prompt rule that works around it is not the fix.
- **Rewrite the sentence at fault** rather than adding a rule beside it. Merge conflicting rules into one that says which wins. Rewrite the structure when several findings share one cause.
- **State what goes wrong, not when it went wrong.** Receipts live in `EVIDENCE.md` beside a skill or in the commit message.
- **Pay with a cut for growth** beyond the fact the reader was missing.
- **Choices only the user can make.** Ask before editing when the fix has no clear default, or when a failure's desired behavior is unstated. Otherwise take the likeliest choice, mark it assumed, and list it first in your report.
- **Settle each doubt by its kind:**
  - *False claim or no-op:* verify by reading or running the command.
  - *Behavior defect one headless run can show:* reproduce before editing (`§ Starting from a failure or a finding`, step 3).
  - *Unsure whether the model already does it:* run its eval case without the line, or run a [baseline interview](../prompt-engineering/BASELINE.md).
  - *Other open questions:* brief a read-only [cold reader](../prompt-engineering/COLD-READER.md) with a concrete scenario; after rewriting most of a surface, run its parity read.
- **Prove fixes by reading or behavior cases, never by adding a prose-wording test.** Narrow an existing wording-only test to the contract token a caller depends on, or delete it where the repository's test policy allows. Rerun cases, tests, and callers matching a changed result or error, then run the pass again over what you changed.

## Starting from a failure or a finding

From a failure (a bug report or run that went wrong):

1. **Get it as it happened:** input, model action, and expected action from a transcript or output, not a summary. With only a description, find or produce one real instance.
2. **Find where it first went wrong and which layer owns it.** Check what the model saw: a missing, buried, or contradicted fact; a pulling frame, example, or stake; conflicting rules; or something outside text (assembled context, tool result, code, model choice).
3. **Reproduce before editing,** when one headless run can show it: record the commit and write the case so current text fails. Skills replay through [improve-tool's `EVALS.md`](../improve-tool/EVALS.md) where that is installed, else one headless run on the recorded request; text that code sends to a model replays on that model with the recorded input.
4. **Fix it** (`§ Fixing`), and rerun the failing case before the reruns `§ Fixing` lists.

A review finding is the instance: confirm it holds against the source, then start at step 2.

## Report

Lead with any assumed user choice, then each surface's task sentence. List each finding with its fix, each deliberate keep with its reason, or state nothing needed changing. Say what was verified by running and what only by reading.
