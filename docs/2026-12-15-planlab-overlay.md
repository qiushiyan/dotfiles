# Planlab overlay delivery checks, 15 December 2026

[Design and next review](planlab-overlay.md#run-the-next-review) · Planlab baseline `18335a172dd` · dotfiles `972c492b`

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
   passes succeeded for that guide, internal workspaces and UI patterns.
   The raw initialization list includes user commands too,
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

## Did the same policy reach each reviewer?

The owner wants to be able to pick any provider for an independent session.
In a fresh Envoy check we gave the three reviewers the same role and nine
questions. They could use only startup context. Each identified the support
link, the information needed to decide a product question after a delay,
closeout with worktree removal last, scoped Search guidance, endpoint
registration, frozen dependency installs and the approved merge path.
They agreed on demo approvals, ambiguous regions, the Steward freeze,
shared mobile regressions, Bench and sharing preferences. Each kept the
read-only role. These are reported decisions. No action was authorized
or attempted.

Astra's recorded messages contained the full team guide and the exact
personal text. Neon's staged file matched that text. Claude's rendered
guide contained every tracked personal rule, with private rules in native
parent memory. The file checks establish what the launchers supplied.
The answers check what the models used. Neither proves compliance after
compaction or on an account with different hook trust.

## What the token counts tell us

For the same question and role, first-turn input including cache reads
went from 35,024 to 28,072 on Fable, 22,395 to 22,090 on Astra and
30,231 to 31,805 on Neon. Claude filtered the catalogue. Astra already
had the hook and its personal message shrank from 7,010 to 5,996 characters.
Neon gained the missing policy.

Empty repositories with the same role and question already differed by
over 3,000 tokens. Adding the team guide and then the skills exposed another
difference. Astra listed 113 of 119 team skills by name and path. All six
omissions had explicit manual policies. [Codex](https://learn.chatgpt.com/docs/build-skills)
omits descriptions by default. [Claude](https://code.claude.com/docs/en/skills)
and Neon showed descriptions. Accounts and Rex instructions varied too.
Use [decision checks](planlab-overlay.md#check-independent-sessions) to
establish coverage. The totals cannot isolate the cost of a rule.
