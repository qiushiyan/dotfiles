# Codebase Design — Design Notes

Why `claude/.claude/skills/codebase-design/` and `lessons/.config/lessons/codebase-design/` are shaped this way. Current state; not loaded by agent runs.

## Purpose

Give coding agents — at design, consult, spec, and review time — a compact, evidence-backed standard for leaving code that the **next cold session** can change safely without reading design docs.

## Structural choices

1. **One front door, one content home, one upstream pin.** Previously, `claude/.claude/skills/codebase-design/SKILL.md` was a CLI-managed copy of `mattpocock/skills` while `lessons/.config/lessons/codebase-design/` held the owner's upgraded fork plus `composition.md` and `steering.md`. Callers split across both (strategic reviews read the stale managed copy; consults read `lessons/`). Unpinning `codebase-design` from `.skill-lock.json` and turning `SKILL.md` into a ~120-word router eliminates the split while keeping upstream methodology refreshes in `lessons/.config/lessons/.upstream/PINNED.txt`.
2. **`steering.md` is the sole required read; companions stay situational.** In Phase 2 ablation on Opus (`EVIDENCE.md`, 2026-12-09), binary checks saturated even without a lesson, while blind Opus+Neon rankers (90% cross-family agreement across 100 pairs) preferred `v2` over `deep-modules` 58/60 and `none` over `deep-modules` 12/12 on `design-dup-same-fact`. Because pointer conditions barely filter (~74–99% of envoy voice rounds read conditionally listed files), the front door names only `steering.md` as required and keeps the single "read when" table in `lessons/codebase-design/README.md`.
3. **Reorganized around visible obligations and compaction-proof mechanisms.** Across 175 non-voice sessions that read `steering.md`, 119 compacted afterwards, 9 re-read it, and 65 kept editing TypeScript after compaction. Prose instructions decay across compactions (and loaded prose overrides equal-merit code on Claude Code when stale), so the lesson's job is to convert each principle into an earlier rung — ordered by *when* a check fires (shape/visible seams → type → automated check at commit/test → prose), preferring commit- and check-time gates over noisy mid-edit hooks.
4. **General lesson stays project-agnostic and short.** Planlab-specific mechanics (body-shape taxonomy, `./testing` shared-type builders, `loopy-types`, Loopy oxlint plugins) live in Planlab's own docs (`docs/loopy/changeability/`), keeping `steering.md` under its word budget and usable across Planlab, iTELL, Go CLIs, and dotfiles.
5. **Evidence lives beside the door.** `EVIDENCE.md` and `DESIGN.md` sit in `claude/.claude/skills/codebase-design/` (exempt from `skill-sync`'s word budget), keeping `lessons/.config/lessons/codebase-design/` strictly to agent-read lessons.
