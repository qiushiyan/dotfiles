# Planlab overlay design and maintenance

A Loopy brief may sit for a week before pickup. A different model may then
review the change with none of the builder's conversation. Both need to
know what the owner is trying to protect. A reviewer should be free to
question the architecture and still know when a dormant client is outside
scope.

**The test is whether each session independently makes the right decisions.**
Give each the owner's scope, authorization boundaries and workflow defaults.
Keep the team's conventions on the branch that owns them. Let the review
brief supply the question and the reader's authority. A personal workspace
grant never gives a read-only reviewer permission to write.

Go to [the next review](#run-the-next-review) to revisit the prompt library,
[setup](planlab.md#changing-it) to edit or activate it,
[the 31 December review](2026-12-31-planlab-overlay.md) for the latest changes
and [the 15 December evidence](2026-12-15-planlab-overlay.md) for the original
measurements and limitations.

## What earns space at startup?

- **A decision the agent must make before looking anything up.** Keep who
  can authorize a write, when to stop, and what the owner wants excluded.
  Let a lookup supply account numbers, command syntax and release details.
  If a fact binds every engineer, propose a change to the owning team guide.
  A personal exception belongs here. Private details stay outside dotfiles.
- **A route the agent must recognise.** A description earns its cost when
  ordinary language should trigger the skill. A named dependency needs to
  load reliably. A rare task the owner explicitly invokes can stay manual.
  Hide a skill entirely only when even manual discovery is unwanted.
  A freeze also needs a written scope rule so a reviewer knows what to skip.
- **Independent judgement.** A pickup and a strategic review can read the
  same guidance for different reasons. Before trimming a gate, compare the
  design risks and user decisions surfaced on the same brief. A short reply
  alone says little about the quality of the investigation.

## Why this architecture?

Keep one set of Markdown rules in dotfiles. Read them at launch so the
next session sees an edit without a generation step. Render for the
checkout where the agent will work, including when Envoy starts elsewhere.
Stage each version separately so concurrent sessions cannot overwrite
each other's context. A resume may still carry previous instructions.
Test a changed rule in a fresh session first.

| Alternative | What it would simplify | Why we chose differently and when to reconsider |
|---|---|---|
| Gitignored Claude rules per checkout | Native loading is enough for additive text. We use it for private parent memory. | A new worktree would need its own local rules. Text alone cannot hide conflicting sections or change skill visibility. Prefer native rules if the need becomes purely additive and reaches every relevant launch. |
| Generate a single skills list at dotfiles sync | Less work at startup | Branches have different guides and skill sets. A new skill could stay visible until the next sync. Rewriting one settings file on each launch lets concurrent branches overwrite each other's choices. Revisit if native discovery supports branch-local defaults. |
| Install personal skills globally and hide them elsewhere | One registration for all projects | A global disable can follow a skill into Codex through skill sync. Use project-local discovery or file paths until visibility can be scoped independently. |
| Give every client a replacement guide | Identical input text | Replacing Codex project instructions competes with nested guides for space. Claude can filter selected passages while Codex and Neon keep native discovery. Revisit if tests show a shared instruction consistently winning over an owner exception. |
| Put registration in Drive, Headroom or reviewer briefs | One integration for callers of that tool | Drive can adopt an existing session. Account routing misses single-account launches. Briefs miss direct work and can archive private rules. The resolved checkout works for all three roles. Revisit Envoy integration if callers regularly bypass the launch environment. |
| Publish a standalone engine | Independent releases and reuse | Dotfiles keeps policy, tests and launchers together. A second installation introduces version skew. Extract when another project needs the mechanism or another consumer needs independent releases. |

## What can differ across clients?

The team source is Planlab's `AGENTS.md` and `.agents/skills/`. Claude
receives a filtered guide, owner rules and selected skill descriptions.
Its [name-only skills](https://code.claude.com/docs/en/skills#override-skill-visibility-from-settings)
remain callable. Codex and Neon read the native guide plus the same owner
rules and pointers to the personal skills. A command can appear in a
picker while remaining unavailable to the model.

The exceptions matter. Claude removes conflicting tracking and sharing
defaults and omits a few area pointers. Inspect those cuts when expanding
scope. The nearest scoped guide still governs an edit. On other clients
test which instruction wins when both are present. A visible skill for a
frozen product is harmless only if the session respects the freeze.

## Run the next review

Start here after a team toolkit change, a failed pickup, a new domain or a
change in what the owner delegates. A single broken route can be fixed
directly. For a broader review use the personal `improve-tool` skill with
the previous dated evidence as a baseline.

1. **Find what changed.** In Planlab compare the current development branch
   with the revision in the last review. Inspect changed guides, skill
   descriptions, invocation rules, callers and hooks. Include a worktree
   the owner actually uses. Check PRs and Bench for the purpose of the
   changes. A renamed skill can leave an old caller pointing nowhere.

   ```sh
   git log --oneline "${baseline:?Set baseline to the last reviewed Planlab revision}..HEAD" -- \
     AGENTS.md ':(glob)**/AGENTS.md' .agents .claude .codex .tabtype.toml
   planlab-overlay --show
   ```

2. **Compare real sessions.** Use Obelisk to pair a failed or corrected
   pickup with a nearby success. Include a separate review and a resume.
   Look for denied skill calls, manual file reads, repeated user directions
   and findings the owner dismissed. Count opportunities as well as calls.
   A hidden skill can have zero successful calls because it was unreachable.
3. **Interview only where evidence runs out.** Ask whether the example was
   a one-off, whether ownership is changing, and whether a plain-language
   request should trigger the workflow. Ask what a reviewer should flag,
   what to leave alone and which actions need approval. Preserve settled
   answers unless the owner or new evidence reopens them.
4. **Follow one request through release.** For a new or frozen domain,
   trace an ordinary request from the scoped guide through its entry skill,
   dependencies, independent review and merge. Check these together under
   `scripts/.local/share/dotfiles/` and [preview the result](planlab.md#changing-it).

   - In `planlab-rules/`, state the scope for builders and reviewers. Remove
     exceptions the team has resolved.
   - In `planlab-overlay.toml`, check omitted guide pointers and skill
     visibility. Promote the entry skill if recognition matters. Before
     demoting a dependency, replay a caller and verify its file route.
   - Check the [closeout path map](../scripts/.local/share/dotfiles/planlab-skills/pl-closeout/scripts/closeout_check.py)
     and the matching [domain note](../scripts/.local/share/dotfiles/planlab-skills/pl-closeout/domains/).
     Test representative paths, including a change shared with an active
     domain. A change in visibility never grants release permission.
5. **Prove the change and record why.** Run the checks below. Record the
   revision, examples, owner decisions, counterexamples and remaining
   uncertainty in a dated note. Link it here. Change this design only when
   a principle or tradeoff changes. Keep private text and session records
   out of the public repository.

## Check independent sessions

In dotfiles run `make test T="planlab_overlay closeout_check account-launchers"`.
Then test the decision that prompted the change.

- **Scope or policy.** Write the expected decisions from the current rules
  first. Pair an excluded area with a real regression in an active caller.
  Include an approval boundary, a shared team convention and a case whose
  outcome should stay unchanged. Ask what to do without naming the rules.
- **Skill visibility.** Try an ordinary request that should find the skill,
  then an explicit read-only invocation. A listed skill may fail to load.
- **Delivery.** Give every provider the same brief in a linked worktree,
  directly and through Envoy with its ordinary consultant role. Start fresh
  and forbid lookups for this check. Resume the reviewers and confirm the
  role and policy still hold. Start a separate job with the same role
  outside Planlab. The role should survive and the owner policy stay out.

A preview checks intent. Check the launch directory, account trust and
delivered instructions when available. Envoy's standing-file digest covers
the role alone. If a rule is absent, inspect [activation](planlab.md#changing-it).
If present but ignored, check competing instructions and replay the case.
Compare token counts within a client after those decisions hold.
