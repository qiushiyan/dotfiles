# Audit ledger

The audit reads this first and updates it last.

## Last audit

2.1.358 on 2026-12-26 (mac session `8fc745b1`).

## Kept on purpose

Unused or rarely used, but the user chose to keep them. Raise one again only
when its per-request cost grew or what it depends on changed.

| Item | Why | Decided |
|---|---|---|
| `grill-with-docs`, `improve-codebase-architecture`, `refactoring`, `show-me`, `tailwind-best-practices`, `vitest`, `test-audit`, `teach` | wanted on hand; user-invoked or manual-only, so they cost no context | 2026-12-04 |
| `spike`, `codebase-design` | reached by file path from other skills and briefs, which obelisk does not count as a use | 2026-12-04 |
| `socratic-tutor` | new skill, not yet in use | 2026-12-04 |
| `add-theme` | rare by nature: runs when a theme is ported | 2026-12-04 |
| `claude-accounts` | reference for the account launchers and the status line | 2026-12-03 |
| `find-docs` hidden, not deleted | the `context7.md` rule reaches it by path; without it, Claude skipped checks on libraries it thought it knew (spike, mini2 `8ac18888`) | 2026-12-10 |
| `gh` model-visible | kept for now, though 6 sessions loaded it in 90 days, all on the mac | 2026-12-26 |
| easel chart tool | wanted for charts; one deferred name | 2026-12-04 |
| `statusline-setup` agent | `/statusline` starts it; denying it breaks the command | 2026-12-04 |
| `ScheduleWakeup`, Artifacts, Remote Control | `docs/bundled-skills.md` § Tools and claude.ai skills | standing |
