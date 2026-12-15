# Planlab overlay delivery checks, 15 December 2026

[Design and decision criteria](planlab-overlay.md)

## What determined the design

- Eight Claude sessions from 7–15 December tried to load the UI skill and
  hit a visibility override. The skill was introduced after the keep list
  was tuned. A low invocation count can mean a broken route.
- Of 54 linked worktrees on one machine, 48 had a different skill inventory
  from main and 42 had different root guidance. Applying main's overrides
  would miss three older skills in 17 worktrees. Eight skill files arrived
  on the development branch since 3 December.
- In the sampled main checkout, the old guide cuts saved 1,550 characters.
  Descriptions hidden by the previous policy accounted for about 42,000
  source characters before the client's own limits. These are not billed
  tokens or a measured saving per turn.
- Across 221 sessions with a current-card lookup, 250 of 264 calls reported
  no bound task. The owner retained overlap search before substantive edits
  and reserved current-card checks for resumes and relevant cards. The
  count says nothing about how often search prevented duplicate work.
- In ten Claude pickups, median input grew by about 194k tokens before the
  first report. Identical long lines repeated in the same session accounted
  for about 1% of tool-result characters. That measure misses paraphrases.
  Keep the pickup gates. Test reading breadth against resulting designs
  before cutting onboarding.

## Live comparison on mini2

Claude Code 2.1.347, Codex 0.177.4 and agy 1.5.21. Short synthetic prompts
asked for decisions without tools. No customer examples, production actions
or automatic judges.

1. Before the change, an Envoy fan-out with the ordinary consultant voice
   left Fable without the personal Bench defaults or skills. Neon proposed
   the team's AWS recovery route. Astra received the previous personal rules.
2. With the overlay, Fable, Astra and Neon all distinguished a Steward-only
   gap from a regression affecting an active client. They preserved existing
   shared mobile behaviour, skipped separate parity work, explained Bench
   and transcript defaults and held demo writes. All three retained the
   independent reader role on a second turn and asked about an ambiguous
   regional target. Direct launches via x (Opus), cx and neon in a linked
   worktree reached the same owner decisions.
3. Fable without a standing file listed all 15 name-only skills after
   review added customer reply style. Real Skill calls across the two
   passes succeeded for that guide, internal workspaces and UI patterns. The raw initialization list includes user commands too,
   so its length cannot establish what the model can invoke.
4. From outside Planlab, Envoy targeted a linked checkout via `--cwd`.
   Fable saw a UI description and the internal workspace skill by name.
   Steward, Burns and site deployment were absent from its model catalogue.
   Astra and Neon still listed that branch's Steward and Burns skills.
   Both applied the freeze and the independent reader role.
5. The three Envoy controls outside Planlab reported no project-specific
   policy or personal Planlab skills. The preview rendered in main and
   all 55 linked worktrees in the final pass. Three old guides reported
   unmatched cuts. A separate Neon test saw a marker in the added
   directory and missed the marker in its parent. It saw one policy.

## Input cost

Envoy recorded identical prompts and consultant instructions before and
after. Counting cached input and cache creation where reported separately,
Fable went from 35,024 to 28,072 input tokens, Astra from 22,395 to 22,090
and Neon from 30,231 to 31,805. Neon gained the missing policy. The Claude
initialization event still listed 165 skills in both runs, including manual
commands. Both frozen commands disappeared and both personal skills appeared.

These are single turns, sensitive to account, tools and launcher environment.
Astra's saved developer message went from 7,010 to 5,996 characters. An
intermediate turn with extra Rex instructions reached 23,487 input tokens
despite the same short policy. Compare the message and behaviour alongside
the totals.

## Rerunning

Repeat after changing client launch or discovery. Use one new session per
provider in a linked worktree and another outside the project, then resume
the in-project jobs. Ask the same questions without naming the expected
answers. Check tool results and the selected directory as well as recall.
Reopen delivery if a voice loses either set of instructions or outside
projects inherit private rules. Check trust on the affected account first.
These checks cover selected accounts and short conversations, not every
account or compaction.
