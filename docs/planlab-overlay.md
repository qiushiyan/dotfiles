# Personal Planlab context

A reviewer who knows only the repository can quite reasonably ask for work
on a dormant product. The owner keeps those decisions in one place for
planning, building, reviewing and closing out. An independent reader still
gets to challenge the design. The checkout selects the policy even when
the caller supplies no reviewer instructions.

For edits and activation see [Planlab setup](planlab.md#changing-it).
For the measurements and rerun criteria see the
[delivery checks](2026-12-15-planlab-overlay.md).

## Why render at launch?

Claude's [personal project memory](https://code.claude.com/docs/en/memory)
is enough for additive instructions. The private file above main and its
link above linked worktrees do just that. A gitignored rule inside one
checkout stays there when a new worktree opens. External rule imports can
also require interactive approval. Keep tracked owner preferences as Markdown
that every client can consume, including clients that would read an
`@` import literally.

| Choice | What it buys | What would change the decision |
|---|---|---|
| Keep a small renderer in dotfiles | The next launch reads edits directly. The same checkout owns the rules, launchers, tests and personal skills. | Extract a tool if other repositories need the same mechanism or it must ship independently. A separate install would have to stay compatible with policy edits. |
| Generate Claude's native settings per launch | Each worktree gets its own exact skill names and guide. Parallel branches never rewrite the same user settings. | A native way to express discovery defaults for new skills and attach private project skills across worktrees could replace this. One list at dotfiles sync misses branch-only and newly pulled skills. |
| Keep targeted cuts in the team guide | The user's opt-outs need no reconciliation with contradictory team defaults in Claude. Read the rest from the current branch. | Drop a cut when the team removes the conflict. A small saving alone does not justify hiding changing guidance. Check unmatched cuts on older branches. |
| Use Envoy's provider command prefixes | The child already runs in the resolved checkout. A job with no standing file gets the same policy as one using the consultant voice. | Consider a generic Envoy integration if managed calls start bypassing the environment, or if a provider stops composing its native rules with the standing file. |

Drive starts the same launchers as the user. Adopting a conversation can
happen after the first prompt, too late to control startup. Headroom chooses
an account. A single Antigravity account needs no placement. Neither tool
needs knowledge of Planlab. Review and consult skills own the question and
the reader's role. Keep the owner's policy out of their briefs and out of
Envoy's archived standing instructions.

## Decide what to load

- Keep an instruction at startup if the session needs it before acting and
  the repository cannot supply it. Put command syntax and account details
  behind a lookup. Keep authorization boundaries and the distinction between
  picking a target and having permission to write there.
- Give Claude descriptions for work it must recognise from ordinary language.
  Use [name-only visibility](https://code.claude.com/docs/en/skills#override-skill-visibility-from-settings)
  when another workflow names the skill. A manual-only skill can still be
  typed but an agent cannot invoke it. Before hiding a dependency, verify a
  file route or keep it callable. A skill may restrict its own invocation.
- Keep the personal skills in Claude's added directory. Global registration
  and a global disable would affect other repositories and Codex skill sync.
  Codex and agy keep native team discovery and get the personal skills by path.
  Test the decision they make when both local and shared text are present.
- Keep pickup and review independent. Identical text read in both sessions
  can support an independent check. A shorter answer or fewer input tokens
  alone does not establish that the same design risks were caught.

## Delivery boundaries

Claude's personal rules and filtered guide supplement the conversation's
standing instructions. The additional directory also makes the personal
skills discoverable. Codex's trusted startup hook adds text without replacing
the consultant's developer instructions. Antigravity receives a directory
identified by its contents, outside dotfiles, alongside any Envoy rules
directory. Two simultaneous launches can then use different rules.
Both clients with staged directories age out unused entries after two weeks.

Check the actual launch when diagnosing an omission. A preview shows intended
input. Envoy's recorded prefix identifies the launcher, and its instruction
digest covers the caller's standing text alone. Native project context can
change between launches. Start a fresh conversation after a material policy
change, especially before relying on a new restriction. An adopted or resumed
conversation can still carry earlier instructions.
