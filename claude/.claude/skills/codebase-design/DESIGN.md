# Codebase Design — Design Notes

Why `claude/.claude/skills/codebase-design/` and `lessons/.config/lessons/codebase-design/` are shaped this way. Current state; not loaded by agent runs.

## Purpose

Give coding agents — at design, consult, spec, and review time — a compact, evidence-backed standard for leaving code that the **next cold session** can change safely without reading design docs.

## Structural choices

1. **One front door, one content home, one upstream pin.** Previously, `claude/.claude/skills/codebase-design/SKILL.md` was a CLI-managed copy of `mattpocock/skills` while `lessons/.config/lessons/codebase-design/` held the owner's upgraded fork plus `composition.md` and `steering.md`. Callers split across both (strategic reviews read the stale managed copy; consults read `lessons/`). Unpinning `codebase-design` from `.skill-lock.json` and giving `SKILL.md` one owned text eliminates the split while keeping upstream methodology refreshes in `lessons/.config/lessons/.upstream/PINNED.txt`.
2. **The page stands on its own; the lessons are opened when they fit.** It is ordered by when a session needs it: taking a position, building, before review. Until 2026-12-31 it only pointed to `steering.md` and `composition.md`, about 3,200 words, both required. In a comparison on ten design-case runs and eight replayed Planlab design moments per version, the page did no worse (`EVIDENCE.md`). It was compared on design work only, so strategic reviews, review voices and specs still name both lessons in their own reading lists.
3. **Reorganized around visible obligations and compaction-proof mechanisms.** Across 175 non-voice sessions that read `steering.md`, 119 compacted afterwards, 9 re-read it, and 65 kept editing TypeScript after compaction. Prose instructions decay across compactions (and loaded prose overrides equal-merit code on Claude Code when stale), so the lesson's job is to convert each principle into an earlier rung — ordered by *when* a check fires (shape/visible seams → type → automated check at commit/test → prose), preferring commit- and check-time gates over noisy mid-edit hooks.
4. **General lesson stays project-agnostic and short.** Planlab-specific mechanics (body-shape taxonomy, `./testing` shared-type builders, `loopy-types`, Loopy oxlint plugins) live in Planlab's own docs (`docs/loopy/changeability/`), keeping `steering.md` under its word budget and usable across Planlab, iTELL, Go CLIs, and dotfiles.
5. **Evidence lives beside the door.** `EVIDENCE.md` and `DESIGN.md` sit in `claude/.claude/skills/codebase-design/` (exempt from `skill-sync`'s word budget), keeping `lessons/.config/lessons/codebase-design/` strictly to agent-read lessons.
