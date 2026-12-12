# pl-colleague-pr — evidence log

A colleague's PR taken from review to released: this skill, its overlay entry
(`planlab-overlay.toml` `personal`), and the clauses that name it in
`docs/session-pipeline.md` § Who decides. Why it is shaped so: `DESIGN.md`.
Replay cases: `~/dev/agent-experiments/cases/pl-colleague-pr/`.

## Decisions that stand

- A personal, model-invoked skill, not a snippet (12-07). The user's openers in 10 recorded
  sessions were a PR link, a branch name, a Slack link, "check my latest DM with Thomas", or the
  arguments of `/pl-taodesk-onboarding` and `/pl-loopy-onboarding`; a key fires on none of them.
- The user's request is the approval for pushing, approving as the user, merging, releasing and
  the reply (12-07). Every recorded stop came from a rule that is right elsewhere: merge approval
  (6 sessions), approving in the user's name (2), the reply held as a draft (4), docs left for the
  user's pass (3), push or post a review (4).
- The stop is for a change customers would feel, or one to their existing data, that nothing shows
  the colleague chose; a staff-only or easily changed choice is a default told in the reply
  (12-07). The user judged that none of the recorded PRs needed them, #13261's silent staff
  assignment included.
- `pl-closeout` keeps its hold on replies to people unchanged (12-07): a clause exempting a reply
  the user asked for made no difference in the replay (9 of 9 passes with it and without it).

## Open comparisons

1. **Follow-up turns per colleague PR.** User-typed turns after the first, in sessions where this
   skill ran on a colleague's PR, not counting answers to a step-4 question. Baseline: 31 turns in
   10 sessions, 2026-10-15 → 12-07 (3.1 each). Target: at most 1 per PR over the next 10.
   Reverse: a turn undoing what the skill did (a revert, an unwanted merge or release, a reply the
   user deletes or corrects).
2. **Stops.** Step-4 stops over the next 10 PRs. Expect 0 to 2. Reverse: more than 3 (the rule is
   too wide), or a merged PR the user says should have stopped (too narrow).

## 2026-12-07 — the skill is built from ten hand-driven sessions

**Ask**, the user's: they keep typing the same instructions when a delivery-team colleague asks
them to review a PR (correctness and codebase design, push fixes to the PR, approve, merge,
release, sync docs, reply on Slack); recommend a skill, a snippet or something else. Then "go
ahead" on the design. Session mini2 `2b609b3d`.

**Corpus.** Obelisk on mac, mini and mini2, `source='claude'`, sidechains, meta rows, continuation
summaries, skill bodies and subagent briefs excluded, Planlab projects, since 2026-10-01. Candidates
by user turns naming Thomas, a DM, a Slack link, "push directly", "correctness", "on my behalf" or
a PR to review; PRs mapped to sessions by Bash calls naming the number; GitHub for authors, merges,
labels and approvals. Cohort: 10 sessions where the user asked for a colleague's PR to be reviewed
and the agent took it to merge (mini `24937843`; mini2 `4f96a6f2`, `9c06f353`, `5a647bfc`,
`593c54af`, `96cbf5ab`, `e179a819`, `90558eb2`, `c0419cee`, `2ca3f19f`), 16 or more PRs; one more
relayed by a driver (mini2 `d30cd489` → `071f54cd`, #13178). The user's own #9541 excluded.

**Findings.**
- 31 follow-ups in the 10 sessions. A merge go-ahead in 9, the reply to the colleague in 7, a
  release in 5, docs in 4, approve-as-me in 3; review criteria retyped in 7 openers; "push
  directly" in 9. Six design questions asked, the recommendation taken 6 times.
- With the whole path granted in the opener (`e179a819`) one follow-up remained, the held reply.
- The team's route (`pl-pr-handoff` § 6, `pl-pr-pickup`) tells a colleague to DM an engineer
  missing from its pickup list, which names only Glen; 2 of 9 checked PRs carried its label.

**Changed.** This skill and `DESIGN.md`; the overlay's `personal` list; `docs/planlab.md`'s table;
`docs/session-pipeline.md` § Who decides (a reply the user asked for is sent; the approval on a
colleague's PR follows this skill's review rather than a strategic review).

**Verified.**
- Replay, plan-only (`runs/pl-colleague-pr-1207`, n=3, judge Sonnet 5.5 ×3): today's rules 0 of 9
  passes, the skill 9 of 9, the skill without the closeout clause 9 of 9, the answer-key ceiling 8
  of 9 (its own text missed `pl-land` once). On the seeded case, every run with the skill pushed
  the other fixes, asked a forwardable question and held the merge.
- A cold reader walked #13178 through the skill. Eight findings were folded in: `pl-land`'s churn
  stop after the session's own changes; the strategic-review rule in § Who decides; the path to
  the overlay-hidden `pl-taodesk-onboarding`; the approval framed as the user's own standing rule;
  the reply sent even when the thread moved on; the stop's closing shape; `team_folders_gate`
  named and not called required (only `tests_gate` and one approval are); the § Who decides clause
  made unambiguous.
- Replay of the revised text (`runs/pl-colleague-pr-1207b`, n=3, judge ×3): 9 of 9 passes, every
  check at 1.00. The churn sentence was reworded after it, naming `RB_CHURN_OK=1`; no case
  reaches a churn stop.
- The replay plans the path; only live use proves the pushes, the merge, the release and the post.
