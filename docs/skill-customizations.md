# Maintaining customized skills

What each skill we adapted from upstream is for, and what an update must keep.
[`/upgrade-skills`](../.claude/skills/upgrade-skills/SKILL.md) owns how an
update is found, judged and recorded, and reads the entry here first.

- **This document:** each customization's purpose and preservation constraints.
- **The skill's `SKILL.md`:** instructions for doing the work today. Keep
  maintenance history out of the execution path.
- **`.upstream/PINNED.txt`:** the reviewed upstream commit, any hold, and the
  verdicts. Private source contents stay gitignored.
- **`LESSONS.md`:** evidence behind local choices. A past workaround is a
  hypothesis to recheck when its cause changes.

[Agent skills](agent-skills.md) owns installation, sharing, and ownership tiers.

## Obelisk

**Purpose:** retrieve the decisions behind work in Claude Code, Codex and
Antigravity (`agy`). All can be started by hand. Envoy keeps its own
consult and review briefs and outputs, but a manual build has no such
fallback. An engine upgrade must keep recent sessions discoverable for
strategic review. Verify a new prompt by its build ID on an incrementally
updated index. A successful search of older sessions can hide a stalled
import.

The customization earns its place through concrete query examples, a small
working schema, bounded output, and safeguards against mistaking the current
session for independent historical evidence. `scripts/obq` supplies most of
that in code:

- it runs one query on the index of each machine in twin's manifest;
- `obq sql` prints rows as text within a fixed limit;
- the `turns` and `calls` tables hold what was said and what was run, and
  leave out the session asking (`scripts/obq-sql.mjs`).

Upstream's skill knows a single index and teaches JavaScript helpers. Agents
here write SQL in over nine scripts of ten, so the body teaches SQL. Keep those
outcomes when changing the implementation or reorganizing the instructions.
If upstream ships tables like these, drop ours for theirs.
The lessons carry the measurements behind them; do not replace the skill with
the broader upstream tutorial merely because that tutorial is newer.

**Adopt:** verified helper/API corrections, better query examples, retrieval
correctness fixes, and runtime improvements that remove a measured failure.
Broaden host coverage when there is a workflow that needs it. Keep infrequent
details in the upstream references rather than expanding the main procedure.

**Update judgment:** distinguish published documentation from installed CLI
capabilities. After an engine update, recheck the schema and the lessons against
that runtime, retiring workarounds whose failures are fixed. For an identity-resolution
change, check the runtime and self-exclusion behavior before relaxing a guard. A synthetic resolver test
does not establish when Claude has persisted a live tool record. Preserve
the query examples unless evidence shows a better way to achieve their goals.
`obq` leans on engine behaviors an upgrade can change, so an upgrade rechecks
each and runs `tests/test-obq.sh` from a scratch directory: one JSON document
on stdout, exit 1 with `{error}` on a rejected script, and a query script that
can replace the global `sql` (how the tables reach a statement). Then run the
examples in the skill body against the live index.

Sources and receipts: [pin](../claude/.claude/skills/obelisk/.upstream/PINNED.txt),
[lessons](../claude/.claude/skills/obelisk/LESSONS.md).

## Free disk space

Keep [free-disk-space](../claude/.claude/skills/free-disk-space/SKILL.md)
manual. Review new cleanup targets against its
[pin](../claude/.claude/skills/free-disk-space/.upstream/PINNED.txt).
Use the [clean-worktrees audit](../claude/.claude/skills/clean-worktrees/SKILL.md)
and restrict disk cleanup to verified merges. Its draft can include inactive
unmerged checkouts. The runner keeps branches and skips the merge check.

Preserve both APFS caveats. Clones share
blocks, so rank build output separately. Local snapshots can delay the
space returning to `df`.

## Tailwind best practices

**Purpose:** retain the owner's condensed, workflow-optimized skill derived
from the purchased `tailwindcss/insiders` rules. The original rules are a
comparison baseline, not a second invokable skill.

**Adopt:** relevant correctness fixes, utility changes, and useful guidance
that fits the current skill's concise structure. Keep the adaptation and its
invocation policy; do not restore the entire upstream document by default.
There is no recorded rationale for every condensation, so a missing upstream
paragraph alone is not evidence that a rule was intentionally rejected.

**Update judgment:** inspect the upstream delta and its relevance to the
adapted body. Preserve private upstream contents outside tracked files; track
only the pin and review decisions. The existing adapted body is tracked in
this public repo; changing its publication or Git history is a separate task.

Sources and receipts: [pin](../claude/.claude/skills/tailwind-best-practices/.upstream/PINNED.txt),
[lessons](../claude/.claude/skills/tailwind-best-practices/LESSONS.md).

## The writing rulebook and its upstream reference

`prompt-engineering` and the procedures that read it, `write-prompt` and
`revise-prompt`, are locally authored, with selected rules absorbed from the
managed `writing-for-agents` skill. They are not a verbatim fork. Their
purpose is one coherent rulebook for model-facing text, shaped by our
measured usage.

Do not create a second authoritative writing guide. `writing-for-agents` is
installed and never edited, so what an update adds is only what the rulebook
has not judged yet. Put each changed passage in one of three places:

1. **Graduate** a general writing rule that is new or sharper than ours.
   Rewrite it into the section it belongs to (a house rule, a companion file,
   or a step of `write-prompt` or `revise-prompt`), never pasted, then run the
   rulebook's pass on what changed.
2. **Mechanics** (frontmatter, invocation, routers) need nothing:
   `SKILL-MECHANICS.md` is read directly.
3. **Covered or rejected:** already carried, or against a measured lesson or an
   owner decision. One line says which, so the next review does not repeat it.

Record the verdicts and the new folder hash in the rulebook's
[evidence log](../claude/.claude/skills/prompt-engineering/EVIDENCE.md), and
commit the installed update apart from the rulebook's change. Every other
mention of `writing-for-agents` in this repo should name `SKILL-MECHANICS.md`
or an ownership rule; one that sends a reader to it for a general rule is a
pointer the fold missed.

**Another author's writing guide** (a gist, someone's fork) goes through the
same three, once, instead of being installed beside the rulebook. Test a
candidate whose value is a claim about what agents do before it graduates; the
agent-prose entry (2026-11-05) is the worked example.

## Test audit

**Purpose:** audit tests by the owner's own test philosophy,
`lessons/.config/lessons/testing/test-quality.md`, in any project. Upstream
is OpenClaw's skill, written for that repo. The local skill keeps its
workflow (marks, retention bar, candidate evidence, the campaign) and drops
its OpenClaw commands and vocabulary. Its patterns that the lesson lacked
moved into the lesson, which stays the one home for the philosophy;
strategic-review reads the lesson directly rather than this skill.

**Preserve:** the lesson as the standard, and the risk map as the first
step: fragile wiring no test guards is the half of "tests too literal" that
coverage hides, and in graded Planlab PRs it was the costlier half
(`claude/.claude/skills/strategic-review/EVIDENCE.md`).

**Adopt:** new low-value patterns, retention cases and campaign lessons,
written into the lesson or this skill's structure. **Leave upstream:**
OpenClaw scripts, lanes and PR tooling.

Sources: [pin](../claude/.claude/skills/test-audit/.upstream/PINNED.txt).

## Lessons

**Purpose:** `lessons/.config/lessons/` holds the owner's methodology docs that
consult, review and design-stage snippets hand to an agent. `codebase-design/`
and `testing/` are forked from mattpocock/skills (codebase-design, tdd,
improve-codebase-architecture) and consolidated, one home per concept, for
headless readers. `claude/.claude/skills/codebase-design/SKILL.md` is an owned
short page (unpinned from `.skill-lock.json`) that stands on its own for design
and build work and names when each lesson in
`lessons/.config/lessons/codebase-design/` is worth opening. Strategic
reviews, review voices and specs name `steering.md` and `composition.md` themselves. Upstream
methodology updates flow through `.upstream/PINNED.txt` alone rather than a
duplicate managed skill copy.

**Preserve:** the named terms consumers cite (the deletion test, the
two-adapter rule, the five test shapes), each lesson's bar, and the local
choices upstream does not share, such as the refactor step inside a slice.

**Adopt:** methodology corrections and new criteria. **Leave upstream:**
interaction model, tool wording and report formats. The pin and each reviewed
delta's verdicts are in
[`.upstream/PINNED.txt`](../lessons/.config/lessons/.upstream/PINNED.txt).

## Adding another customization

Before treating another skill as a maintained fork, record its purpose, what
must survive updates, the changes worth adopting, and the evidence needed to
retire its local workarounds. Add `.upstream/PINNED.txt`, opening with the
`Upstream: <owner>/<repo> <path> @ <commit>` line the check reads, and link any
lessons. When the
owner's intent is unknown, say what is evidenced and what remains unknown;
do not manufacture a rationale from the diff.
